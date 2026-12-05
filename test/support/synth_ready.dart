// Shared test helpers for synths: create one that is disposed with the test,
// and wait for its voice pool to clone.
//
// The engine builds a synth's voice pool only once it is attached to a sound
// (libYSE 3.2, upstream yvanvds/yse-soundengine#1177), so voices are added
// right after `Synth()` and a test attaches the synth with `Sound.fromSynth`
// before it pumps for the clone.
import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

/// Drive the engine until [synth] has cloned at least [want] voices, or a
/// bounded timeout elapses. Returns the final voice count.
int pumpVoices(System sys, Synth synth, int want) {
  var vc = synth.voiceCount;
  for (var i = 0; i < 60 && vc < want; i++) {
    sys.update();
    sys.renderOffline(128);
    vc = synth.voiceCount;
    if (vc >= want) break;
    sleep(const Duration(milliseconds: 10));
  }
  return vc;
}

/// A new synth, disposed when the test ends.
Synth newSynth() {
  final synth = Synth();
  addTearDown(synth.dispose);
  return synth;
}
