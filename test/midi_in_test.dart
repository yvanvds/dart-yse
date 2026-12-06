// Tests for MidiIn stream teardown (issue #76): every raw MIDI-in buffer the
// bridge receives is freed exactly once, including buffers still queued on
// the listener port when the stream is torn down.
//
// CI has no MIDI device and no loopback port, so the drain itself is tested
// on the bridge directly: the test posts its own malloc'd buffers through the
// bridge's native function, exactly as the engine's RtMidi thread would, and
// hands the bridge the matching deallocator. The engine-facing part only
// opens a port that cannot exist and checks the subscribe / cancel /
// dispose paths reachable without a device. It drives the real
// `libyse.dll` / `libyse.so`, so set `YSE_DLL_PATH` (see README / CLAUDE.md):
//
//   Windows:  $env:YSE_DLL_PATH = "$PWD\third_party\yse-soundengine\build\bin"
//             dart test test/midi_in_test.dart
//   Linux:    export YSE_DLL_PATH="$PWD/third_party/yse-soundengine/build/bin"
//             dart test test/midi_in_test.dart
//
// Messages from a device are covered only where a loopback port exists (ALSA's
// "Midi Through" on Linux, a loopMIDI port on Windows): the loopback group
// sends to it with MidiOut and reads it back with MidiIn, and skips without
// one. Neither the Windows nor the Linux CI runner has such a port.
@TestOn('vm')
library;

import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:test/test.dart';
import 'package:yse/src/midi.dart'
    show MidiInRawBridge, MidiInRawMessage, midiInMessagesFreed;
import 'package:yse/yse.dart';

/// A port index no host enumerates.
const _noSuchPort = 65535;

