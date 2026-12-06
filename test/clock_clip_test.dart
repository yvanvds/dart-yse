// Integration smoke tests for the DomainClock + ClipTransport wrappers
// (issue #21).
//
// These touch the real engine through `libyse.dll` / `libyse.so`, so they
// require the library to be resolvable — set `YSE_DLL_PATH` to the directory
// holding it (see README / CLAUDE.md):
//
//   Windows:  $env:YSE_DLL_PATH = "$PWD\third_party\yse-soundengine\build\bin"
//             dart test
//   Linux:    export YSE_DLL_PATH="$PWD/third_party/yse-soundengine/build/bin"
//             dart test
//
// Threading (CLAUDE.md Boundaries): everything runs on the one isolate that
// calls `System.initOffline()`. The offline path is headless — it drives the
// engine (and therefore the beat clocks) via `renderOffline()` rather than an
// audio device, so the suite does not depend on an openable device or on MIDI
// hardware.
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  late System sys;

  setUpAll(() {
    sys = System.instance;
    sys.initOffline();
  });

  tearDownAll(() {
    sys.close();
  });

  // Unique clock names per test keep the shared engine's name registry from
  // colliding across cases (first registration of a name wins).
  var seq = 0;
  String freshName(String base) => '$base-${seq++}';

  group('ClipEvent', () {
    test('defaults to full velocity and no bend', () {
      const e = ClipEvent(
        startBeat: 1.5,
        durationBeats: 0.5,
        channel: 1,
        pitch: 60,
      );
      expect(e.velocity, 1.0);
      expect(e.pitchBend, 0.0);
      expect(e.startBeat, 1.5);
      expect(e.durationBeats, 0.5);
      expect(e.channel, 1);
      expect(e.pitch, 60);
    });
  });

  group('DomainClock', () {
    test('create, exists, and dispose round-trip', () {
      final name = freshName('rt');
      final clock = DomainClock(name, tempo: 120);
      expect(clock.exists, isTrue);
      expect(clock.currentTempo, closeTo(120, 0.001));

      clock.dispose();
      expect(clock.exists, isFalse);
      // Idempotent.
      clock.dispose();
    });

    test('duplicate name is rejected (first registration wins)', () {
      final name = freshName('dup');
      final a = DomainClock(name, tempo: 100);
      // Routed through checkStatus (engine 3.0 returns YseStatus): the
      // exception carries the engine status, not a hand-rolled message.
      expect(
        () => DomainClock(name, tempo: 200),
        throwsA(
          isA<YseException>().having((e) => e.status, 'status', isNotNull),
        ),
      );
      a.dispose();
    });

    test('beat position advances while the engine renders', () {
      final clock = DomainClock(freshName('run'), tempo: 120);
      addTearDown(clock.dispose);

      final start = clock.beatPosition;
      sys.renderOffline(256);
      final after = clock.beatPosition;

      expect(
        after,
        greaterThan(start),
        reason:
            'a positive-tempo clock must integrate forward as blocks render',
      );
    });

    test('a paused (tempo 0) clock holds its beat position', () {
      final clock = DomainClock(freshName('pause'), tempo: 120);
      addTearDown(clock.dispose);

      sys.renderOffline(64);
      // setTempo is queued to the audio thread and takes effect at the next
      // block boundary, so render a few blocks for it to settle before
      // sampling.
      clock.setTempo(0); // instant stop
      sys.renderOffline(16);
      expect(clock.currentTempo, closeTo(0, 0.001));

      final held = clock.beatPosition;
      sys.renderOffline(256);
      expect(
        clock.beatPosition,
        closeTo(held, 1e-6),
        reason: 'a tempo-0 clock must not advance',
      );
    });

    test('unknown clock reports zero, not a crash', () {
      final clock = DomainClock(freshName('gone'), tempo: 90);
      clock.dispose();
      expect(clock.exists, isFalse);
      expect(clock.beatPosition, 0.0);
      expect(clock.currentTempo, 0.0);
      expect(clock.hostOwned, isFalse);
    });
  });

  // Issue #108: libYSE 3.2's host-owned flag (yse-soundengine#1254).
  group('DomainClock.hostOwned', () {
    test('a new clock starts shared; the flag reads back both ways', () {
      final clock = DomainClock(freshName('ho'), tempo: 120);
      addTearDown(clock.dispose);
      expect(clock.hostOwned, isFalse);

      clock.hostOwned = true;
      expect(clock.hostOwned, isTrue);

      clock.hostOwned = false;
      expect(clock.hostOwned, isFalse);
    });

    test('the create path can flag the clock at once', () {
      final clock = DomainClock(freshName('hoc'), tempo: 100, hostOwned: true);
      addTearDown(clock.dispose);
      expect(clock.hostOwned, isTrue);
      expect(clock.currentTempo, closeTo(100, 0.001));
    });

    test('setTempo from the host still changes a host-owned clock', () {
      final clock = DomainClock(freshName('hot'), tempo: 120, hostOwned: true);
      addTearDown(clock.dispose);

      clock.setTempo(90);
      sys.renderOffline(16);
      expect(clock.currentTempo, closeTo(90, 0.001));
      expect(clock.hostOwned, isTrue);
    });

    test('setting the flag on a disposed clock throws', () {
      final clock = DomainClock(freshName('hod'), tempo: 120);
      clock.dispose();
      expect(clock.hostOwned, isFalse);
      expect(
        () => clock.hostOwned = true,
        // Matched by name: the public surface does not re-export YseStatus.
        throwsA(
          isA<YseException>().having(
            (e) => e.status?.name,
            'status',
            'YSE_ERR_INVALID_ARGUMENT',
          ),
        ),
      );
    });

    test('a recreated clock starts shared again', () {
      final name = freshName('hor');
      final first = DomainClock(name, tempo: 120, hostOwned: true);
      first.dispose();
      // The engine retires a destroyed clock at the next block.
      sys.renderOffline(4);
      final second = DomainClock(name, tempo: 120);
      addTearDown(second.dispose);
      expect(second.hostOwned, isFalse);
    });

    test('a patch .transport cannot retempo a host-owned clock', () {
      final name = freshName('hop');
      final clock = DomainClock(name, tempo: 120, hostOwned: true);
      addTearDown(clock.dispose);

      final patcher = Patcher();
      addTearDown(patcher.dispose);
      final transport = patcher.createObject(Obj.gTransport, args: '$name 90');
      sys.renderOffline(4);
      // First registration wins: joining did not retempo the clock.
      expect(clock.currentTempo, closeTo(120, 0.001));

      transport.sendList(0, 'stop');
      transport.sendList(0, 'tempo 60');
      sys.renderOffline(16);
      expect(
        clock.currentTempo,
        closeTo(120, 0.001),
        reason: 'a host-owned clock ignores .transport tempo writes',
      );

      // Given back to the patches, the same lever works again.
      clock.hostOwned = false;
      transport.sendList(0, 'stop');
      sys.renderOffline(16);
      expect(clock.currentTempo, closeTo(0, 0.001));
    });
  });

  group('ClipTransport', () {
    test('binds to a clock and toggles play/stop', () {
      final clock = DomainClock(freshName('clip'), tempo: 120);
      addTearDown(clock.dispose);
      final clip = ClipTransport(clock);
      addTearDown(clip.dispose);

      expect(clip.isPlaying, isFalse);

      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 1, channel: 1, pitch: 60),
        ClipEvent(
          startBeat: 1,
          durationBeats: 1,
          channel: 1,
          pitch: 64,
          velocity: 0.5,
          pitchBend: 0.25,
        ),
      ], loopBeats: 4);

      clip.play();
      expect(clip.isPlaying, isTrue);
      sys.renderOffline(256); // let the audio thread pick the events up
      expect(clip.isPlaying, isTrue);

      clip.stop();
      expect(clip.isPlaying, isFalse);
    });

    test('event list is replaceable while playing', () {
      final clock = DomainClock(freshName('swap'), tempo: 140);
      addTearDown(clock.dispose);
      final clip = ClipTransport(clock);
      addTearDown(clip.dispose);

      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 2, channel: 1, pitch: 48),
      ], loopBeats: 2);
      clip.play();
      sys.renderOffline(128);

      // Swap the list mid-flight — must not throw and playback continues.
      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 1, channel: 2, pitch: 72),
        ClipEvent(startBeat: 1, durationBeats: 1, channel: 2, pitch: 76),
      ], loopBeats: 2);
      sys.renderOffline(128);
      expect(clip.isPlaying, isTrue);

      // Clearing the list is also legal.
      clip.setEvents(const [], loopBeats: 0);
      sys.renderOffline(64);

      clip.stop();
      expect(clip.isPlaying, isFalse);
    });

    test('binding to a nonexistent clock throws', () {
      final clock = DomainClock(freshName('temp'), tempo: 120);
      clock.dispose(); // clock no longer live
      expect(
        () => ClipTransport(clock),
        throwsA(
          isA<YseException>().having((e) => e.status, 'status', isNotNull),
        ),
      );
    });

    test('dispose is idempotent', () {
      final clock = DomainClock(freshName('idem'), tempo: 120);
      addTearDown(clock.dispose);
      final clip = ClipTransport(clock);
      clip.dispose();
      clip.dispose(); // no throw
    });
  });
}
