// Player: construction against a synth, and audible output through it
// (issue #85).
//
// Since engine v2.3.0 `yse_player_create` takes the synth the player plays
// on; a NULL synth makes it return NULL. Before #85 the Dart `Player()`
// constructor passed `nullptr`, so it always threw and nothing exercised the
// player end to end. The audible test here is the user-visible check: a player
// driving a synth that a playing sound renders must lift the master level.
//
// Requires `libyse.dll` / `libyse.so` — set `YSE_DLL_PATH` (see README).
// Threading (CLAUDE.md): everything runs on the isolate that called
// `System.initOffline()`; the session is headless.
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';
import 'support/synth_ready.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  final sys = System.instance;

  setUpAll(sys.initOffline);
  tearDownAll(sys.close);

  /// Highest master post-fader peak over [cycles] update + render cycles.
  double renderPeak({int cycles = 20}) {
    var peak = 0.0;
    for (var i = 0; i < cycles; i++) {
      sys.update();
      sys.renderOffline(4);
      final level = Channel.master.peakLinearPost();
      if (level > peak) peak = level;
    }
    return peak;
  }

  test('Player(synth) constructs and reports its synth', () {
    final synth = newSynth()..addVaVoices(2);
    final player = Player(synth);
    addTearDown(player.dispose);

    expect(identical(player.synth, synth), isTrue);
    expect(player.isPlaying, isFalse);
    player.play();
    expect(player.isPlaying, isTrue);
    player.stop();
    expect(player.isPlaying, isFalse);
  });

  test('Player on a disposed synth throws YseException', () {
    final synth = Synth()..dispose();
    expect(() => Player(synth), throwsA(isA<YseException>()));
  });

  test('a playing player is heard through its synth', () {
    final synth = newSynth()..addSineVoices(4, attack: 0.001, release: 0.01);
    final sound = Sound.fromSynth(synth)
      ..position = const Pos(0, 0, 1)
      ..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
    expect(pumpVoices(sys, synth, 4), 4, reason: 'voices should clone');

    final scale = Scale()
      ..add(60)
      ..add(64)
      ..add(67);
    final player = Player(synth)
      ..setMinimumPitch(60)
      ..setMaximumPitch(72)
      ..setMinimumVelocity(0.8)
      ..setMaximumVelocity(1)
      ..setMinimumGap(0)
      ..setMaximumGap(0)
      ..setMinimumLength(0.2)
      ..setMaximumLength(0.4)
      ..setScale(scale);
    addTearDown(player.dispose);

    expect(renderPeak(), lessThan(0.001), reason: 'silent before play()');

    player.play();
    var peak = 0.0;
    for (var i = 0; i < 20 && peak <= 0.01; i++) {
      peak = renderPeak();
    }
    expect(peak, greaterThan(0.01), reason: 'the player must drive the synth');

    player.stop();
    synth.allNotesOff();
  });

  group('dispose order (upstream #1181)', () {
    /// A player with notes far longer than the test sounding on a fresh
    /// synth, rendered by a playing sound. The caller disposes all three.
    (Player, Sound, Synth) soundingPlayer() {
      final synth = Synth()..addSineVoices(8, attack: 0.001, release: 0.05);
      final sound = Sound.fromSynth(synth)..play();
      pumpUntilReady(sys, sound);
      expect(pumpVoices(sys, synth, 8), 8, reason: 'voices should clone');
      final player = Player(synth)
        ..setMinimumGap(0)
        ..setMaximumGap(0)
        ..setMinimumLength(1000)
        ..setMaximumLength(1000)
        ..setVoices(4)
        ..play();
      expect(renderPeak(), greaterThan(0.001), reason: 'notes are sounding');
      return (player, sound, synth);
    }

    test('the synth can be disposed right after the player', () {
      final (player, sound, synth) = soundingPlayer();
      // Back to back, no block rendered in between: the retiring player's
      // note-offs run on the next block, after the synth is gone. libYSE 3.1
      // dereferenced the freed synth there.
      sound.dispose();
      player.dispose();
      synth.dispose();
      renderPeak();
    });

    test('a player and synth disposed before close() leave the next session '
        'unharmed', () {
      final (player, sound, synth) = soundingPlayer();
      sound.dispose();
      player.dispose();
      synth.dispose();
      // No block renders before close(): the retired player is reaped in the
      // next session's first render, which libYSE 3.1 crashed in.
      sys.close();
      sys.initOffline();
      renderPeak();

      // The new session still plays a synth.
      final next = newSynth()..addSineVoices(2, attack: 0.001);
      final nextSound = Sound.fromSynth(next)..play();
      addTearDown(nextSound.dispose);
      pumpUntilReady(sys, nextSound);
      expect(pumpVoices(sys, next, 2), 2);
      next.noteOn(60);
      expect(renderPeak(), greaterThan(0.001));
      next.allNotesOff();
    });
  });
}
