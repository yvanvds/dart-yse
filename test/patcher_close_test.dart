// Integration tests for Patcher.close (issue #143): file requests still
// waiting on the path resolver finish before the patcher is disposed.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md).
@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  final sys = System.instance;
  setUpAll(sys.initOffline);
  tearDownAll(sys.close);

  late Directory store;
  setUp(() {
    store = Directory.systemTemp.createTempSync('yse_close_store_');
    addTearDown(() => store.deleteSync(recursive: true));
  });

  File inStore(String name) =>
      File('${store.path}${Platform.pathSeparator}$name');

  Patcher newPatcher() {
    final p = Patcher();
    addTearDown(p.dispose);
    return p;
  }

  /// Sends a `.coll` in [p] a `write` of [name], holding the text `hello`.
  void write(Patcher p, String name) => p.createObject(Obj.gColl)
    ..sendList(0, 'store 1 hello')
    ..sendList(0, 'write $name');

  bool isDisposed(Patcher p) => p.handle.address == 0;

  // Nothing here renders or updates the engine while close() waits: it must
  // not need either.

  test('a write sent in the same turn lands', () async {
    final p = newPatcher();
    p.pathResolver = (r) => inStore(r.name).path;
    write(p, 'a.txt');
    await p.close();
    expect(inStore('a.txt').readAsStringSync(), contains('hello'));
    expect(isDisposed(p), isTrue);
  });

  test('a write lands with an asynchronous resolver', () async {
    final p = newPatcher();
    p.pathResolver = (r) async {
      final file = inStore('sub${Platform.pathSeparator}${r.name}');
      await file.parent.create();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return file.path;
    };
    write(p, 'a.txt');
    await p.close();
    final file = inStore('sub${Platform.pathSeparator}a.txt');
    expect(file.readAsStringSync(), contains('hello'));
  });

  test('a request the resolver has not answered yet is waited for', () async {
    final p = newPatcher();
    final asked = Completer<void>();
    final answer = Completer<String?>();
    p.pathResolver = (_) {
      asked.complete();
      return answer.future;
    };
    write(p, 'a.txt');
    await asked.future.timeout(const Duration(seconds: 5));

    final closing = p.close();
    expect(isDisposed(p), isFalse);
    expect(p.pathResolver, isNotNull);
    answer.complete(inStore('a.txt').path);
    await closing;
    expect(inStore('a.txt').readAsStringSync(), contains('hello'));
    expect(isDisposed(p), isTrue);
  });

  test('a write lands after the sound was disposed', () async {
    final p = newPatcher();
    final sound = Sound.fromPatcher(p)..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
    p.pathResolver = (r) async => inStore(r.name).path;
    write(p, 'a.txt');
    sound.dispose();
    await p.close();
    expect(inStore('a.txt').readAsStringSync(), contains('hello'));
  });

  test('several patchers close together', () async {
    final patchers = [for (var i = 0; i < 3; i++) newPatcher()];
    for (final (i, p) in patchers.indexed) {
      p.pathResolver = (r) async => inStore(r.name).path;
      write(p, '$i.txt');
    }
    await Future.wait([for (final p in patchers) p.close()]);
    for (var i = 0; i < 3; i++) {
      expect(inStore('$i.txt').readAsStringSync(), contains('hello'));
    }
  });

  test('a refused request does not hold up the close', () async {
    final p = newPatcher();
    p.pathResolver = (_) => null;
    write(p, 'a.txt');
    await p.close(timeout: const Duration(minutes: 1));
    expect(isDisposed(p), isTrue);
    expect(store.listSync(), isEmpty);
  });

  test('the timeout ends the wait for an answer that never comes', () async {
    final log = Log.instance;
    final level = log.level;
    log.level = LogLevel.warning;
    addTearDown(() => log.level = level);
    final logged = log.messages
        .firstWhere((l) => l.contains('1 file request(s) unfinished'))
        .timeout(const Duration(seconds: 5));

    final p = newPatcher();
    p.pathResolver = (_) => Completer<String?>().future;
    write(p, 'a.txt');
    final clock = Stopwatch()..start();
    await p.close(timeout: const Duration(milliseconds: 100));
    expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(100));
    expect(isDisposed(p), isTrue);
    await logged;
  });

  test('with nothing in flight it disposes at once', () async {
    final p = newPatcher();
    final closing = p.close();
    expect(isDisposed(p), isTrue);
    await closing;
    await p.close();
    await (Patcher()..dispose()).close();
  });

  test('a second close shares the first, and dispose ends both', () async {
    final p = newPatcher();
    p.pathResolver = (_) => Completer<String?>().future;
    write(p, 'a.txt');
    final closing = p.close(timeout: const Duration(minutes: 1));
    expect(identical(p.close(), closing), isTrue);
    p.dispose();
    await closing;
    expect(isDisposed(p), isTrue);
  });
}