void main() {
  /// Polls [condition] until it holds or [timeout] passes.
  Future<void> waitFor(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('condition not met within $timeout');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  group('MidiInRawBridge', () {
    var freed = 0;
    void free(Pointer<UnsignedChar> p) {
      malloc.free(p);
      freed++;
    }

    setUp(() => freed = 0);

    /// Posts a malloc'd 3-byte note-on through [bridge], as the engine does.
    void post(MidiInRawBridge bridge, int note) {
      final bytes = malloc<UnsignedChar>(3);
      bytes[0] = 0x90;
      bytes[1] = note;
      bytes[2] = 100;
      bridge.nativeFunction
          .asFunction<
            void Function(double, Pointer<UnsignedChar>, int, Pointer<Void>)
          >()(note.toDouble(), bytes, 3, nullptr);
    }

    test('copies each message and frees its buffer', () async {
      final got = <MidiInRawMessage>[];
      final bridge = MidiInRawBridge(got.add, free: free);
      final before = midiInMessagesFreed;
      for (var i = 0; i < 4; i++) {
        post(bridge, 60 + i);
      }
      await waitFor(() => got.length == 4);
      bridge.retire();

      expect(freed, 4);
      expect(midiInMessagesFreed - before, 4);
      expect(got.map((m) => m.bytes), [
        for (var i = 0; i < 4; i++) [0x90, 60 + i, 100],
      ]);
      expect(got.map((m) => m.timestamp), [60.0, 61.0, 62.0, 63.0]);
    });

    test(
      'retire frees buffers still queued and delivers none of them',
      () async {
        final got = <MidiInRawMessage>[];
        final bridge = MidiInRawBridge(got.add, free: free);
        const n = 50;
        for (var i = 0; i < n; i++) {
          post(bridge, i);
        }
        // All n calls are still queued on the listener port.
        expect(freed, 0);
        bridge.retire();

        // Closing the listener outright would drop the queued calls and leak
        // their buffers; the drain marker makes the bridge free every one.
        await waitFor(() => freed == n);
        expect(got, isEmpty, reason: 'nothing is delivered after retire');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(freed, n, reason: 'each buffer is freed exactly once');
      },
    );
  });

  group('MidiIn without a device', () {
    test('raw and parsed streams subscribe, cancel and re-subscribe', () async {
      final port = MidiIn.open(_noSuchPort);
      addTearDown(port.dispose);
      expect(port.isOpen, isFalse);

      final raw = port.rawMessages.listen((_) {});
      final parsed = port.parsedMessages.listen((_) {});
      await raw.cancel();
      await parsed.cancel();

      final again = port.rawMessages.listen((_) {});
      await again.cancel();
    });

    test('dispose closes both streams', () async {
      final port = MidiIn.open(_noSuchPort);
      final rawDone = Completer<void>();
      final parsedDone = Completer<void>();
      port.rawMessages.listen((_) {}, onDone: rawDone.complete);
      port.parsedMessages.listen((_) {}, onDone: parsedDone.complete);

      port.dispose();
      await rawDone.future;
      await parsedDone.future;
      port.dispose(); // idempotent
    });
  });

  final loop = findLoopback();
  group('MidiIn on a loopback port', () {
    late MidiIn port;
    late MidiOut out;

    setUp(() {
      port = MidiIn.open(loop!.$1);
      out = MidiOut.open(loop.$2);
      addTearDown(() {
        port.dispose();
        out.dispose();
      });
    });

    /// Send [count] note-offs (harmless to anything else on the port).
    void burst(int count) {
      for (var i = 0; i < count; i++) {
        out.noteOff(channel: 0, pitch: i % 128);
      }
    }

    test('both streams deliver what the port receives', () async {
      var raw = 0;
      var parsed = 0;
      final a = port.rawMessages.listen((m) {
        expect(m.bytes[0], 0x80);
        raw++;
      });
      final b = port.parsedMessages.listen((_) => parsed++);
      addTearDown(a.cancel);
      addTearDown(b.cancel);
      burst(10);
      await waitFor(() => raw >= 10 && parsed >= 10);
    });

    test('clearing a callback under load and closing it at once is safe '
        '(upstream #1176)', () async {
      // Each round cancels both streams while RtMidi's input thread is still
      // dispatching a burst, and keeps sending after. The clear waits out a
      // call in progress, so the parsed callable is closed straight after it
      // and the raw bridge's drain marker is the last call its port sees.
      // libYSE 3.1 could still call into the old callback after the clear
      // returned. (Measured: the clear usually lands a few messages into the
      // burst.)
      for (var round = 0; round < 25; round++) {
        final raw = port.rawMessages.listen((_) {});
        final parsed = port.parsedMessages.listen((_) {});
        burst(30);
        // onCancel clears the native callbacks synchronously, here.
        final cancels = [raw.cancel(), parsed.cancel()];
        burst(20); // arrives with no callback installed
        await Future.wait(cancels);
        // Let the input thread catch up: ALSA's sequencer pool is small, and
        // an overrun drops messages for every later check.
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      // Every raw buffer dispatched before a clear is freed, then no more.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final freed = midiInMessagesFreed;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(midiInMessagesFreed, freed, reason: 'nothing after the clears');

      // The port is still healthy: a fresh subscription receives traffic.
      var after = 0;
      final sub = port.rawMessages.listen((_) => after++);
      addTearDown(sub.cancel);
      burst(10);
      await waitFor(() => after >= 10);
    });

    test('dispose under load is safe', () async {
      var got = 0;
      port.rawMessages.listen((_) => got++);
      port.parsedMessages.listen((_) {});
      burst(50);
      await waitFor(() => got > 0);
      port.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
  }, skip: loop == null ? 'no loopback MIDI port on this host' : false);
}

/// The input and output index of a loopback port, or `null`. Only ports that
/// are loopbacks by name: a real device is not ours to send to.
(int, int)? findLoopback() {
  final sys = System.instance;
  bool isLoopback(String name) =>
      name.contains('Midi Through') || name.contains('loopMIDI');
  for (var i = 0; i < sys.midiInDeviceCount; i++) {
    final name = sys.midiInDeviceName(i);
    if (!isLoopback(name)) continue;
    for (var o = 0; o < sys.midiOutDeviceCount; o++) {
      if (sys.midiOutDeviceName(o) == name) return (i, o);
    }
  }
  return null;
}
