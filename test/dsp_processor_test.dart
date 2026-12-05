// The DspProcessor core (#113): DspBlock, lifetime, block span checks, the
// worker-isolate rule, and the per-call overhead of a 128-sample block.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No engine session is
// opened: processors need none.
@TestOn('vm')
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// One one-pole lowpass impulse response, computed where it is called.
Float32List _impulseResponse() {
  final filter = OnePole()..frequency = 2000;
  final block = DspBlock(256)..samples[0] = 1;
  filter.process(block, block);
  filter.dispose();
  return Float32List.fromList(block.samples);
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  group('DspBlock', () {
    test('is zeroed native memory with a Float32List view', () {
      final block = DspBlock(130);
      expect(block.length, 130);
      expect(block.samples, everyElement(0));
      block.samples[3] = 0.5;
      expect(block.samples[3], 0.5);
      block.fill(2);
      expect(block.samples, everyElement(2));
      block.clear();
      expect(block.samples, everyElement(0));
    });

    test('fromList copies the values', () {
      final block = DspBlock.fromList([1, 2, 3]);
      expect(block.samples, [1, 2, 3]);
    });

    test('refuses a length below 1', () {
      expect(() => DspBlock(0), throwsRangeError);
      expect(() => DspBlock(-4), throwsRangeError);
    });

    test('a kept view stays valid after the block is dropped', () {
      Float32List view() => (DspBlock(64)..fill(0.25)).samples;
      final samples = view();
      // Allocate enough to give the collector a reason to run.
      for (var i = 0; i < 2000; i++) {
        DspBlock(1024);
      }
      expect(samples, everyElement(0.25));
    });
  });

  group('process span', () {
    test('defaults to the input length and writes in place', () {
      final filter = OnePole();
      final block = DspBlock(300)..fill(1);
      expect(filter.process(block, block), 300);
      filter.dispose();
    });

    test('processes only [length] samples', () {
      final filter = OnePole();
      final input = DspBlock(16)..fill(1);
      final output = DspBlock(16)..fill(7);
      expect(filter.process(input, output, length: 4), 4);
      expect(output.samples.sublist(4), everyElement(7));
      expect(output.samples[0], isNot(7));
      filter.dispose();
    });

    test('a length of 0 writes nothing', () {
      final filter = OnePole();
      final block = DspBlock(4)..fill(3);
      expect(filter.process(block, block, length: 0), 0);
      expect(block.samples, everyElement(3));
      filter.dispose();
    });

    test('throws RangeError for a short block or a length past the input', () {
      final filter = OnePole();
      final input = DspBlock(64);
      expect(() => filter.process(input, DspBlock(32)), throwsRangeError);
      expect(
        () => filter.process(input, DspBlock(128), length: 65),
        throwsRangeError,
      );
      expect(
        () =>
            filter.processSignal(input, DspBlock(64), frequency: DspBlock(10)),
        throwsRangeError,
      );
      filter.dispose();
    });
  });

  group('lifetime', () {
    test('dispose is idempotent and a disposed processor throws', () {
      final filter = Lores();
      expect(filter.isDisposed, isFalse);
      filter.dispose();
      filter.dispose();
      expect(filter.isDisposed, isTrue);
      expect(() => filter.cutoff, throwsStateError);
      expect(() => filter.cutoff = 100, throwsStateError);
      expect(() => filter.process(DspBlock(4), DspBlock(4)), throwsStateError);
    });

    test('an undisposed processor is left to the finalizer', () {
      for (var i = 0; i < 1000; i++) {
        BiquadCascade(capacity: 64).setCoefficients([1, 0, 0, 0, 0]);
      }
    });
  });

  group('threading', () {
    test(
      'a worker isolate that never called System.init() can process',
      () async {
        final here = _impulseResponse();
        final there = await Isolate.run(_impulseResponse);
        expect(there, here);
        expect(there[0], greaterThan(0));
      },
    );

    test('several isolates process at the same time', () async {
      final results = await Future.wait([
        for (var i = 0; i < 4; i++) Isolate.run(_impulseResponse),
      ]);
      final expected = _impulseResponse();
      for (final r in results) {
        expect(r, expected);
      }
    });

    test('a processor cannot be sent to another isolate', () async {
      final filter = OnePole();
      await expectLater(
        Isolate.run(() => filter.frequency),
        throwsA(isA<ArgumentError>()),
      );
      filter.dispose();
    });
  });

  test('overhead of one 128-sample process call', () {
    final filter = OnePole()..frequency = 1000;
    final block = DspBlock(128)..fill(0.5);
    const warmup = 20000;
    const runs = 200000;
    for (var i = 0; i < warmup; i++) {
      filter.process(block, block);
    }
    final sw = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      filter.process(block, block);
    }
    sw.stop();
    final perCall = sw.elapsedMicroseconds * 1000 / runs;

    for (var i = 0; i < warmup; i++) {
      filter.frequency;
    }
    final sw2 = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      filter.frequency;
    }
    sw2.stop();
    final getter = sw2.elapsedMicroseconds * 1000 / runs;

    final sw3 = Stopwatch()..start();
    var y = 0.0;
    for (var i = 0; i < runs ~/ 128; i++) {
      for (var s = 0; s < 128; s++) {
        y = filter.processSample(y * 0.5);
      }
    }
    sw3.stop();
    final perSampleBlock = sw3.elapsedMicroseconds * 1000 / (runs ~/ 128);

    // The wrapper and FFI cost alone: a call that processes nothing.
    final sw4 = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      filter.process(block, block, length: 0);
    }
    sw4.stop();
    final empty = sw4.elapsedMicroseconds * 1000 / runs;

    // What a copy-in / copy-out API would add per call: two 128-sample
    // copies between the Dart heap and native memory.
    final heap = Float32List(128);
    final sw5 = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      block.samples.setAll(0, heap);
      heap.setAll(0, block.samples);
    }
    sw5.stop();
    final copies = sw5.elapsedMicroseconds * 1000 / runs;

    // ignore: avoid_print
    print(
      'OnePole, 128-sample block: process() ${perCall.toStringAsFixed(0)} ns '
      'per call (${empty.toStringAsFixed(0)} ns with length 0); a getter '
      '${getter.toStringAsFixed(0)} ns; 128 processSample() calls '
      '${perSampleBlock.toStringAsFixed(0)} ns; copying 128 samples in and '
      'out ${copies.toStringAsFixed(0)} ns',
    );
    filter.dispose();
    // A loose ceiling: a block call is a few hundred ns of DSP plus the FFI
    // transition. This catches a regression to per-call copies or
    // allocation, not machine speed.
    expect(perCall, lessThan(20000));
  });
}
