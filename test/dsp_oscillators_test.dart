// The oscillators, noise and phase shapers of package:yse/dsp.dart (#120):
// each oscillator's period and range at a known frequency, the seeded
// generators repeat, the triggered ones fire when told, the phase shapers'
// block output matches their per-sample formula, and dispose is idempotent.
//
// The expectations do not assume a sample rate: the rate is measured from a
// phasor's slope, and frequencies are chosen to give a period of a whole
// number of samples at that rate.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:math' as math;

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

/// The period of the tests, in samples.
const _period = 100;

double _min(Iterable<double> xs) => xs.reduce(math.min);
double _max(Iterable<double> xs) => xs.reduce(math.max);

/// Whether [xs] repeats every [_period] samples from [from] on.
Matcher _periodic(int from, double tolerance) => predicate<List<double>>((xs) {
  for (var i = from; i + _period < xs.length; i++) {
    if ((xs[i] - xs[i + _period]).abs() > tolerance) return false;
  }
  return true;
}, 'repeats every $_period samples');

void main() {
  setUpAll(noticeUnpinnedEngine);

  late double rate;
  late double hz; // one cycle every [_period] samples
  setUpAll(() {
    rate = _sampleRate();
    hz = rate / _period;
  });

  test('the sample rate is a plausible one', () {
    expect(rate, inInclusiveRange(8000, 384000));
  });

  test('every generator disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      Phasor.new,
      Cycle.new,
      BlSaw.new,
      BlRect.new,
      BlTri.new,
      PinkNoise.new,
      BandLimitedRandom.new,
      Click.new,
      PulseTrain.new,
      Kink.new,
      OscillatorBank.new,
      TriangleShape.new,
      TrapezoidShape.new,
      SampleCounter.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('Phasor', () {
    test('ramps 0 .. 1 once per period', () {
      final p = Phasor();
      final out = DspBlock(4 * _period);
      expect(p.process(out, frequency: hz), 4 * _period);
      final xs = out.samples;
      expect(_min(xs), greaterThanOrEqualTo(0));
      expect(_max(xs), lessThan(1));
      expect(xs[0], 0);
      for (var i = 0; i < xs.length; i++) {
        expect(xs[i], closeTo((i % _period) / _period, 1e-4), reason: 'at $i');
      }
      p.dispose();
    });

    test('phase jumps and the per-sample frequency matches the constant', () {
      final p = Phasor()..phase = 0.25;
      expect(p.phase, closeTo(0.25, 1e-6));
      final out = DspBlock(10);
      p.process(out, frequency: hz);
      expect(out.samples[0], closeTo(0.25, 1e-6));

      final a = Phasor();
      final b = Phasor();
      final freq = DspBlock(_period)..fill(hz);
      final outA = DspBlock(_period);
      final outB = DspBlock(_period);
      a.process(outA, frequency: hz);
      b.processSignal(outB, frequency: freq);
      for (var i = 0; i < _period; i++) {
        expect(outB.samples[i], closeTo(outA.samples[i], 1e-6));
      }
      for (final x in [p, a, b]) {
        x.dispose();
      }
    });

    test('follows a beat span', () {
      final span = BeatSpan()..read(beat: 2, bpm: 120, length: 64);
      final p = Phasor();
      final out = DspBlock(128);
      // Locked to a one-beat period: the phase is the beat, wrapped.
      final n = p.processSpan(span, out, periodBeats: 1, lock: true);
      expect(n, 64);
      for (var i = 0; i < n; i++) {
        final beat = span.at(i);
        expect(out.samples[i], closeTo(beat - beat.floorToDouble(), 1e-4));
      }
      // An output with too little room writes nothing.
      expect(p.processSpan(span, DspBlock(32), periodBeats: 1), 0);
      p.dispose();
      span.dispose();
    });
  });

  group('Cycle', () {
    test('a cosine, 1 at phase 0, one cycle per period', () {
      final c = Cycle();
      expect(c.tableSize, 16384);
      final out = DspBlock(3 * _period);
      c.process(out, frequency: hz, phase: 0);
      final xs = out.samples;
      expect(xs[0], closeTo(1, 1e-4));
      expect(xs[_period ~/ 2], closeTo(-1, 1e-4));
      expect(xs[_period ~/ 4], closeTo(0, 1e-3));
      expect(_min(xs), greaterThanOrEqualTo(-1.0001));
      expect(_max(xs), lessThanOrEqualTo(1.0001));
      expect(xs, _periodic(0, 1e-3));
      c.dispose();
    });

    test('reads a table of its own, without copying it', () {
      final c = Cycle();
      final table = DspBlock.fromList([0, 1, 0, -1]);
      c.setTable(table);
      expect(c.tableSize, 4);
      expect(c.table, same(table));
      final out = DspBlock(_period);
      c.process(out, frequency: hz, phase: 0);
      expect(out.samples[0], closeTo(0, 1e-5));
      expect(out.samples[_period ~/ 4], closeTo(1, 1e-4));
      // The table is read, not copied: a change is heard.
      table.samples[1] = 0.5;
      c.reset(0);
      c.process(out, frequency: hz, phase: 0);
      expect(out.samples[_period ~/ 4], closeTo(0.5, 1e-4));
      c.cosine();
      expect(c.tableSize, 16384);
      c.dispose();
    });
  });

  group('band-limited oscillators', () {
    for (final (name, make) in <(String, DspProcessor Function())>[
      ('BlSaw', BlSaw.new),
      ('BlRect', BlRect.new),
      ('BlTri', BlTri.new),
    ]) {
      test('$name: period and range at a known frequency', () {
        final osc = make();
        final out = DspBlock(5 * _period);
        final n = switch (osc) {
          BlSaw() => osc.process(out, frequency: hz),
          BlRect() => osc.process(out, frequency: hz),
          BlTri() => osc.process(out, frequency: hz),
          _ => throw StateError('$osc'),
        };
        expect(n, 5 * _period);
        final xs = out.samples;
        expect(xs, _periodic(0, 1e-3));
        // About -1 .. 1, the band-limited edges overshooting a little.
        expect(_max(xs), inInclusiveRange(0.9, 1.2));
        expect(_min(xs), inInclusiveRange(-1.2, -0.9));
        // Symmetric shapes at the default width and duty: no DC.
        final mean =
            xs.sublist(0, 4 * _period).reduce((a, b) => a + b) / (4 * _period);
        expect(mean, closeTo(0, 0.02));
        osc.dispose();
      });
    }

    test('BlSaw rises once per cycle and hard sync resets it', () {
      final saw = BlSaw();
      final out = DspBlock(_period);
      saw.process(out, frequency: hz);
      // Rising through the middle of the cycle.
      for (var i = 10; i < _period - 10; i++) {
        expect(out.samples[i], greaterThan(out.samples[i - 1]));
      }
      expect(saw.syncThreshold, closeTo(0.5, 1e-6));
      saw.phase = 0;
      final freq = DspBlock(_period)..fill(hz);
      final sync = DspBlock(_period)..samples[50] = 1;
      final synced = DspBlock(_period);
      saw.processSync(synced, frequency: freq, sync: sync);
      // The phase restarts at the sync edge: the output drops.
      expect(synced.samples[51], lessThan(synced.samples[49]));
      saw.dispose();
    });

    test('BlRect width and BlTri duty round-trip', () {
      final rect = BlRect()..width = 0.25;
      expect(rect.width, closeTo(0.25, 1e-6));
      final out = DspBlock(4 * _period);
      rect.process(out, frequency: hz);
      // A quarter-width pulse spends about a quarter of the cycle high.
      final high = out.samples.sublist(_period).where((x) => x > 0).length;
      expect(high / (3 * _period), closeTo(0.25, 0.03));
      final tri = BlTri()..duty = 0.3;
      expect(tri.duty, closeTo(0.3, 1e-6));
      rect.dispose();
      tri.dispose();
    });
  });

  group('noise', () {
    test('PinkNoise is bounded and repeats from a seed', () {
      final a = PinkNoise();
      final b = PinkNoise();
      final outA = DspBlock(4096);
      final outB = DspBlock(4096);
      a.process(outA);
      b.process(outB);
      expect(outA.samples, outB.samples, reason: 'same default seed');
      expect(_max(outA.samples.map((x) => x.abs())), inInclusiveRange(0.01, 2));
      a.seed(7);
      b.seed(7);
      a.process(outA);
      b.process(outB);
      expect(outA.samples, outB.samples);
      a.dispose();
      b.dispose();
    });

    test('BandLimitedRandom: -1 .. 1, straight between new values', () {
      final r = BandLimitedRandom();
      final out = DspBlock(10 * _period);
      r.process(out, frequency: hz);
      final xs = out.samples;
      expect(_min(xs), greaterThanOrEqualTo(-1));
      expect(_max(xs), lessThanOrEqualTo(1));
      expect(_max(xs.map((x) => x.abs())), greaterThan(0));
      // Within one period the second difference is about 0 (a line), apart
      // from the corner where a new value starts.
      var corners = 0;
      for (var i = 2; i < xs.length; i++) {
        if ((xs[i] - 2 * xs[i - 1] + xs[i - 2]).abs() > 1e-4) corners++;
      }
      expect(corners, lessThanOrEqualTo(10 + 1));
      r.seed(3);
      final again = BandLimitedRandom()..seed(3);
      final o1 = DspBlock(500);
      final o2 = DspBlock(500);
      r.process(o1, frequency: hz);
      again.process(o2, frequency: hz);
      expect(o1.samples, o2.samples);
      r.dispose();
      again.dispose();
    });
  });

  group('Click', () {
    test('an impulse on a trigger, scaled', () {
      final c = Click();
      expect(c.length, 1);
      final out = DspBlock(64);
      c.process(out);
      expect(out.samples.every((x) => x == 0), isTrue);
      c.trigger(0.5);
      c.process(out);
      expect(out.samples[0], 0.5);
      expect(out.samples.skip(1).every((x) => x == 0), isTrue);
      c.dispose();
    });

    test('a stored waveform, and triggers from a signal', () {
      final c = Click()..setWaveform([1, 2, 3]);
      expect(c.length, 3);
      expect(c.value(1), 2);
      expect(c.value(10), 0);
      final triggers = DspBlock(16)..samples[5] = 1;
      final out = DspBlock(16);
      c.processSignal(out, triggers: triggers);
      expect(out.samples.sublist(4, 9), [0, 1, 2, 3, 0]);
      c.setWaveform([]);
      expect(c.length, 1);
      c.dispose();
    });
  });

  group('PulseTrain', () {
    test('a period in ms, half on, onsets at each rise', () {
      final p = PulseTrain()..interval = _period / rate * 1000;
      expect(p.width, closeTo(0.5, 1e-6));
      final out = DspBlock(4 * _period);
      final onsets = DspBlock(4 * _period);
      p.process(out, onsets: onsets);
      final xs = out.samples;
      expect(xs.every((x) => x == 0 || x == 1), isTrue);
      expect(xs, _periodic(0, 0));
      expect(xs.where((x) => x == 1).length, 2 * _period);
      final at = [
        for (var i = 0; i < onsets.length; i++)
          if (onsets.samples[i] == 1) i,
      ];
      expect(at, [0, _period, 2 * _period, 3 * _period]);
      // The onsets are optional.
      expect(p.process(out), 4 * _period);
      p.dispose();
    });
  });

  group('phase shapers', () {
    late DspBlock ramp;
    setUp(() {
      ramp = DspBlock(_period);
      for (var i = 0; i < _period; i++) {
        ramp.samples[i] = i / _period;
      }
    });

    test('Kink: slope 1 passes the ramp, and the block matches value()', () {
      expect(Kink.value(0.3, 1), closeTo(0.3, 1e-6));
      expect(Kink.value(0.1, 2), closeTo(0.2, 1e-6));
      final k = Kink();
      final out = DspBlock(_period);
      k.process(out, phase: ramp, slope: 2);
      for (var i = 0; i < _period; i++) {
        expect(out.samples[i], closeTo(Kink.value(ramp.samples[i], 2), 1e-6));
      }
      expect(_min(out.samples), greaterThanOrEqualTo(0));
      expect(_max(out.samples), lessThanOrEqualTo(1));
      k.dispose();
    });

    test('TriangleShape: -1 .. 1 with the peak where asked', () {
      expect(TriangleShape.value(0, 0.5), closeTo(-1, 1e-6));
      expect(TriangleShape.value(0.5, 0.5), closeTo(1, 1e-6));
      expect(TriangleShape.value(0.25, 0.5, lo: 0, hi: 1), closeTo(0.5, 1e-6));
      final t = TriangleShape();
      expect((t.lo, t.hi), (-1, 1));
      t.setRange(0, 2);
      expect((t.lo, t.hi), (0, 2));
      final out = DspBlock(_period);
      t.process(out, phase: ramp, peak: 0.25);
      for (var i = 0; i < _period; i++) {
        expect(
          out.samples[i],
          closeTo(
            TriangleShape.value(ramp.samples[i], 0.25, lo: 0, hi: 2),
            1e-5,
          ),
        );
      }
      expect(_max(out.samples), closeTo(2, 1e-5));
      t.dispose();
    });

    test('TrapezoidShape: 0 .. 1, flat between the points', () {
      expect(TrapezoidShape.value(0.5), closeTo(1, 1e-6));
      expect(TrapezoidShape.value(0.05), closeTo(0.5, 1e-6));
      expect(TrapezoidShape.value(1.5), closeTo(1, 1e-6));
      expect(TrapezoidShape.value(1.5, wrap: false), closeTo(0, 1e-6));
      final t = TrapezoidShape();
      expect(t.wrap, isTrue);
      final out = DspBlock(_period);
      t.process(out, phase: ramp, up: 0.1, down: 0.9);
      for (var i = 0; i < _period; i++) {
        expect(
          out.samples[i],
          closeTo(TrapezoidShape.value(ramp.samples[i]), 1e-5),
        );
      }
      t.dispose();
    });
  });

  group('OscillatorBank', () {
    test('one oscillator is a sine of its frequency and magnitude', () {
      final bank = OscillatorBank(capacity: 4, interpolating: true);
      expect(bank.capacity, 4);
      expect(bank.interpolating, isTrue);
      expect(bank.tableSize, 4096);
      bank
        ..frequencySmoothing = 0
        ..magnitudeSmoothing = 0
        ..setOscillator(0, hz, 0.5);
      expect(bank.frequency(0), closeTo(hz, 1e-3));
      expect(bank.magnitude(0), closeTo(0.5, 1e-6));
      final out = DspBlock(4 * _period);
      bank.process(out);
      final xs = out.samples;
      expect(xs, _periodic(0, 1e-3));
      expect(_max(xs), closeTo(0.5, 1e-3));
      expect(_min(xs), closeTo(-0.5, 1e-3));
      bank.dispose();
    });

    test('pairs set several oscillators; silence and reset clear them', () {
      final bank = OscillatorBank(capacity: 4)
        ..frequencySmoothing = 0
        ..magnitudeSmoothing = 0
        ..setPairs([hz, 0.25, 2 * hz, 0.25]);
      expect(bank.frequency(1), closeTo(2 * hz, 1e-3));
      expect(bank.magnitude(1), closeTo(0.25, 1e-6));
      expect(bank.magnitude(2), 0);
      final out = DspBlock(2 * _period);
      bank.process(out);
      expect(_max(out.samples), lessThanOrEqualTo(0.5 + 1e-3));
      expect(_max(out.samples), greaterThan(0.1));
      bank.silence();
      expect(bank.magnitude(0), 0);
      bank.process(out);
      expect(out.samples.every((x) => x == 0), isTrue);
      bank.setTable([0, 1, 0, -1]);
      expect(bank.customTable, isTrue);
      bank.setTable([]);
      expect(bank.customTable, isFalse);
      bank.dispose();
    });
  });

  group('SampleCounter', () {
    test('counts samples from the minimum and wraps at the limit', () {
      final c = SampleCounter();
      expect(c.isCounting, isFalse);
      c.start();
      expect(c.isCounting, isTrue);
      final out = DspBlock(10);
      c.process(out);
      expect(out.samples, [for (var i = 0; i < 10; i++) i.toDouble()]);
      expect(c.count, 10);

      c
        ..minimum = 2
        ..limit = 5
        ..start();
      final carry = DspBlock(9);
      final wrapped = DspBlock(9);
      c.process(wrapped, carry: carry);
      expect(wrapped.samples, [2, 3, 4, 2, 3, 4, 2, 3, 4]);
      expect(carry.samples, [0, 0, 0, 1, 1, 1, 2, 2, 2]);
      expect(c.carries, 2);
      c.stop();
      expect(c.isCounting, isFalse);
      c.dispose();
    });
  });
}
