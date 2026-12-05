// Integration tests for MidiIn.inject (issue #117, libYSE 3.2 upstream
// #1247): a message injected on a patcher input port reaches the patch's
// MIDI input objects exactly as one from a device would, with no device or
// loopback port, so these run on CI.
//
// The patch's objects report through `.s` objects, read off the bus while the
// offline engine renders, so the full path is covered: inject -> the
// engine's input hub -> the object's queue, drained on an audio block ->
// decoded outlets -> the host.
//
// An object on input port n opens MIDI device n when the host has one, and
// the engine then refuses to inject there. So the delivery tests listen on
// the first port past the host's input devices, which nothing can hold open.
// The refusal itself is checked on port 0 where device 0 is a loopback port
// (ALSA's "Midi Through" on most Linux boxes, loopMIDI on Windows; neither CI
// runner has one).
//
// Builds without MIDI device support (macOS / Android) have no MIDI input
// objects and refuse every injection, so the suite skips there.
//
// These drive the real `libyse.dll` / `libyse.so`, so set `YSE_DLL_PATH`
// (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:async';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

/// A device port index no host enumerates.
const _noSuchPort = 65535;

/// Whether this engine build has MIDI device support: without it there is
/// no MidiIn at all.
bool _hasMidiDeviceSupport() {
  try {
    MidiIn.open(_noSuchPort).dispose();
    return true;
  } on YseException {
    return false;
  }
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  final supported = _hasMidiDeviceSupport();
  final devices = System.instance.midiInDeviceCount;
  // Nothing can open a device past the last one, so this port is free.
  final freePort = devices;
  // A loopback can be opened alongside any other client, so it is sure to
  // be held once an object listens on its port; a real device might not be.
  final loopbackAt0 =
      devices > 0 && _isLoopback(System.instance.midiInDeviceName(0));

  late System sys;

  setUpAll(() {
    sys = System.instance;
    sys.initOffline();
  });

  tearDownAll(() {
    sys.close();
  });

  var patches = 0;

  /// A playing patcher, rendered offline. What its `.s` objects publish is
  /// collected into the returned map by `.s` name (the last value wins).
  ///
  /// Read off the bus rather than [Patcher.messages]: a MIDI input object
  /// fires on the audio thread, and a `.s` it drives reaches the host only
  /// through the bus (int and float payloads), never the send callback.
  Future<Map<String, BusValue>> runningPatcher(
    void Function(Patcher) build,
  ) async {
    final p = Patcher()..name = 'inject${patches++}';
    addTearDown(p.dispose);
    build(p);
    final prefix = 'patcher.${p.name}.';
    final got = <String, BusValue>{};
    final sub = Bus.tap(
      prefix,
    ).listen((f) => got[f.address.substring(prefix.length)] = f.value);
    addTearDown(sub.cancel);
    final sound = Sound.fromPatcher(p)..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
    return got;
  }

  /// Renders offline (and lets the listener port deliver) until [condition]
  /// holds or [timeout] passes.
  Future<void> pumpUntil(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('condition not met within $timeout');
      }
      sys.update();
      sys.renderOffline(1);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  /// Wires each outlet of [obj], in order, into a `.s` named [addresses].
  void sendOutlets(Patcher p, PHandle obj, List<String> addresses) {
    for (var i = 0; i < addresses.length; i++) {
      final s = p.createObject(Obj.gSend, args: addresses[i]);
      p.connect(obj, outlet: i, to: s, inlet: 0);
    }
  }

  group('MidiIn.inject delivers', () {
    test('a note-on and a note-off to .notein', () async {
      final got = await runningPatcher((p) {
        final notein = p.createObject(Obj.mNotein, args: '$freePort');
        sendOutlets(p, notein, ['pitch', 'velocity', 'channel']);
      });

      // Wire channel 2 (0x_1); the object counts channels 1..16.
      MidiIn.inject(freePort, [0x91, 60, 100]);
      await pumpUntil(() => got.length == 3);
      expect(got, {
        'pitch': const BusInt(60),
        'velocity': const BusInt(100),
        'channel': const BusInt(2),
      });

      got.clear();
      MidiIn.inject(freePort, [0x81, 60, 64]);
      await pumpUntil(() => got.length == 3);
      expect(got['pitch'], const BusInt(60));
      expect(got['velocity'], const BusInt(0), reason: 'a release reports 0');
    });

    test('a control change to .ctlin', () async {
      final got = await runningPatcher((p) {
        final ctlin = p.createObject(Obj.mCtlin, args: '$freePort');
        sendOutlets(p, ctlin, ['value', 'controller', 'channel']);
      });

      MidiIn.inject(freePort, [0xB0, 7, 99]);
      await pumpUntil(() => got.length == 3);
      expect(got, {
        'value': const BusInt(99),
        'controller': const BusInt(7),
        'channel': const BusInt(1),
      });
    });

    test('only to objects on that port', () async {
      final other = freePort + 1;
      final got = await runningPatcher((p) {
        final here = p.createObject(Obj.mNotein, args: '$freePort');
        sendOutlets(p, here, ['here']);
        final there = p.createObject(Obj.mNotein, args: '$other');
        sendOutlets(p, there, ['there']);
      });

      MidiIn.inject(freePort, [0x90, 61, 1]);
      await pumpUntil(() => got.containsKey('here'));
      // A few more blocks, in case the other port were reached too.
      for (var i = 0; i < 20; i++) {
        sys.update();
        sys.renderOffline(1);
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(got, {'here': const BusInt(61)});
    });

    test('to a port no object listens to, as a no-op', () {
      expect(() => MidiIn.inject(freePort, [0x90, 60, 0]), returnsNormally);
    });
  }, skip: _skipReason(supported, freePort, needs: 2));

  group('MidiIn.inject refuses', () {
    // Matched by name: the public surface does not re-export YseStatus.
    Matcher refused(String status) => throwsA(
      isA<YseException>().having((e) => e.status?.name, 'status', status),
    );

    test('a port past the patcher ports', () {
      expect(
        () => MidiIn.inject(MidiIn.maxPatcherPort + 1, [0x90, 60, 100]),
        refused('YSE_ERR_INVALID_ARGUMENT'),
      );
    });

    test('an empty message', () {
      expect(
        () => MidiIn.inject(0, const []),
        refused('YSE_ERR_INVALID_ARGUMENT'),
      );
    });

    test('a negative port, before the engine', () {
      expect(() => MidiIn.inject(-1, [0x90, 60, 100]), throwsRangeError);
    });

    test('a malformed message, before the engine', () {
      expect(() => MidiIn.inject(0, [0x90, 60]), throwsArgumentError);
      expect(() => MidiIn.inject(0, [60, 100]), throwsArgumentError);
      expect(() => MidiIn.inject(0, [0x90, 60, 300]), throwsArgumentError);
      expect(() => MidiIn.inject(0, [0xF0, 0x7E]), throwsArgumentError);
    });
  }, skip: supported ? false : 'no MIDI device support in this build');

  group(
    'MidiIn.inject on a port a device holds',
    () {
      test('is refused with YSE_ERR_MIDI', () async {
        // `.notein 0` opens device 0; its input thread is then the port's
        // only producer.
        final got = await runningPatcher((p) {
          p.createObject(Obj.mNotein, args: '0');
        });
        expect(got, isEmpty);
        expect(
          () => MidiIn.inject(0, [0x90, 60, 100]),
          throwsA(
            isA<YseException>().having(
              (e) => e.status?.name,
              'status',
              'YSE_ERR_MIDI',
            ),
          ),
        );
      });
    },
    skip: !supported
        ? 'no MIDI device support in this build'
        : !loopbackAt0
        ? 'MIDI input device 0 is not a loopback port'
        : false,
  );
}

/// Whether a device [name] is a loopback port, never a real instrument.
bool _isLoopback(String name) =>
    name.contains('Midi Through') || name.contains('loopMIDI');

/// Why the delivery tests skip, or `false`: they need [needs] free patcher
/// ports from [freePort] on.
Object _skipReason(bool supported, int freePort, {required int needs}) {
  if (!supported) return 'no MIDI device support in this build';
  if (freePort + needs - 1 > MidiIn.maxPatcherPort) {
    return 'every patcher MIDI input port has a device behind it';
  }
  return false;
}
