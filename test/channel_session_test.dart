// Integration tests for channel writes outside a session (issue #105): the
// pre-built channels ([Channel.master], [Channel.fx], …) are engine-owned
// members that outlive a session, but their implementation only exists
// between `System.initOffline()` and `System.close()`. A write before init or
// after close used to segfault the process; since libYSE 3.3 (upstream #1352)
// the engine's writers are no-ops then, and the wrapper passes them through.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md).
//
// Like `system_session_test.dart` this suite owns the session per test: the
// point is what happens while there is none. A crash here takes the whole test
// process down rather than failing one test.
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';

/// Every write [Channel] exposes whose engine call needs a live channel.
void writeEverything(Channel ch) {
  final fx = DspObject.lowpass();
  ch.volume = 0.5;
  ch.virtual = false;
  ch.attachReverb();
  ch.moveTo(Channel.master);
  ch.dsp = fx;
  expect(ch.dsp, isNull, reason: 'a refused insert must not be held');
  ch.dsp = null;
  fx.dispose();
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  final sys = System.instance;

  final singletons = <String, Channel Function()>{
    'master': () => Channel.master,
    'fx': () => Channel.fx,
    'music': () => Channel.music,
    'ambient': () => Channel.ambient,
    'voice': () => Channel.voice,
    'gui': () => Channel.gui,
  };

  // Runs first in a fresh process (one suite per process when run alone), so
  // the engine has never been initialised; after an earlier suite in a full
  // run the engine is closed, the other half of the same state.
  group('with no session', () {
    for (final MapEntry(:key, :value) in singletons.entries) {
      test('writes to Channel.$key are no-ops', () {
        final ch = value();
        expect(ch.isValid, isFalse);
        writeEverything(ch);
        expect(ch.isValid, isFalse);
      });
    }
  });

  group('after close', () {
    test('writes to the pre-built channels are no-ops', () {
      sys.initOffline();
      expect(Channel.master.isValid, isTrue);
      Channel.master.volume = 0.8;
      sys.close();

      for (final MapEntry(:key, :value) in singletons.entries) {
        final ch = value();
        expect(ch.isValid, isFalse, reason: key);
        writeEverything(ch);
      }
    });

    test(
      'writes to a created channel that outlived the session are no-ops',
      () {
        sys.initOffline();
        final ch = Channel.create('orphan', parent: Channel.master);
        sys.close();
        addTearDown(ch.dispose);

        expect(ch.isValid, isFalse);
        writeEverything(ch);
      },
    );

    test('moving a live channel under a dead parent is a no-op', () {
      sys.initOffline();
      final orphan = Channel.create('orphan', parent: Channel.master);
      sys.close();
      addTearDown(orphan.dispose);

      sys.initOffline();
      addTearDown(sys.close);
      final live = Channel.create('live', parent: Channel.master);
      addTearDown(live.dispose);

      // Let the new channel's implementation reach the audio side first, so
      // the move is actually applied rather than left queued.
      void settle() {
        for (var i = 0; i < 20; i++) {
          sys.update();
          sys.renderOffline(1);
        }
      }

      settle();
      live.moveTo(orphan);
      settle();
      expect(live.isValid, isTrue);
    });
  });

  test('a new session still takes writes to Channel.master', () {
    sys.initOffline();
    addTearDown(sys.close);
    Channel.master.volume = 0.25;
    expect(Channel.master.volume, closeTo(0.25, 1e-6));
    Channel.master.virtual = false;
    expect(Channel.master.virtual, isFalse);
    Channel.master.virtual = true;
  });
}
