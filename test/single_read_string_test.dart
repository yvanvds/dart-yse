// Unit tests for SingleReadString (#106), the one-native-call reader behind
// PHandle.guiValue. Pure Dart: the snprintf-style getter is faked, so the
// number of samples a read takes is counted exactly.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:test/test.dart';
import 'package:yse/src/ffi_helpers.dart'
    show
        SingleReadString,
        decodeBytes,
        decodeCString,
        fetchString,
        fetchStringOrNull;

/// A fake `(buf, cap) → length` getter: it writes the next value [values]
/// yields, snprintf style (truncated, always terminated when cap > 0), and
/// counts the calls. Every call is a fresh sample, like the engine's.
final class FakeGetter {
  FakeGetter(String Function() next) : nextBytes = (() => utf8.encode(next()));

  /// A getter whose values are raw bytes, not necessarily UTF-8.
  FakeGetter.bytes(this.nextBytes);

  final List<int> Function() nextBytes;
  int calls = 0;

  int call(Pointer<Char> buf, int cap) {
    calls++;
    final bytes = nextBytes();
    if (buf != nullptr && cap > 0) {
      final n = bytes.length < cap - 1 ? bytes.length : cap - 1;
      final out = buf.cast<Uint8>();
      for (var i = 0; i < n; i++) {
        out[i] = bytes[i];
      }
      out[n] = 0;
    }
    return bytes.length;
  }
}

void main() {
  test('a value that fits is one call, and a press survives it', () {
    // Consume-on-read, like `.b`: 'on' once, then 'off'.
    var pressed = true;
    final getter = FakeGetter(() {
      final v = pressed ? 'on' : 'off';
      pressed = false;
      return v;
    });
    final reader = SingleReadString();
    expect(reader.read(getter.call), 'on');
    expect(getter.calls, 1);
    expect(reader.read(getter.call), 'off');
    expect(getter.calls, 2);
  });

  test('an empty value reads as the empty string', () {
    final getter = FakeGetter(() => '');
    expect(SingleReadString().read(getter.call), '');
    expect(getter.calls, 1);
  });

  test('a value exactly one byte short of the buffer still fits', () {
    final getter = FakeGetter(() => 'abc');
    final reader = SingleReadString(4);
    expect(reader.read(getter.call), 'abc');
    expect(getter.calls, 1);
    expect(reader.capacity, 4);
  });

  test('a truncated value is read again whole, and the size is kept', () {
    var frame = 0;
    // A value that changes every call, like a ~scope trace.
    final getter = FakeGetter(() => 'frame${frame++} ${'x' * 40}');
    final reader = SingleReadString(8);
    final first = reader.read(getter.call);
    expect(getter.calls, 2, reason: 'one truncated sample, one whole one');
    expect(first, 'frame1 ${'x' * 40}', reason: 'never a torn mix');
    expect(reader.capacity, greaterThan(first.length));

    // The grown buffer is kept: the next poll is one call again.
    expect(reader.read(getter.call), 'frame2 ${'x' * 40}');
    expect(getter.calls, 3);
  });

  test('a value that keeps growing settles', () {
    // 50 bytes longer on every call: the doubling capacity overtakes it.
    var size = 0;
    final getter = FakeGetter(() => 'y' * (size += 50));
    final reader = SingleReadString(4);
    final value = reader.read(getter.call);
    expect(value, 'y' * size);
    expect(getter.calls, lessThan(8));
  });

  test('multi-byte UTF-8 decodes at the returned length', () {
    final getter = FakeGetter(() => 'héllo wörld');
    expect(SingleReadString().read(getter.call), 'héllo wörld');
  });

  test('a capacity below 1 is raised to 1', () {
    final getter = FakeGetter(() => 'a');
    final reader = SingleReadString(0);
    expect(reader.read(getter.call), 'a');
  });

  group('fetchStringOrNull (#111)', () {
    test('the sentinel is null, an empty value is not', () {
      expect(fetchStringOrNull((_, _) => -1, unreadable: -1), isNull);
      expect(fetchStringOrNull((_, _) => 0, unreadable: -1), '');
    });

    test('a value that outgrows the measured length is read again', () {
      var size = 200;
      final getter = FakeGetter(() => 'z' * (size += 200));
      expect(fetchStringOrNull(getter.call, unreadable: -1), 'z' * size);
      expect(getter.calls, greaterThan(1));
    });

    test('a value that turns unreadable before the retry is null', () {
      var calls = 0;
      expect(
        fetchStringOrNull((_, _) => calls++ == 0 ? 5000 : -1, unreadable: -1),
        isNull,
      );
      expect(calls, 2);
    });
  });

  // The older MIDI builders send a list whose characters are the raw message
  // bytes: a note-on is 0x90 0x3C 0x64, and 0x90 is not valid UTF-8 (#109).
  group('bytes that are not UTF-8 never throw (#109)', () {
    const noteOn = [0x90, 0x3C, 0x64];

    test('SingleReadString.read decodes them to U+FFFD', () {
      final getter = FakeGetter.bytes(() => noteOn);
      expect(SingleReadString().read(getter.call), '\u{FFFD}<d');
      expect(getter.calls, 1);
    });

    test('fetchString decodes them to U+FFFD', () {
      final getter = FakeGetter.bytes(() => noteOn);
      expect(fetchString(getter.call), '\u{FFFD}<d');
    });

    test('decodeBytes keeps valid UTF-8 and replaces the rest', () {
      expect(decodeBytes(const []), '');
      expect(decodeBytes(utf8.encode('héllo')), 'héllo');
      expect(decodeBytes([0x68, 0xC3, 0x69]), 'h\u{FFFD}i');
    });

    test('decodeCString stops at the terminator and maps NULL to empty', () {
      expect(decodeCString(nullptr), '');
      final p = malloc<Uint8>(5);
      addTearDown(() => malloc.free(p));
      p.asTypedList(5).setAll(0, [0x90, 0x3C, 0x64, 0, 0x41]);
      expect(decodeCString(p.cast()), '\u{FFFD}<d');
    });
  });
}
