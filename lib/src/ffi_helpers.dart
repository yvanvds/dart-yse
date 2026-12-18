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
/// The token must not refer back to its owner, or the owner can never be
/// collected: never put the owner (or an object that holds the owner) here.
final class Borrows {
  /// Hold borrowed objects for [owner] until [owner] is collected or
  /// [release] is called.
  Borrows(Object owner) {
    _keepAlive.attach(owner, this, detach: this);
  }

  static final _keepAlive = Finalizer<Borrows>((_) {});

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

  /// Drop everything and detach from the owner. Call from the owner's
  /// `dispose()`, after the native destroy.
  void release() {
    _keepAlive.detach(this);
    _slots.clear();
    _members.clear();
  }
}

/// Decodes the NUL-terminated C string at [p] (`''` for NULL) without ever
/// throwing on bytes that are not UTF-8 (#109).
///
/// Patch data is not guaranteed to be text: the older MIDI builders
/// (`.noteon`, `.controlchange`, ...) send a list whose characters are the
/// raw message bytes, and a `.l` or `.s` passes them on unchanged. A
/// malformed sequence decodes to U+FFFD instead of a [FormatException].
String decodeCString(Pointer<Char> p) {
  if (p.address == 0) return '';
  final utf8Ptr = p.cast<Utf8>();
  return decodeBytes(utf8Ptr.cast<Uint8>().asTypedList(utf8Ptr.length));
}

/// Decodes [bytes] as UTF-8, a malformed sequence becoming U+FFFD rather
/// than a [FormatException]; see [decodeCString].
String decodeBytes(List<int> bytes) =>
    bytes.isEmpty ? '' : utf8.decode(bytes, allowMalformed: true);

/// Fetches a C string via the snprintf-style `(buf, cap) → required_length`
/// pattern that the `yse_*` API uses for all `std::string` returns.
///
/// Two-call dance: the first call passes `cap == 0` to learn the required
/// size; the second allocates a buffer that big and refills it. That reads
/// the value twice, so it is only for values that hold still between the
/// calls; a GUI value goes through [SingleReadString].
///
/// The buffer is allocated and released within an [Arena] under the hood,
/// so callers never see raw pointers. Bytes that are not UTF-8 decode to
/// U+FFFD (see [decodeCString]).
String fetchString(int Function(Pointer<Char> buf, int cap) fetch) {
  return using((arena) {
    final length = fetch(nullptr, 0);
    if (length == 0) return '';
    final buf = arena<Char>(length + 1);
    fetch(buf, length + 1);
    return decodeCString(buf);
  });
}

/// Like [fetchString], for a getter that answers the length [unreadable]
/// when it could not read the value: `null` then, never a length (#111).
///
/// The value may change between two calls. Each try is one call into a
/// buffer, repeated with a larger one while the value does not fit (see
/// [SingleReadString]), so the result is never truncated or torn.
String? fetchStringOrNull(
  int Function(Pointer<Char> buf, int cap) fetch, {
  required int unreadable,
}) {
  var failed = false;
  final value = SingleReadString().read((buf, cap) {
    final length = fetch(buf, cap);
    failed = length == unreadable;
    return failed ? 0 : length;
  });
  return failed ? null : value;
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
/// That size-query hazard was an engine bug before libYSE 3.2.1 (upstream
/// yvanvds/yse-soundengine#1338): since then a read that does not fit holds
/// its poll for the next read, so the query and the fill see one sample.
/// One call is still correct and cheaper than two, so this reader stays.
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

  /// One sample of the string [fetch] returns; see the class doc. Bytes
  /// that are not UTF-8 decode to U+FFFD (see [decodeCString]).
  String read(int Function(Pointer<Char> buf, int cap) fetch) =>
      readBytes(fetch, decodeBytes);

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
