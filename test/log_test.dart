// Integration tests for Log.messages (issue #76): every log line the engine
// hands to the stream bridge is freed exactly once, including lines still
// queued on the listener port when the last subscription is cancelled. Also
// the libYSE 3.2 line contract (upstream #1316, #1325, dart-yse #116): one
// message is one line of valid UTF-8, control characters escaped.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md):
//
//   Windows:  $env:YSE_DLL_PATH = "$PWD\third_party\yse-soundengine\build\bin"
//             dart test test/log_test.dart
//   Linux:    export YSE_DLL_PATH="$PWD/third_party/yse-soundengine/build/bin"
//             dart test test/log_test.dart
@TestOn('vm')
library;

import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:test/test.dart';
import 'package:yse/src/library.dart' show bindings;
import 'package:yse/src/log.dart' show logMessagesFreed;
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

  /// Polls [condition] until it holds or [timeout] passes.
  Future<void> waitFor(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('condition not met within $timeout');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test(
    'messages delivers lines sent while subscribed and frees each',
    () async {
      final log = Log.instance;
      final got = <String>[];
      final before = logMessagesFreed;
      final sub = log.messages.listen(got.add);

      for (var i = 0; i < 5; i++) {
        log.sendMessage('log_test delivered $i');
      }
      await waitFor(
        () => got.where((m) => m.contains('log_test delivered')).length == 5,
      );
      await sub.cancel();

      await waitFor(() => logMessagesFreed - before >= 5);
      for (var i = 0; i < 5; i++) {
        expect(got, contains(contains('log_test delivered $i')));
      }
    },
  );

  test('cancelling the last listener frees lines still in flight', () async {
    final log = Log.instance;
    final got = <String>[];
    final sub = log.messages.listen(got.add);

    final before = logMessagesFreed;
    const n = 50;
    for (var i = 0; i < n; i++) {
      log.sendMessage('log_test in flight $i');
    }
    // All n calls are still queued on the listener port: the bridge has not
    // had a turn of the event loop yet. Cancel without awaiting first.
    final cancelled = sub.cancel();
    expect(logMessagesFreed - before, 0, reason: 'nothing handled yet');
    await cancelled;

    // Closing the listener outright would drop the queued calls and leak
    // their strings; the drain marker makes the bridge free every one.
    await waitFor(() => logMessagesFreed - before >= n);
    expect(
      got.where((m) => m.contains('log_test in flight')),
      isEmpty,
      reason: 'nothing is delivered after the last listener cancels',
    );
  });

  test('a new subscription works while the previous bridge drains', () async {
    final log = Log.instance;

    final first = log.messages.listen((_) {});
    for (var i = 0; i < 10; i++) {
      log.sendMessage('log_test old bridge $i');
    }
    unawaited(first.cancel());

    final got = <String>[];
    final second = log.messages.listen(got.add);
    addTearDown(second.cancel);
    log.sendMessage('log_test new bridge');

    await waitFor(() => got.any((m) => m.contains('log_test new bridge')));
    expect(got.where((m) => m.contains('log_test old bridge')), isEmpty);
  });

  group('a message is one line of valid UTF-8 (libYSE 3.2)', () {
    /// Subscribes, runs [send], and returns the first line containing
    /// [marker].
    Future<String> capture(String marker, void Function() send) async {
      final got = <String>[];
      final sub = Log.instance.messages.listen(got.add);
      addTearDown(sub.cancel);
      send();
      await waitFor(() => got.any((m) => m.contains(marker)));
      return got.firstWhere((m) => m.contains(marker));
    }

    test('control characters arrive as visible escapes', () async {
      final line = await capture(
        'log_test ctl',
        () => Log.instance.sendMessage('log_test ctl a\nb\rc\td\x01e\x7Ff'),
      );
      expect(line, contains(r'log_test ctl a\nb\rc\td\x01e\x7Ff'));
      expect(line, isNot(contains('\n')));
      expect(line, isNot(contains('\r')));
    });

    test('line separators and bidi controls are escaped', () async {
      final line = await capture(
        'log_test uni',
        () => Log.instance.sendMessage('log_test uni a\u2028b\u0085c\u202Ed'),
      );
      expect(line, contains(r'log_test uni a\u{2028}b\u{0085}c\u{202E}d'));
    });

    test('other non-ASCII text arrives unchanged', () async {
      final line = await capture(
        'log_test text',
        () => Log.instance.sendMessage('log_test text café ♪ 音'),
      );
      expect(line, contains('log_test text café ♪ 音'));
    });

    test('invalid UTF-8 bytes arrive as hex escapes', () async {
      // Bytes Dart's encoder cannot produce, sent through the C API: the
      // bridge decodes them without a FormatException because the engine
      // escapes them first.
      final line = await capture('log_test bytes', () {
        final bytes = [...'log_test bytes '.codeUnits, 0xFF, 0xC3, 0x41, 0];
        using((arena) {
          final buf = arena<Uint8>(bytes.length);
          buf.asTypedList(bytes.length).setAll(0, bytes);
          bindings.log_send_message(bindings.log_get(), buf.cast());
        });
      });
      expect(line, contains(r'log_test bytes \xFF\xC3A'));
    });
  });
}
