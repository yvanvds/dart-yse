// Integration tests for Patcher.pathResolver, the host file path resolver
// (issue #107): a resolver places the files a patch reads and writes, may
// answer asynchronously, can refuse, may throw without breaking the file
// job, and every native request block is freed — including requests still
// pending when the resolver is removed or the patcher disposed.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md).
@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/src/patcher.dart' show patcherPathRequestsFreed;
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  late System sys;
  late Directory work;
  late Directory store;
  late Directory savedCwd;
  late String savedLogfile;

  setUpAll(() {
    // The log file opens in the working directory, on the first message no
    // one listens for, and stays open. That would be a scratch folder, which
    // Windows then refuses to delete.
    savedLogfile = Log.instance.logfile;
    Log.instance.logfile = '';
    sys = System.instance;
    sys.initOffline();
  });

  tearDownAll(() {
    sys.close();
    Log.instance.logfile = savedLogfile;
  });

  setUp(() {
    // Without a resolver, writes land in the working directory: run each
    // test in a scratch one, and give the resolver a separate store.
    savedCwd = Directory.current;
    work = Directory.systemTemp.createTempSync('yse_resolver_cwd_');
    store = Directory.systemTemp.createTempSync('yse_resolver_store_');
    Directory.current = work;
    addTearDown(() {
      Directory.current = savedCwd;
      work.deleteSync(recursive: true);
      store.deleteSync(recursive: true);
    });
  });

  Patcher newPatcher() {
    final p = Patcher();
    addTearDown(p.dispose);
    return p;
  }

  String inStore(String name) => '${store.path}${Platform.pathSeparator}$name';

  /// Pumps the engine and the event loop until [condition] holds or
  /// [timeout] passes.
  Future<void> pumpUntil(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 5),
    String? reason,
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail(reason ?? 'condition not met within $timeout');
      }
      sys.update();
      sys.renderOffline(1);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  /// Pumps for [duration] whatever happens.
  Future<void> pumpFor(Duration duration) async {
    final deadline = DateTime.now().add(duration);
    while (DateTime.now().isBefore(deadline)) {
      sys.update();
      sys.renderOffline(1);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  /// Plays [p] so it renders: a read reaches its object while it does.
  void play(Patcher p) {
    final sound = Sound.fromPatcher(p)..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
  }

  List<String> captureLog() {
    final log = Log.instance;
    final level = log.level;
    log.level = LogLevel.warning;
    addTearDown(() => log.level = level);
    final lines = <String>[];
    final sub = log.messages.listen(lines.add);
    addTearDown(sub.cancel);
    return lines;
  }

  PHandle coll(Patcher p) {
    final c = p.createObject(Obj.gColl);
    c.sendList(0, 'store 1 hello');
    return c;
  }

  /// Wires [outlet] of [c] to a `.s` named [name] and collects what it
  /// sends.
  List<PatcherMessage> collect(Patcher p, PHandle c, int outlet, String name) {
    final send = p.createObject(Obj.gSend, args: name);
    p.connect(c, outlet: outlet, to: send, inlet: 0);
    final got = <PatcherMessage>[];
    final sub = p.messages.where((m) => m.address == name).listen(got.add);
    addTearDown(sub.cancel);
    return got;
  }

  /// What the data outlet of the `.coll` [c] sends.
  List<PatcherMessage> dataOf(Patcher p, PHandle c, [String name = 'data']) =>
      collect(p, c, 0, name);

  /// The bangs from the file outlet of the `.coll` [c], one per finished
  /// read.
  List<PatcherMessage> readsOf(Patcher p, PHandle c, [String name = 'read']) =>
      collect(p, c, 3, name);

  group('without the engine', () {
    test('a fresh patcher has no resolver and the default timeout', () {
      final p = newPatcher();
      expect(p.pathResolver, isNull);
      expect(p.pathResolverTimeout, Patcher.defaultPathResolverTimeout);
      expect(Patcher.defaultPathResolverTimeout, const Duration(seconds: 5));
    });

    test('the timeout must be 1 ms to 2^32 - 1 ms', () {
      final p = newPatcher();
      expect(() => p.pathResolverTimeout = Duration.zero, throwsArgumentError);
      expect(
        () => p.pathResolverTimeout = const Duration(microseconds: 500),
        throwsArgumentError,
      );
      expect(
        () => p.pathResolverTimeout = const Duration(milliseconds: 0x100000000),
        throwsArgumentError,
      );
      p.pathResolverTimeout = const Duration(milliseconds: 250);
      expect(p.pathResolverTimeout, const Duration(milliseconds: 250));
      p.pathResolver = (_) => null;
      p.pathResolverTimeout = const Duration(seconds: 2); // re-installs
      expect(p.pathResolverTimeout, const Duration(seconds: 2));
    });

    test('a disposed patcher refuses a resolver', () {
      final p = Patcher()..dispose();
      expect(() => p.pathResolver = (_) => null, throwsStateError);
      expect(
        () => p.pathResolverTimeout = const Duration(seconds: 1),
        throwsStateError,
      );
    });

    test('PatcherFileRequest describes itself', () {
      final p = newPatcher();
      final r = PatcherFileRequest(
        patcher: p,
        name: 'a.txt',
        access: PatcherFileAccess.write,
        objectType: '.coll',
        objectId: 3,
      );
      expect(r.toString(), 'PatcherFileRequest(write "a.txt" by .coll #3)');
    });
  });

  test(
    'a write goes where the resolver says, with the request filled in',
    () async {
      final p = newPatcher();
      final c = coll(p);
      final requests = <PatcherFileRequest>[];
      p.pathResolver = (r) {
        requests.add(r);
        return inStore(r.name);
      };

      c.sendList(0, 'write scores.txt');
      final file = File(inStore('scores.txt'));
      await pumpUntil(
        () => file.existsSync() && file.readAsStringSync().contains('hello'),
      );
      expect(File('${work.path}/scores.txt').existsSync(), isFalse);

      final r = requests.single;
      expect(r.name, 'scores.txt');
      expect(r.access, PatcherFileAccess.write);
      expect(r.objectType, Obj.gColl);
      expect(r.objectId, c.id);
      expect(identical(r.patcher, p), isTrue);
    },
  );

  test('an absolute write outside the working directory is allowed', () async {
    // Without a resolver the engine refuses this (upstream #1315).
    final p = newPatcher();
    p.pathResolver = (r) => r.name;
    final target = File(inStore('abs.txt'));
    coll(p).sendList(0, 'write ${target.path}');
    await pumpUntil(
      () => target.existsSync() && target.readAsStringSync().contains('hello'),
    );
  });

  test('an asynchronous resolver round-trips a write and a read', () async {
    final p = newPatcher();
    final accesses = <PatcherFileAccess>[];
    p.pathResolver = (r) async {
      accesses.add(r.access);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return inStore(r.name);
    };

    coll(p).sendList(0, 'write notes.txt');
    final file = File(inStore('notes.txt'));
    await pumpUntil(
      () => file.existsSync() && file.readAsStringSync().contains('hello'),
    );

    // A second, empty .coll reads it back.
    final reader = p.createObject(Obj.gColl);
    final got = dataOf(p, reader);
    final reads = readsOf(p, reader);
    play(p);

    reader.sendList(0, 'read notes.txt');
    await pumpUntil(() => reads.isNotEmpty, reason: 'the read never arrived');
    reader.sendInt(0, 1);
    await pumpUntil(() => got.isNotEmpty);
    expect(got.single.value, const BusString('hello'));
    expect(accesses, [PatcherFileAccess.write, PatcherFileAccess.read]);
  });

  test('answers out of order still write in the order sent', () async {
    // Upstream #1376.
    final p = newPatcher();
    final answers = <Completer<String?>>[];
    p.pathResolver = (r) {
      final answer = Completer<String?>();
      answers.add(answer);
      return answer.future;
    };
    final c = p.createObject(Obj.gColl);
    c.sendList(0, 'store 1 first');
    c.sendList(0, 'write same.txt');
    c.sendList(0, 'store 1 second');
    c.sendList(0, 'write same.txt');
    await pumpUntil(() => answers.length == 2);

    final file = File(inStore('same.txt'));
    answers[1].complete(file.path);
    await pumpFor(const Duration(milliseconds: 100));
    expect(file.existsSync(), isFalse, reason: 'the second waits its turn');

    answers[0].complete(file.path);
    await pumpUntil(
      () => file.existsSync() && file.readAsStringSync().contains('second'),
      reason: 'the second write did not land last',
    );
    await pumpFor(const Duration(milliseconds: 100));
    expect(file.readAsStringSync(), contains('second'));
    expect(file.readAsStringSync(), isNot(contains('first')));
  });

  test('a refusal writes nothing, and the job thread carries on', () async {
    final p = newPatcher();
    final seen = <String>[];
    p.pathResolver = (r) {
      seen.add(r.name);
      return r.name == 'secret.txt' ? null : inStore(r.name);
    };
    final c = coll(p);

    c.sendList(0, 'write secret.txt');
    await pumpUntil(() => seen.contains('secret.txt'));
    c.sendList(0, 'write open.txt');
    final open = File(inStore('open.txt'));
    await pumpUntil(() => open.existsSync());
    expect(File(inStore('secret.txt')).existsSync(), isFalse);
    expect(File('${work.path}/secret.txt').existsSync(), isFalse);
  });

  test('a refused read leaves the object as it was', () async {
    final p = newPatcher();
    File(inStore('data.txt')).writeAsStringSync('1, bye;\n');
    final refused = coll(p); // holds 1 -> hello
    final allowed = p.createObject(Obj.gColl);
    p.pathResolver = (r) => r.objectId == refused.id ? null : r.name;
    final refusedGot = dataOf(p, refused, 'refused');
    final refusedReads = readsOf(p, refused, 'refusedRead');
    final allowedGot = dataOf(p, allowed, 'allowed');
    final allowedReads = readsOf(p, allowed, 'allowedRead');
    play(p);

    refused.sendList(0, 'read ${inStore('data.txt')}');
    allowed.sendList(0, 'read ${inStore('data.txt')}');
    // Once the later read is in, the earlier one has been settled too.
    await pumpUntil(
      () => allowedReads.isNotEmpty,
      reason: 'the read never arrived',
    );
    expect(refusedReads, isEmpty);

    allowed.sendInt(0, 1);
    refused.sendInt(0, 1);
    await pumpUntil(() => allowedGot.isNotEmpty && refusedGot.isNotEmpty);
    expect(allowedGot.single.value, const BusString('bye'));
    expect(refusedGot.single.value, const BusString('hello'));
  });

  test('a resolver that throws refuses the request and logs it', () async {
    final log = captureLog();
    final p = newPatcher();
    p.pathResolver = (r) {
      if (r.name == 'boom.txt') throw StateError('resolver exploded');
      return inStore(r.name);
    };
    final c = coll(p);

    c.sendList(0, 'write boom.txt');
    await pumpUntil(
      () => log.any(
        (l) => l.contains('path resolver threw') && l.contains('exploded'),
      ),
    );
    expect(File(inStore('boom.txt')).existsSync(), isFalse);

    // The file job was not wedged: the next write goes through.
    c.sendList(0, 'write after.txt');
    await pumpUntil(() => File(inStore('after.txt')).existsSync());
  });

  test('an asynchronous error is refused and logged too', () async {
    final log = captureLog();
    final p = newPatcher();
    p.pathResolver = (r) => Future<String?>.error(ArgumentError('async boom'));
    coll(p).sendList(0, 'write x.txt');
    await pumpUntil(() => log.any((l) => l.contains('async boom')));
    expect(File(inStore('x.txt')).existsSync(), isFalse);
  });

  test('an over-long answer is refused and logged', () async {
    final log = captureLog();
    final p = newPatcher();
    p.pathResolver = (r) => '${store.path}/${'a' * 600}.txt';
    coll(p).sendList(0, 'write long.txt');
    await pumpUntil(() => log.any((l) => l.contains('512 bytes or more')));
  });

  test('an unanswered request times out and frees the job', () async {
    final p = newPatcher();
    p.pathResolverTimeout = const Duration(milliseconds: 100);
    final late = Completer<String?>();
    p.pathResolver = (r) =>
        r.name == 'slow.txt' ? late.future : inStore(r.name);
    final c = coll(p);
    play(p);

    c.sendList(0, 'write slow.txt');
    await pumpFor(const Duration(milliseconds: 400));
    // A late answer is refused by the engine: nothing is written.
    late.complete(inStore('slow.txt'));
    await pumpFor(const Duration(milliseconds: 100));
    expect(File(inStore('slow.txt')).existsSync(), isFalse);

    c.sendList(0, 'write fast.txt');
    await pumpUntil(() => File(inStore('fast.txt')).existsSync());
  });

  test('removing the resolver restores the working-directory rules', () async {
    final p = newPatcher();
    var asked = 0;
    p.pathResolver = (r) {
      asked++;
      return inStore(r.name);
    };
    p.pathResolver = null;
    expect(p.pathResolver, isNull);

    coll(p).sendList(0, 'write local.txt');
    final local = File('${work.path}/local.txt');
    await pumpUntil(local.existsSync);
    expect(asked, 0);
    expect(File(inStore('local.txt')).existsSync(), isFalse);
  });

  test('replacing the resolver needs no re-install', () async {
    final p = newPatcher();
    p.pathResolver = (r) => null;
    p.pathResolver = (r) => inStore('replaced-${r.name}');
    coll(p).sendList(0, 'write r.txt');
    await pumpUntil(() => File(inStore('replaced-r.txt')).existsSync());
  });

  test('a patcher disposed while a request is pending', () async {
    final freedBefore = patcherPathRequestsFreed;
    final p = Patcher();
    final pending = Completer<String?>();
    var asked = 0;
    p.pathResolver = (r) {
      asked++;
      return pending.future;
    };
    final c = coll(p);
    c.sendList(0, 'write gone.txt');
    await pumpUntil(() => asked == 1);

    p.dispose();
    expect(p.pathResolver, isNull);
    // Answering a request whose patcher is gone is harmless.
    pending.complete(inStore('gone.txt'));
    await pumpFor(const Duration(milliseconds: 100));
    expect(File(inStore('gone.txt')).existsSync(), isFalse);
    expect(patcherPathRequestsFreed - freedBefore, 1);
  });

  test(
    'requests queued when the resolver goes are freed and refused',
    () async {
      final freedBefore = patcherPathRequestsFreed;
      final p = newPatcher();
      var asked = 0;
      p.pathResolver = (r) {
        asked++;
        return inStore(r.name);
      };
      final c = coll(p);
      // Let the engine ask, but remove the resolver before this isolate's
      // event loop delivers the requests.
      for (var i = 0; i < 4; i++) {
        c.sendList(0, 'write q$i.txt');
      }
      sleep(const Duration(milliseconds: 200));
      p.pathResolver = null;
      await pumpFor(const Duration(milliseconds: 200));
      expect(asked, 0, reason: 'the requests reached a removed resolver');
      expect(patcherPathRequestsFreed - freedBefore, 4);
      for (var i = 0; i < 4; i++) {
        expect(File(inStore('q$i.txt')).existsSync(), isFalse);
        expect(File('${work.path}/q$i.txt').existsSync(), isFalse);
      }
    },
  );

  test('System.close removes every resolver', () {
    // Run last: it closes the shared session, then reopens it.
    final p = newPatcher();
    p.pathResolver = (r) => null;
    sys.close();
    expect(p.pathResolver, isNull);
    sys.initOffline();
  });
}
