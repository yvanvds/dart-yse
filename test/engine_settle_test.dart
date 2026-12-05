// Unit tests for EngineSettle (#130), the wrapper's model of when the engine
// has let go of a destroyed sound's borrows (upstream
// yvanvds/yse-soundengine#1337). Pure Dart: no engine is loaded, the System
// calls that drive the model are made directly. Each test file runs in its
// own isolate, so the static state starts fresh here; every test closes the
// session it opens to leave nothing parked.
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/src/ffi_helpers.dart' show EngineSettle;

void main() {
  const settle = EngineSettle.settleTicks;

  setUp(() {
    EngineSettle.sessionOpened();
    // Process whatever an earlier test left queued.
    EngineSettle.rendered(EngineSettle.queuedUpdates);
  });
  tearDown(EngineSettle.sessionClosed);

  test('an offline park is released after settleTicks update + render', () {
    EngineSettle.park([Object()]);
    for (var i = 0; i < settle - 1; i++) {
      EngineSettle.updated(audioFlowed: false);
      EngineSettle.rendered(1);
    }
    expect(EngineSettle.pending, 1);
    EngineSettle.updated(audioFlowed: false);
    expect(EngineSettle.pending, 1, reason: 'not processed until a render');
    EngineSettle.rendered(1);
    expect(EngineSettle.pending, 0);
  });

  test('renders process at most the queued updates', () {
    EngineSettle.park([Object()]);
    EngineSettle.rendered(1000);
    expect(EngineSettle.pending, 1, reason: 'no update was queued');
    for (var i = 0; i < settle; i++) {
      EngineSettle.updated(audioFlowed: false);
    }
    EngineSettle.rendered(settle - 1);
    expect(EngineSettle.pending, 1);
    EngineSettle.rendered(1);
    expect(EngineSettle.pending, 0);
  });

  test('updates queued before the park do not count toward it', () {
    for (var i = 0; i < 5; i++) {
      EngineSettle.updated(audioFlowed: false);
    }
    EngineSettle.park([Object()]);
    EngineSettle.rendered(5);
    expect(EngineSettle.pending, 1);
    for (var i = 0; i < settle; i++) {
      EngineSettle.updated(audioFlowed: false);
      EngineSettle.rendered(1);
    }
    expect(EngineSettle.pending, 0);
  });

  test('on a device, a callback since the last update processes one', () {
    EngineSettle.park([Object()]);
    // The first update's own call is processed by a callback the next
    // update reports, so settleTicks + 1 updates with audio flowing.
    for (var i = 0; i < settle; i++) {
      EngineSettle.updated(audioFlowed: true);
    }
    expect(EngineSettle.pending, 1);
    EngineSettle.updated(audioFlowed: true);
    expect(EngineSettle.pending, 0);
  });

  test('on a device, updates with no callback process nothing', () {
    EngineSettle.park([Object()]);
    for (var i = 0; i < 10; i++) {
      EngineSettle.updated(audioFlowed: false);
    }
    expect(EngineSettle.pending, 1, reason: 'paused or stalled device');
    // Each later callback processes one queued update, oldest first.
    for (var i = 0; i < settle - 1; i++) {
      EngineSettle.updated(audioFlowed: true);
    }
    expect(EngineSettle.pending, 1);
    EngineSettle.updated(audioFlowed: true);
    expect(EngineSettle.pending, 0);
    expect(EngineSettle.queuedUpdates, 10);
  });

  test('renders with no session open process nothing', () {
    EngineSettle.park([Object()]);
    EngineSettle.updated(audioFlowed: false);
    EngineSettle.sessionClosed();
    expect(EngineSettle.pending, 0, reason: 'close releases everything');
    EngineSettle.rendered(10);
    EngineSettle.sessionOpened();
    expect(EngineSettle.queuedUpdates, 1, reason: 'still queued');
  });

  test('a park with no session open is dropped at once', () {
    EngineSettle.sessionClosed();
    EngineSettle.park([Object()]);
    expect(EngineSettle.pending, 0);
  });

  test('deferDestroy waits for the last parked set holding the object', () {
    final shared = Object();
    var destroyed = 0;
    EngineSettle.park([shared]);
    EngineSettle.updated(audioFlowed: false);
    EngineSettle.rendered(1);
    EngineSettle.park([shared, Object()]);
    expect(EngineSettle.deferDestroy(shared, () => destroyed++), isTrue);
    expect(EngineSettle.deferDestroy(Object(), () {}), isFalse);

    for (var i = 0; i < settle - 1; i++) {
      EngineSettle.updated(audioFlowed: false);
      EngineSettle.rendered(1);
    }
    expect(EngineSettle.pending, 1, reason: 'the first set is released');
    expect(destroyed, 0, reason: 'the second still holds it');
    EngineSettle.updated(audioFlowed: false);
    EngineSettle.rendered(1);
    expect(EngineSettle.pending, 0);
    expect(destroyed, 1);
  });

  test('sessionClosed runs the deferred destroys', () {
    final parked = Object();
    var destroyed = 0;
    EngineSettle.park([parked]);
    EngineSettle.deferDestroy(parked, () => destroyed++);
    EngineSettle.sessionClosed();
    expect(destroyed, 1);
    expect(EngineSettle.deferDestroy(parked, () {}), isFalse);
  });
}
