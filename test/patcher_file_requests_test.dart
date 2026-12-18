// Integration tests for Patcher.fileRequestsInFlight and
// Patcher.fileRequestsDropped (issue #146): the host sees the file requests
// a patch still has open and the ones the engine refused.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md).
@TestOn('vm')
library;

import 'dart:async';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  final sys = System.instance;
  setUpAll(sys.initOffline);
  tearDownAll(sys.close);

  Patcher newPatcher() {
    final p = Patcher();
    addTearDown(p.dispose);
    return p;
  }

  /// Plays [p] so it renders, which delivers its finished requests.
  void play(Patcher p) {
    final sound = Sound.fromPatcher(p)..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
  }

  void pump() {
    sys.update();
    sys.renderOffline(1);
  }

  /// Pumps the engine and the event loop until [condition] holds.
  Future<void> pumpUntil(bool Function() condition, String reason) async {
    final clock = Stopwatch()..start();
    while (!condition()) {
      if (clock.elapsed > const Duration(seconds: 5)) fail(reason);
      pump();
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  /// Installs a resolver on [p] that leaves every request unanswered, and
  /// returns the answers to complete.
  List<Completer<String?>> holdRequests(Patcher p) {
    final answers = <Completer<String?>>[];
    p.pathResolverTimeout = const Duration(minutes: 1);
    p.pathResolver = (_) {
      final answer = Completer<String?>();
      answers.add(answer);
      return answer.future;
    };
    return answers;
  }

  test('both counts are 0 for a patch without files and after dispose', () {
    final p = Patcher();
    expect(p.fileRequestsInFlight, 0);
    expect(p.fileRequestsDropped, 0);
    p.dispose();
    expect(p.fileRequestsInFlight, 0);
    expect(p.fileRequestsDropped, 0);
  });

  test('a request is in flight until the resolver answers', () async {
    final p = newPatcher();
    final answers = holdRequests(p);
    final coll = p.createObject(Obj.gColl);
    coll.sendList(0, 'read a.txt');
    expect(p.fileRequestsInFlight, 1);
    await pumpUntil(() => answers.length == 1, 'the resolver was not asked');
    expect(p.fileRequestsInFlight, 1);

    answers.single.complete(null);
    await pumpUntil(() => p.fileRequestsInFlight == 0, 'still in flight');
    expect(p.fileRequestsDropped, 0, reason: 'a refusal is not a loss');
  });

  test('a finished request keeps its place until a render', () async {
    final p = newPatcher(); // not played, so nothing is delivered
    p.pathResolver = (_) => null;
    final coll = p.createObject(Obj.gColl);
    for (var i = 0; i < 4; i++) {
      coll.sendList(0, 'read $i.txt');
    }
    await pumpUntil(() => p.fileRequestsInFlight == 0, 'still in flight');
    expect(p.fileRequestsDropped, 0);

    coll.sendList(0, 'read 4.txt');
    expect(p.fileRequestsDropped, 1);
    expect(p.fileRequestsInFlight, 0);

    // Rendering frees the places.
    play(p);
    for (var i = 0; i < 4; i++) {
      pump();
    }
    coll.sendList(0, 'read 5.txt');
    await pumpUntil(() => p.fileRequestsInFlight == 0, 'still in flight');
    expect(p.fileRequestsDropped, 1);
  });

  test('a ~buffer waits for a place, up to 64 messages', () async {
    final p = newPatcher();
    final answers = holdRequests(p);
    final buffer = p.createObject(
      Obj.dBuffer,
      args: 'patcher_file_requests_test 100',
    );
    play(p);
    for (var i = 0; i < 4; i++) {
      buffer.sendList(0, 'read $i.wav');
    }
    await pumpUntil(() => answers.length == 4, 'the resolver was not asked');
    expect(p.fileRequestsInFlight, 4);

    // No render in between: one would take the oldest message out of the
    // queue and make room for another.
    for (var i = 0; i < 64; i++) {
      buffer.sendList(0, 'fill sin 220');
    }
    expect(p.fileRequestsInFlight, 4, reason: 'waiting messages do not count');
    expect(p.fileRequestsDropped, 0);

    buffer.sendList(0, 'fill sin 220');
    expect(p.fileRequestsDropped, 1);
  });
}
