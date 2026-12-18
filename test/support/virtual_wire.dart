// Shared test helper: a private MIDI wire made of a virtual input port
// (issue #144), and the reason to skip where the host has none.

import 'dart:async';

import 'package:yse/yse.dart';

/// Why this host has no virtual MIDI ports, or `null` when it has them.
///
/// Only the two documented refusals count: no virtual ports on this backend
/// or build, and a backend that cannot open one (a CI runner has no ALSA
/// sequencer). Any other failure is a bug and is rethrown.
String? virtualPortsMissing() {
  try {
    MidiIn.openVirtual('yse-probe').dispose();
    return null;
  } on YseException catch (e) {
    // Matched by name: the public surface does not re-export YseStatus.
    const expected = {'YSE_ERR_UNSUPPORTED', 'YSE_ERR_MIDI'};
    if (!expected.contains(e.status?.name)) rethrow;
    return 'no virtual MIDI ports on this host: $e';
  }
}

/// The index of the MIDI output device whose listed name contains [name], or
/// -1. A virtual input port is listed there.
int outputIndexOf(String name) {
  final sys = System.instance;
  for (var i = 0; i < sys.midiOutDeviceCount; i++) {
    if (sys.midiOutDeviceName(i).contains(name)) return i;
  }
  return -1;
}

/// The index of the MIDI input device whose listed name contains [name], or
/// -1. A virtual output port is listed there.
int inputIndexOf(String name) {
  final sys = System.instance;
  for (var i = 0; i < sys.midiInDeviceCount; i++) {
    if (sys.midiInDeviceName(i).contains(name)) return i;
  }
  return -1;
}

/// Lets the event queue run until [condition] holds; throws a
/// [TimeoutException] when it does not within [timeout].
Future<void> waitUntil(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException('condition not met', timeout);
    }
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}
