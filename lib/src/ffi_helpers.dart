import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// The Dart wrappers a native owner borrows, kept reachable until after the
/// owner's native finalizer has run (#80, #84).
///
/// The engine stores raw pointers to objects it borrows (a sound's source and
/// effect chain, a clip's synths, ...) but never owns them, and each of those
/// wrappers carries its own `NativeFinalizer`. An ordinary field on the owner
/// keeps them alive while the owner is reachable. It does not help when the
/// owner and a borrowed object become unreachable in the same collection: the
/// order of their native finalizers is unspecified, so the borrowed object
/// could be destroyed before the owner that still reads it.
///
/// A [Borrows] is the token of a Dart [Finalizer] attached to its owner. A
/// finalizer holds its token strongly until the callback has run, and the VM
/// delivers that callback through the event loop, strictly after the
/// collection that ran the owner's native finalizer. So everything held here
/// is destroyed after the owner, never before it.
///
/// With [settle], what is held outlives the owner's destroy by the engine's
/// settle window as well: [release] and the finalizer hand it to
/// [EngineSettle.park] instead of dropping it (#130).
///
/// The token must not refer back to its owner, or the owner can never be
/// collected: never put the owner (or an object that holds the owner) here.
final class Borrows {
  /// Hold borrowed objects for [owner] until [owner] is collected or
  /// [release] is called.
  Borrows(Object owner, {this.settle = false}) {
    _keepAlive.attach(owner, this, detach: this);
  }

  /// Whether the held objects stay parked for the engine's settle window
  /// after the owner is released or collected, rather than dropped at once.
  final bool settle;

  static final _keepAlive = Finalizer<Borrows>((token) => token._drop());

  final _slots = <Object, Object>{};
  final _members = <Object>{};

  /// The object held in [slot], or `null`.
  Object? operator [](Object slot) => _slots[slot];

  /// Hold [value] in [slot], replacing what was there; `null` clears it.
  void operator []=(Object slot, Object? value) {
    if (value == null) {
      _slots.remove(slot);
    } else {
      _slots[slot] = value;
    }
  }

  /// Hold [value] as one member of an unordered set (a clip's synths, ...).
  void add(Object value) => _members.add(value);

  /// Stop holding the set member [value].
  void remove(Object value) => _members.remove(value);

  /// Drop everything (or, with [settle], park it) and detach from the owner.
  /// Call from the owner's `dispose()`, after the native destroy.
  void release() {
    _keepAlive.detach(this);
    _drop();
  }

  void _drop() {
    if (settle) EngineSettle.park([..._slots.values, ..._members]);
    _slots.clear();
    _members.clear();
  }
}

/// Keeps what a destroyed sound borrowed alive until the engine has let go
/// of it (#130).
///
/// Workaround for upstream yvanvds/yse-soundengine#1337: after
/// `yse_sound_destroy` the sound's implementation stays in the channel graph
/// and keeps reading its source (a buffer-backed sound's `DSP::buffer`, which
/// the engine references without copying) and its effect chain. It renders
/// once more before the next `System.update()` is processed, and once more
/// (the fade-out) after it; the audio thread processing the update after that
/// unlinks it. Remove this class, and the `settle` flag on [Borrows], once the
/// engine no longer reads a destroyed sound's source.
///
/// The engine counts `yse_system_update` calls and processes one at the start
/// of each audio block it renders (a device callback or one
/// `renderOffline` block); calls that arrive faster than blocks queue up. This
/// class mirrors that counter: [updated] adds a call, [rendered] and a device
/// callback reported by [updated] process them. Device callbacks are only
/// visible as "audio flowed since the last update", counted as one processed
/// call, so the count of processed calls is a lower bound: a release can come
/// late, never early.
///
/// A [park]ed set is released once [settleTicks] calls made after the park
/// have been processed: the two the engine needs, plus one so that, on a
/// device, the callback that unlinks the sound has finished before the
/// release. [System.close] releases everything (the engine has stopped).
abstract final class EngineSettle {
  /// Processed update calls after a park before its objects are released.
  static const settleTicks = 3;

  static int _issued = 0;
  static int _processed = 0;
  static bool _sessionOpen = false;

  /// Parked sets in park order; each releases at [_Parked.due] or later.
  static final _parked = <_Parked>[];

  /// Hold [objects] until the engine has let go of them. With no session
  /// open nothing renders, so they are dropped at once.
  static void park(List<Object> objects) {
    if (objects.isEmpty || !_sessionOpen) return;
    _parked.add(_Parked(_issued + settleTicks, objects));
  }

  /// Destroy [object]'s native side once no parked set holds it any more.
  ///
  /// Returns `false` when nothing parked holds [object]: the caller destroys
  /// it now. Otherwise [destroy] runs when the last parked set holding it is
  /// released.
  static bool deferDestroy(Object object, void Function() destroy) {
    for (var i = _parked.length - 1; i >= 0; i--) {
      final parked = _parked[i];
      if (parked.objects.any((o) => identical(o, object))) {
        parked.destroys.add(destroy);
        return true;
      }
    }
    return false;
  }

  /// Number of parked sets the engine may still read. For tests.
  static int get pending => _parked.length;

  /// Update calls the engine has not processed yet, as far as this class
  /// can tell. For tests.
  static int get queuedUpdates => _issued - _processed;

  /// An engine session started (`init` / `initOffline` succeeded).
  static void sessionOpened() => _sessionOpen = true;

  /// One `System.update()` call returned. [audioFlowed] is whether the
  /// device delivered a callback since the previous call (`missedCallbacks`
  /// reads 0); that callback processed one earlier update call.
  static void updated({required bool audioFlowed}) {
    if (audioFlowed && _issued > _processed) _processed++;
    _issued++;
    _releaseDue();
  }

  /// `System.renderOffline(blocks)` returned: each block processes one
  /// queued update call. Blocks rendered with no session open process
  /// nothing.
  static void rendered(int blocks) {
    if (!_sessionOpen || blocks <= 0) return;
    final queued = _issued - _processed;
    _processed += blocks < queued ? blocks : queued;
    _releaseDue();
  }

  /// The engine has shut down: nothing reads a parked object any more.
  static void sessionClosed() {
    _sessionOpen = false;
    final all = List.of(_parked);
    _parked.clear();
    for (final parked in all) {
      parked.release();
    }
  }

  static void _releaseDue() {
    while (_parked.isNotEmpty && _parked.first.due <= _processed) {
      _parked.removeAt(0).release();
    }
  }
}

final class _Parked {
  _Parked(this.due, this.objects);

  /// The processed-update count at which the engine has let go.
  final int due;
  final List<Object> objects;

  /// Native destroys deferred until this set is released.
  final destroys = <void Function()>[];

  void release() {
    for (final destroy in destroys) {
      destroy();
    }
  }
}

/// Fetches a C string via the snprintf-style `(buf, cap) → required_length`
/// pattern that the `yse_*` API uses for all `std::string` returns.
///
/// Two-call dance: the first call passes `cap == 0` to learn the required
/// size; the second allocates a buffer that big and refills it.
///
/// The buffer is allocated and released within an [Arena] under the hood,
/// so callers never see raw pointers.
String fetchString(int Function(Pointer<Char> buf, int cap) fetch) {
  return using((arena) {
    final length = fetch(nullptr, 0);
    if (length == 0) return '';
    final buf = arena<Char>(length + 1);
    fetch(buf, length + 1);
    return buf.cast<Utf8>().toDartString();
  });
}
