// The phasor toolkit and clock followers of package:yse/dsp.dart (#120):
// their outputs on a known ramp (a 0 .. 1 sawtooth of 100 samples per
// cycle), the memories and the particle, the beat span and the clock
// follower, and dispose is idempotent.
//
// Times in milliseconds are compared at the live sample rate, measured from
// a phasor's slope rather than assumed.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// The live sample rate, read from a phasor's step per sample.
double _sampleRate() {
  final p = Phasor();
  final out = DspBlock(2);
  p.process(out, frequency: 480);
  p.dispose();
  return (480 / (out.samples[1] - out.samples[0])).roundToDouble();
}

/// The period of the test ramp, in samples.
const _period = 100;

/// [cycles] cycles of a 0 .. 1 ramp of [period] samples each.
DspBlock _ramp(int cycles, {int period = _period}) {
  final b = DspBlock(cycles * period);
  for (var i = 0; i < b.length; i++) {
    b.samples[i] = (i % period) / period;
  }
  return b;
}

/// `x - floor(x)`.
double _frac(double x) => x - x.floorToDouble();

/// The indices of [b]'s non-zero samples.
List<int> _hits(DspBlock b) => [
  for (var i = 0; i < b.length; i++)
    if (b.samples[i] != 0) i,
];

void main() {
  setUpAll(noticeUnpinnedEngine);

  late double rate;
  double ms(int samples) => samples / rate * 1000;
  setUpAll(() => rate = _sampleRate());

  test('every toolkit class disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      PhasorRate.new,
      PhasorSubdiv.new,
      PhasorStepDiv.new,
      PhasorSwing.new,
      PhasorTwist.new,
      PhasorWhere.new,
      PhasorWhat.new,
      StepCounter.new,
      StepFunction.new,
      SampleHoldMemory.new,
      SignalStash.new,
      Snowfall.new,
      BeatSpan.new,
      ClockFollower.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('on a known ramp', () {
    late DspBlock ramp;
    late DspBlock out;
    setUp(() {
      ramp = _ramp(3);
      out = DspBlock(ramp.length);
    });

    test('PhasorRate: multiplier 0.5 runs twice as fast, in phase', () {
      final r = PhasorRate()..multiplier = 0.5;
      expect(r.multiplier, 0.5);
      expect(r.sync, RateSync.off);
      r.process(out, phase: ramp);
      for (var i = 0; i < out.length; i++) {
        expect(
          out.samples[i],
          closeTo(_frac(2 * ramp.samples[i]), 1e-4),
          reason: 'at $i',
        );
      }
      // The per-sample multiplier matches the constant one.
      final mult = DspBlock(ramp.length)..fill(0.5);
      final signal = DspBlock(ramp.length);
      PhasorRate()
        ..processSignal(signal, phase: ramp, multiplier: mult)
        ..dispose();
      expect(signal.samples, out.samples);
      r
        ..oneshot = true
        ..sync = RateSync.cycle;
      expect(r.oneshot, isTrue);
      expect(r.sync, RateSync.cycle);
      r.dispose();
    });

    test('PhasorSubdiv: div 4 cuts each cycle into four ramps', () {
      final s = PhasorSubdiv()..div = 4;
      expect(s.div, 4);
      final index = DspBlock(ramp.length);
      s.process(out, phase: ramp, indexOut: index);
      for (var i = 0; i < out.length; i++) {
        expect(out.samples[i], closeTo(_frac(4 * ramp.samples[i]), 1e-4));
        expect(index.samples[i], (i % _period) ~/ 25, reason: 'at $i');
      }
      final one = PhasorSubdiv()..div = 2;
      final first = one.processSample(0.3);
      expect(first.output, closeTo(0.6, 1e-6));
      expect(first.index, 0);
      expect(one.processSample(0.6).index, 1);
      s.setPattern([1, 3]);
      expect(s.patternLength, 2);
      s.setProb([1, 0.5]);
      expect(s.probLength, 2);
      s
        ..silentMode = SubdivSilent.minusOne
        ..syncUpdate = SubdivUpdate.input;
      expect(s.silentMode, SubdivSilent.minusOne);
      expect(s.syncUpdate, SubdivUpdate.input);
      s.dispose();
      one.dispose();
    });

    test('PhasorSwing: two ramps of 0.6 and 0.4 of the cycle', () {
      final s = PhasorSwing()..swing = 0.6;
      s.process(out, phase: ramp);
      for (var i = 0; i < out.length; i++) {
        final x = ramp.samples[i];
        final expected = x < 0.6 ? x / 0.6 : (x - 0.6) / 0.4;
        expect(out.samples[i], closeTo(expected, 1e-4), reason: 'at $i');
      }
      expect(s.processSample(0.3), closeTo(0.5, 1e-4));
      s.dispose();
    });

    test('PhasorTwist: curve 0 passes the ramp, a curve bends it', () {
      final t = PhasorTwist();
      expect(t.curve, 0);
      expect(t.shapeMode, isTrue);
      t.process(out, phase: ramp);
      for (var i = 0; i < out.length; i++) {
        expect(out.samples[i], closeTo(ramp.samples[i], 1e-5));
      }
      t.curve = 0.5;
      t.process(out, phase: ramp);
      // Bent below the line, still from 0 towards 1.
      expect(out.samples[_period + 50], lessThan(0.4));
      expect(out.samples[_period], closeTo(0, 1e-5));
      expect(out.samples[2 * _period - 1], greaterThan(0.95));
      t.dispose();
    });

    test('PhasorWhere: elapsed and remaining time in ms', () {
      final w = PhasorWhere();
      final remaining = DspBlock(ramp.length);
      w.process(out, phase: ramp, remainingOut: remaining);
      for (final i in [1, 50, 99, 150, 250]) {
        expect(out.samples[i], closeTo(ms(i % _period), 1e-3), reason: '$i');
      }
      // The remaining time is known once a cycle has been timed.
      for (final i in [150, 250]) {
        expect(
          remaining.samples[i],
          closeTo(ms(_period - i % _period), 1e-3),
          reason: '$i',
        );
      }
      final one = PhasorWhere();
      one.processSample(0);
      expect(one.processSample(0.01).elapsed, closeTo(ms(1), 1e-4));
      w.dispose();
      one.dispose();
    });

    test('PhasorWhat: an impulse where the ramp passes each value', () {
      final w = PhasorWhat()..setMatches([0.255, 0.5, 0.755]);
      expect(w.count, 3);
      w.process(out, phase: ramp);
      expect(_hits(out), [26, 51, 76, 126, 151, 176, 226, 251, 276]);
      w.clear();
      expect(w.count, 0);
      w.process(out, phase: ramp);
      expect(_hits(out), isEmpty);
      w.dispose();
    });

    test('StepCounter: impulses after 2, then 1 jumps, repeating', () {
      final c = StepCounter()..setSequence([2, 1]);
      expect(c.length, 2);
      final fast = _ramp(30, period: 10);
      final counts = DspBlock(fast.length);
      final steps = DspBlock(fast.length);
      final pulses = DspBlock(fast.length);
      c.process(fast, pulses, countsOut: counts, stepsOut: steps);
      // The ramp jumps every 10 samples; the first jump gives an impulse.
      expect(_hits(pulses).take(7), [10, 30, 40, 60, 70, 90, 100]);
      expect(steps.samples[30], 1);
      final single = StepCounter()..setSequence([1]);
      expect(single.processSample(0).output, 0);
      expect(single.processSample(1).output, 1);
      c.dispose();
      single.dispose();
    });

    test('StepFunction: one segment per cycle, value to value', () {
      final f = StepFunction()..setPattern([0, 1, 0.5]);
      expect(f.length, 3);
      f.process(out, phase: ramp);
      // Step k runs from value k - 1 to value k over one cycle.
      expect(out.samples[99], closeTo(0, 0.01));
      expect(out.samples[150], closeTo(0.5, 0.01));
      expect(out.samples[199], closeTo(1, 0.01));
      expect(out.samples[299], closeTo(0.5, 0.01));
      expect(f.lastStep, 2);
      f.setBreakpoints([0, 10, 1, 10], initial: 0.25);
      f.setCurvePattern([0.5]);
      f.dispose();
    });

    test('PhasorStepDiv: a ramp per step, the steps in proportion', () {
      final d = PhasorStepDiv()..setPattern([10, 20]);
      expect(d.patternLength, 2);
      expect(d.time(1), 20);
      final index = DspBlock(ramp.length);
      d.process(out, phase: ramp, indexOut: index);
      // Step 0 takes a third of the cycle, step 1 two thirds.
      expect(index.samples[20], 0);
      expect(index.samples[40], 1);
      expect(out.samples[0], closeTo(0, 1e-4));
      expect(out.samples[99], greaterThan(0.95));
      d.start();
      expect(d.isRunning, isTrue);
      expect(d.processFreeSample().index, 0);
      d.dispose();
    });
  });

  group('memories', () {
    test('SampleHoldMemory loads values and plays them on advance', () {
      final m = SampleHoldMemory()..load([1, 2, 3]);
      expect(m.size, 3);
      expect(m.maxSize, 1000);
      expect(m.value(1), 2);
      final input = DspBlock(10);
      final sample = DspBlock(10);
      final advance = DspBlock(10);
      for (final i in [2, 5, 8]) {
        advance.samples[i] = 1;
      }
      final out = DspBlock(10);
      m.process(input, out, sampleTrigger: sample, advanceTrigger: advance);
      expect(out.samples, [1, 1, 2, 2, 2, 3, 3, 3, 1, 1]);
      m.dispose();
    });

    test('SignalStash plays its memory the same way', () {
      final s = SignalStash()..load([1, 2, 3]);
      expect(s.size, 3);
      expect(s.value(2), 3);
      final none = DspBlock(10);
      final advance = DspBlock(10);
      for (final i in [2, 5, 8]) {
        advance.samples[i] = 1;
      }
      final out = DspBlock(10);
      s.process(
        none,
        out,
        sampleTrigger: none,
        advanceTrigger: advance,
        writeIndex: none,
      );
      expect(out.samples, [1, 1, 2, 2, 2, 3, 3, 3, 1, 1]);
      s
        ..write(9)
        ..setInterpolation(StashInterpolation.linear)
        ..setRange(StashRange.zero);
      expect(s.value(s.writePosition), 9);
      s.dispose();
    });
  });

  test('Snowfall moves each dimension at its own velocity', () {
    final s = Snowfall(dimensions: 2)
      ..setDirection(0, 10)
      ..setDirection(1, -10)
      ..setInitial(0, 0.5)
      ..setInitial(1, 0.5);
    expect(s.dimensions, 2);
    final ramp = _ramp(1);
    final a = DspBlock(_period);
    final b = DspBlock(_period);
    expect(s.process(ramp, [a, b]), _period);
    // 10 units per second, from 0.5.
    expect(a.samples[50], closeTo(0.5 + 10 * 50 / rate, 1e-4));
    expect(b.samples[50], closeTo(0.5 - 10 * 50 / rate, 1e-4));
    expect(s.isAlive, isTrue);
    expect(s.velocity(0), 10);
    expect(s.processSample(0.5), hasLength(2));
    // A skipped output is fine.
    expect(s.process(ramp, [null, b]), _period);
    s.dispose();
  });

  group('following a clock', () {
    test('BeatSpan spreads one reading over the block', () {
      final span = BeatSpan();
      expect(span.isValid, isFalse);
      span.read(beat: 4, bpm: 120, length: 128);
      expect(span.isValid, isTrue);
      expect(span.isMoving, isTrue);
      expect(span.length, 128);
      expect(span.tempo, 120);
      expect(span.end, 4);
      expect(span.step, closeTo(2 / rate, 1e-12));
      expect(span.start, closeTo(4 - 128 * 2 / rate, 1e-9));
      expect(span.at(0), closeTo(span.start, 1e-12));
      span.lose();
      expect(span.isValid, isFalse);
      span.dispose();
    });

    test('ClockFollower: one ramp per beat and 24 ticks a beat out', () {
      final c = ClockFollower();
      expect(c.tempo, 120);
      expect(c.ppq, 24);
      expect(c.isRunning, isTrue);
      final beat = (rate / 2).round(); // samples per beat at 120 BPM
      final out = DspBlock(beat);
      c.process(out);
      expect(out.samples[0], closeTo(0, 1e-4));
      expect(out.samples[beat ~/ 2], closeTo(0.5, 1e-3));
      expect(out.samples[beat - 1], closeTo(1, 1e-3));
      expect(c.clockBytes, hasLength(24));
      expect(c.clockBytes.every((b) => b.status == 248), isTrue);
      expect(c.clockBytes.first.offset, 0);
      // Offsets are the first sample of the 128-sample block that sent it.
      expect(c.clockBytes.every((b) => b.offset % 128 == 0), isTrue);
      c.stop();
      expect(c.isRunning, isFalse);
      c.process(out);
      expect(c.clockBytes.map((b) => b.status), [252]);
      c.dispose();
    });

    test('ClockFollower follows a beat span, and reads a click track', () {
      final span = BeatSpan()..read(beat: 4, bpm: 120, length: 128);
      final c = ClockFollower();
      final out = DspBlock(128);
      expect(c.processSpan(span, out), 128);
      expect(c.isFollowing, isTrue);
      expect(out.samples[127], closeTo(1, 1e-3));
      expect(c.processSpan(span, DspBlock(64)), 0);
      c.reset(double.nan);
      expect(c.isFollowing, isFalse);

      final click = DspBlock(128)..samples[10] = 1;
      expect(c.processClick(out, click: click), 128);
      expect(c.clicks, 1);
      span.dispose();
      c.dispose();
    });
  });
}
