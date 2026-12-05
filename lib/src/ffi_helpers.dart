import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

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
/// size; the second allocates a buffer that big and refills it. That reads
/// the value twice, so it is only for values that hold still between the
/// calls; a GUI value goes through [SingleReadString].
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

/// Reads a snprintf-style `(buf, cap) → required_length` string in **one**
/// native call whenever it fits, for values where every call is a fresh
/// sample (#106).
///
/// [fetchString] asks for the length first and reads again to fill the
/// buffer. That is two samples of the value. For a consume-on-read value
/// (`.b`, a momentary `.led` / `.textbutton`) the length query takes the
/// press and the fill reads idle; for a value that moves between calls
/// (a `~scope` trace, a `~spectroscope` frame) the fill can be a different
/// sample than the length was measured on. The engine runs the getter on
/// every call, size query included, so the only way to get one sample is
/// to hand it a buffer large enough up front.
///
/// So [read] passes a buffer of [capacity] bytes straight away. When the
/// returned length fits, that one call is the answer. When it does not, the
/// sample is lost (it was truncated), the capacity grows, and the read
/// repeats with a fresh sample until one fits. The grown capacity is kept,
/// so a reader that is held and polled pays the retry once, not per frame.
///
/// A destructive value is short (`on` / `off`, `0` / `1`), far below
/// [defaultCapacity], so its press is never consumed by a too-small read.
final class SingleReadString {
  /// A reader whose first call passes [initialCapacity] bytes (at least 1).
  SingleReadString([int initialCapacity = defaultCapacity])
    : _capacity = initialCapacity < 1 ? 1 : initialCapacity;

  /// The first buffer size: comfortably above any scalar control's value.
  static const int defaultCapacity = 256;

  int _capacity;

  /// The buffer size, in bytes including the terminator, the next [read]
  /// starts with. Only grows.
  int get capacity => _capacity;

  /// One sample of the string [fetch] returns; see the class doc.
  String read(int Function(Pointer<Char> buf, int cap) fetch) =>
      readBytes(fetch, (bytes) => bytes.isEmpty ? '' : utf8.decode(bytes));

  /// One sample of [fetch], handed to [decode] as the raw bytes the engine
  /// wrote (no terminator) without first building a Dart string; the
  /// result of [decode] is returned.
  ///
  /// [bytes] is a view of native memory freed when [decode] returns, so
  /// [decode] must copy out whatever it keeps. Only a sample that fits is
  /// decoded: a truncated one is discarded and read again, as in [read].
  T readBytes<T>(
    int Function(Pointer<Char> buf, int cap) fetch,
    T Function(Uint8List bytes) decode,
  ) {
    // malloc, not calloc: the engine writes every byte up to the length it
    // returns, and only those are read, so the buffer needs no zeroing.
    return using((arena) {
      while (true) {
        final cap = _capacity;
        final buf = arena<Char>(cap);
        final length = fetch(buf, cap);
        if (length < cap) {
          return decode(buf.cast<Uint8>().asTypedList(length < 0 ? 0 : length));
        }
        // Truncated. Double at least, so a value that keeps growing (a
        // longer trace each frame) settles after a few reads.
        final needed = length + 1;
        _capacity = needed > cap * 2 ? needed : cap * 2;
      }
    }, malloc);
  }
}
