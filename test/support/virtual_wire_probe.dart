// Probe for test/midi_virtual_test.dart (#144): the second process. Makes a
// virtual input of its own, named by the first argument, sends note-ons on
// channel 2 to it by index and prints every message it received, one per
// line, as `got=<bytes>`.
// ignore_for_file: avoid_print

import 'package:yse/yse.dart';

import 'virtual_wire.dart';

const _count = 50;

Future<void> main(List<String> args) async {
  final name = args.single;
  final wire = MidiIn.openVirtual(name);
  final got = <List<int>>[];
  wire.rawMessages.listen((m) => got.add(m.bytes));
  final out = MidiOut.open(outputIndexOf(name));
  for (var i = 0; i < _count; i++) {
    out.raw([0x91, i, 100]);
    // Spread out, so the two processes' traffic overlaps.
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  // The last message is in, so everything sent before it is too.
  await waitUntil(() => got.any((b) => b[0] == 0x91 && b[1] == _count - 1));
  out.dispose();
  wire.dispose();
  for (final bytes in got) {
    print('got=${bytes.join(',')}');
  }
}
