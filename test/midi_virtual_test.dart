// Tests for MidiIn.openVirtual / MidiOut.openVirtual (issue #144, libYSE 3.3
// upstream #1411): a port of this process's own, found by name in the device
// lists and opened by index, so a process can have a private MIDI wire.
//
// The round trips need a backend with virtual ports: ALSA on Linux, with a
// running sequencer. They skip with the engine's reason on Windows and on a
// host without a sequencer (a CI runner).
//
// These drive the real `libyse.dll` / `libyse.so`, so set `YSE_DLL_PATH`
// (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/dart_script.dart';
import 'support/engine_pin.dart';
import 'support/virtual_wire.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  final missing = virtualPortsMissing();

  group('openVirtual refuses an empty name', () {
    // A build without MIDI device support has no port to name, and says so.
    final refused = throwsA(
      isA<YseException>().having(
        (e) => e.status?.name,
        'status',
        anyOf('YSE_ERR_INVALID_ARGUMENT', 'YSE_ERR_UNSUPPORTED'),
      ),
    );

    test('on MidiIn', () => expect(() => MidiIn.openVirtual(''), refused));
    test('on MidiOut', () => expect(() => MidiOut.openVirtual(''), refused));
  });

  group('a virtual input', () {
    final name = 'yse-vin-$pid';
    late MidiIn wire;
    late MidiOut out;
    final got = <List<int>>[];

    // One wire and one MidiOut for the whole group: an output port closes in
    // the background, so a second one opened on the same index straight after
    // could get the first one's connection.
    setUpAll(() {
      wire = MidiIn.openVirtual(name);
      wire.rawMessages.listen((m) => got.add(m.bytes));
      final index = outputIndexOf(name);
      expect(index, isNonNegative, reason: 'listed among the output devices');
      out = MidiOut.open(index);
    });

    tearDownAll(() {
      out.dispose();
      wire.dispose();
    });

    setUp(got.clear);

    test('receives the exact bytes sent to it by index', () async {
      expect(wire.isOpen, isTrue);
      final sent = [
        [0x92, 64, 99],
        [0xC3, 42],
        [0xF0, 0x7D, 1, 2, 3, 0xF7],
      ];
      sent.forEach(out.raw);
      await waitUntil(() => got.length >= sent.length);
      expect(got, sent);
    });

    test('receives what a .midiout on its index sends', () async {
      // A .midiout opens its port and sends on the engine's own threads,
      // which run while a session is open.
      System.instance.initOffline();
      addTearDown(System.instance.close);
      final patcher = Patcher();
      addTearDown(patcher.dispose);
      final midiout = patcher.createObject(
        Obj.mOut,
        args: '${outputIndexOf(name)}',
      );
      // The object opens its port in the background on the first message and
      // drops messages until it is open, so send until one gets through.
      await waitUntil(() {
        if (got.isEmpty) midiout.sendList(0, '144 60 100');
        return got.isNotEmpty;
      });
      // Drain: a message sent just before the first arrived must not reach
      // the next test.
      midiout.sendList(0, '255');
      await waitUntil(() => got.last.first == 0xFF);
      expect(got.sublist(0, got.length - 1), everyElement([0x90, 60, 100]));
    });

    test(
      'sees only its own bytes while a second process does the same',
      () async {
        var running = true;
        final probe = runDartScript(
          'test/support/virtual_wire_probe.dart',
          args: ['yse-vin-peer-$pid'],
        ).whenComplete(() => running = false);

        // Keep this wire busy for as long as the other process lives.
        var sent = 0;
        while (running) {
          out.raw([0x90, sent++ % 128, 100]);
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        final result = await probe;
        expect(result.exitCode, 0, reason: '${result.stderr}');

        // Anything the peer sent here arrived before this last message.
        out.raw([0xFF]);
        await waitUntil(() => got.any((b) => b[0] == 0xFF));
        expect(got, [
          for (var i = 0; i < sent; i++) [0x90, i % 128, 100],
          [0xFF],
        ]);

        final peer = [
          for (final line in (result.stdout as String).split('\n'))
            if (line.startsWith('got=')) line.trim().substring(4),
        ];
        expect(peer, [for (var i = 0; i < 50; i++) '145,$i,100']);
      },
    );

    test('leaves the device list when closed', () {
      final other = MidiIn.openVirtual('yse-vclose-$pid');
      addTearDown(other.dispose);
      expect(outputIndexOf('yse-vclose-$pid'), isNonNegative);
      other.close();
      expect(other.isOpen, isFalse);
      expect(outputIndexOf('yse-vclose-$pid'), -1);
    });
  }, skip: missing ?? false);

  group('a virtual output', () {
    test('is heard by a MidiIn opened on its index, until disposed', () async {
      final name = 'yse-vout-$pid';
      final out = MidiOut.openVirtual(name);
      addTearDown(out.dispose);
      final index = inputIndexOf(name);
      expect(index, isNonNegative, reason: 'listed among the input devices');

      final port = MidiIn.open(index);
      addTearDown(port.dispose);
      final got = <List<int>>[];
      port.rawMessages.listen((m) => got.add(m.bytes));
      out.controlChange(channel: 0, controller: 7, value: 100);
      await waitUntil(() => got.isNotEmpty);
      expect(got, [
        [0xB0, 7, 100],
      ]);

      port.dispose();
      out.dispose();
      // The close happens in the background.
      await waitUntil(() => inputIndexOf(name) == -1);
    });
  }, skip: missing ?? false);
}
