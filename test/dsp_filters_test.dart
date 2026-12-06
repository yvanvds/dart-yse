// The filter and smoothing processors of package:yse/dsp.dart (#113):
// construct, every setting round-trips, a known signal comes out right
// (impulse responses against a reference biquad, DC through a lowpass,
// allpass energy), the signal-rate calls match the block calls, and dispose
// is idempotent.
//
// The expectations do not assume a sample rate: a suite that ran before
// this one may have left the engine at another rate. Where a test needs the
// coefficients the engine uses, it reads them from the processor.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// The impulse response of one biquad section (a0 a1 a2 b1 b2, feedback
/// subtracted), in double precision.
List<double> _biquadImpulse(List<double> c, int length) {
  final out = <double>[];
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0;
  for (var n = 0; n < length; n++) {
    final x = n == 0 ? 1.0 : 0.0;
    final y = c[0] * x + c[1] * x1 + c[2] * x2 - c[3] * y1 - c[4] * y2;
    out.add(y);
    x2 = x1;
    x1 = x;
    y2 = y1;
    y1 = y;
  }
  return out;
}

DspBlock _impulse(int length) => DspBlock(length)..samples[0] = 1;

double _energy(List<double> xs) => xs.fold(0.0, (s, x) => s + x * x);

Matcher _closeList(List<double> expected, double tolerance) => pairwiseCompare(
  expected,
  (double e, double a) => (e - a).abs() <= tolerance,
  'within $tolerance of',
);

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every filter disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      OnePole.new,
      Lores.new,
      Reson.new,
      StateVariableFilter.new,
      Allpass.new,
      PhaseShift.new,
      BiquadCascade.new,
      Crossover.new,
      FilterBank.new,
      FilterCoefficients.new,
      Slide.new,
      RampSmooth.new,
      SlewLimiter.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('OnePole', () {
    test('settings round-trip', () {
      final f = OnePole()
        ..frequency = 0.25
        ..mode = FrequencyMode.linear;
      expect(f.frequency, 0.25);
      expect(f.mode, FrequencyMode.linear);
      f.mode = FrequencyMode.radians;
      expect(f.mode, FrequencyMode.radians);
      f.dispose();
    });

    test('its impulse response is geometric and DC passes', () {
      final f = OnePole()..frequency = 1000;
      final block = _impulse(64);
      f.process(block, block);
      final h = block.samples;
      final a = h[0];
      expect(a, inInclusiveRange(0.01, 1));
      for (var n = 1; n < 32; n++) {
        expect(h[n], closeTo(h[n - 1] * (1 - a), 1e-6));
      }
      f.clear();
      final step = DspBlock(4096)..fill(1);
      f.process(step, step);
      expect(step.samples.last, closeTo(1, 1e-4));
      f.dispose();
    });

    test('processSample matches process', () {
      final a = OnePole()..frequency = 500;
      final b = OnePole()..frequency = 500;
      final block = _impulse(16);
      a.process(block, block);
      for (var n = 0; n < 16; n++) {
        expect(b.processSample(n == 0 ? 1 : 0), block.samples[n]);
      }
      a.dispose();
      b.dispose();
    });

    test('processSignal reads and reports the frequency', () {
      final a = OnePole()..frequency = 700;
      final b = OnePole();
      final x = _impulse(256);
      final ya = DspBlock(256);
      final yb = DspBlock(256);
      a.process(x, ya);
      b.processSignal(x, yb, frequency: DspBlock(256)..fill(700));
      expect(yb.samples, ya.samples);
      expect(b.frequency, 700);
      a.dispose();
      b.dispose();
    });
  });

  group('Lores', () {
    test('settings round-trip as given', () {
      final f = Lores()
        ..cutoff = 1200
        ..resonance = 0.4;
      expect(f.cutoff, 1200);
      expect(f.resonance, closeTo(0.4, 1e-7));
      // Held as given; the filter reads it clamped to 0.999.
      f.resonance = 5;
      expect(f.resonance, 5);
      f.dispose();
    });

    test('DC passes at gain 1', () {
      final f = Lores()
        ..cutoff = 1000
        ..resonance = 0.5;
      final step = DspBlock(48000)..fill(1);
      f.process(step, step);
      expect(step.samples.last, closeTo(1, 1e-4));
      f.dispose();
    });

    test('processSignal with constant settings matches process', () {
      final a = Lores()
        ..cutoff = 900
        ..resonance = 0.3;
      final b = Lores();
      final x = _impulse(300);
      final ya = DspBlock(300), yb = DspBlock(300);
      a.process(x, ya);
      b.processSignal(
        x,
        yb,
        cutoff: DspBlock(300)..fill(900),
        resonance: DspBlock(300)..fill(0.3),
      );
      expect(yb.samples, _closeList(ya.samples, 1e-7));
      expect(b.cutoff, 900);
      a.dispose();
      b.dispose();
    });
  });

  group('Reson', () {
    test('settings round-trip as given', () {
      final f = Reson()
        ..gain = 2
        ..frequency = 440
        ..q = 12;
      expect(f.gain, 2);
      expect(f.frequency, 440);
      f.q = 12;
      expect(f.q, 12);
      f.dispose();
    });

    test('rings at its center and blocks DC', () {
      final f = Reson()
        ..gain = 1
        ..frequency = 1000
        ..q = 20;
      final block = _impulse(2048);
      f.process(block, block);
      expect(block.samples[0], greaterThan(0));
      expect(_energy(block.samples.sublist(1000)), greaterThan(0));
      f.clear();
      final step = DspBlock(48000)..fill(1);
      f.process(step, step);
      expect(step.samples.last.abs(), lessThan(0.01));
      f.dispose();
    });

    test('processSignal with constant settings matches process', () {
      final a = Reson()
        ..gain = 1.5
        ..frequency = 800
        ..q = 4;
      final b = Reson();
      final x = _impulse(200);
      final ya = DspBlock(200), yb = DspBlock(200);
      a.process(x, ya);
      b.processSignal(
        x,
        yb,
        gain: DspBlock(200)..fill(1.5),
        frequency: DspBlock(200)..fill(800),
        q: DspBlock(200)..fill(4),
      );
      expect(yb.samples, _closeList(ya.samples, 1e-7));
      expect([b.gain, b.frequency, b.q], [1.5, 800, 4]);
      a.dispose();
      b.dispose();
    });
  });

  group('StateVariableFilter', () {
    test('settings round-trip', () {
      final f = StateVariableFilter()
        ..frequency = 0.3
        ..resonance = 0.6
        ..mode = FrequencyMode.radians;
      expect(f.frequency, closeTo(0.3, 1e-7));
      expect(f.resonance, closeTo(0.6, 1e-7));
      expect(f.mode, FrequencyMode.radians);
      f.dispose();
    });

    test('the notch is lowpass plus highpass; DC goes to the lowpass', () {
      final f = StateVariableFilter()..frequency = 1000;
      final x = _impulse(256);
      final lp = DspBlock(256), hp = DspBlock(256);
      final bp = DspBlock(256), notch = DspBlock(256);
      expect(
        f.process(x, lowpass: lp, highpass: hp, bandpass: bp, notch: notch),
        256,
      );
      for (var n = 0; n < 256; n++) {
        expect(notch.samples[n], closeTo(lp.samples[n] + hp.samples[n], 1e-6));
      }
      f.clear();
      final step = DspBlock(48000)..fill(1);
      final low = DspBlock(48000), high = DspBlock(48000);
      f.process(step, lowpass: low, highpass: high);
      expect(low.samples.last, closeTo(1, 1e-4));
      expect(high.samples.last, closeTo(0, 1e-4));
      // Every output is optional.
      expect(f.process(step), 48000);
      f.dispose();
    });

    test('processSample returns the four outputs of process', () {
      final a = StateVariableFilter()..frequency = 2000;
      final b = StateVariableFilter()..frequency = 2000;
      final x = _impulse(8);
      final lp = DspBlock(8), hp = DspBlock(8);
      final bp = DspBlock(8), notch = DspBlock(8);
      a.process(x, lowpass: lp, highpass: hp, bandpass: bp, notch: notch);
      for (var n = 0; n < 8; n++) {
        final s = b.processSample(n == 0 ? 1 : 0);
        expect(s.lowpass, lp.samples[n]);
        expect(s.highpass, hp.samples[n]);
        expect(s.bandpass, bp.samples[n]);
        expect(s.notch, notch.samples[n]);
      }
      a.dispose();
      b.dispose();
    });

    test('processSignal with constant settings matches process', () {
      final a = StateVariableFilter()
        ..frequency = 1500
        ..resonance = 0.5;
      final b = StateVariableFilter();
      final x = _impulse(200);
      final ya = DspBlock(200), yb = DspBlock(200);
      a.process(x, bandpass: ya);
      b.processSignal(
        x,
        frequency: DspBlock(200)..fill(1500),
        resonance: DspBlock(200)..fill(0.5),
        bandpass: yb,
      );
      expect(yb.samples, _closeList(ya.samples, 1e-6));
      a.dispose();
      b.dispose();
    });
  });

  group('Allpass', () {
    test('settings round-trip; the gain clamps', () {
      final f = Allpass(maximumDelay: 20, highestSampleRate: 96000)
        ..delay = 5
        ..gain = 3;
      expect(f.delay, 5);
      expect(f.gain, 1);
      expect(f.maximumDelay, 20);
      expect(f.capacity, greaterThan(0));
      expect(f.delaySamples, greaterThan(0));
      f.dispose();
    });

    test('gain 0 is a plain delay; any gain keeps the energy', () {
      final f = Allpass(maximumDelay: 20)
        ..delay = 2
        ..gain = 0;
      final block = _impulse(512);
      f.process(block, block);
      final d = f.delaySamples;
      // Linear interpolation spreads the impulse over floor(d) and
      // floor(d) + 1, weights summing to 1.
      expect(block.samples.fold(0.0, (s, x) => s + x), closeTo(1, 1e-6));
      expect(block.samples.indexWhere((x) => x != 0), d.floor());

      final g = Allpass(maximumDelay: 20)
        ..delay = 1
        ..gain = 0.7;
      final h = _impulse(48000);
      g.process(h, h);
      expect(_energy(h.samples), closeTo(1, 1e-3));
      f.dispose();
      g.dispose();
    });

    test('processSignal with constant settings matches process', () {
      final a = Allpass()
        ..delay = 3
        ..gain = 0.5;
      final b = Allpass();
      final x = _impulse(600);
      final ya = DspBlock(600), yb = DspBlock(600);
      a.process(x, ya);
      b.processSignal(
        x,
        yb,
        delay: DspBlock(600)..fill(3),
        gain: DspBlock(600)..fill(0.5),
      );
      expect(yb.samples, _closeList(ya.samples, 1e-6));
      a.dispose();
      b.dispose();
    });
  });

  group('PhaseShift', () {
    test('defaults and settings round-trip', () {
      final f = PhaseShift();
      expect(f.frequency, 1000);
      expect(f.q, 1);
      f
        ..frequency = 300
        ..q = 4;
      expect(f.frequency, 300);
      expect(f.q, 4);
      f.dispose();
    });

    test('an allpass: the impulse response keeps its energy', () {
      final f = PhaseShift()..frequency = 2000;
      final h = _impulse(8192);
      f.process(h, h);
      expect(_energy(h.samples), closeTo(1, 1e-4));
      f.dispose();
    });

    test('processSignal and processSample match process', () {
      final a = PhaseShift()
        ..frequency = 500
        ..q = 2;
      final b = PhaseShift();
      final c = PhaseShift()
        ..frequency = 500
        ..q = 2;
      final x = _impulse(64);
      final ya = DspBlock(64), yb = DspBlock(64);
      a.process(x, ya);
      b.processSignal(
        x,
        yb,
        frequency: DspBlock(64)..fill(500),
        q: DspBlock(64)..fill(2),
      );
      expect(yb.samples, _closeList(ya.samples, 1e-7));
      for (var n = 0; n < 64; n++) {
        expect(c.processSample(x.samples[n]), ya.samples[n]);
      }
      a.dispose();
      b.dispose();
      c.dispose();
    });
  });

  group('BiquadCascade', () {
    test('capacity, sections and flags round-trip', () {
      final c = BiquadCascade();
      expect(c.capacity, 16);
      expect(c.sections, 0);
      c.setCoefficients([0.5, 0.2, 0.1, -0.3, 0.05, 1, 0, 0, 0, 0]);
      expect(c.sections, 2);
      expect(c.coefficients(0), _closeList([0.5, 0.2, 0.1, -0.3, 0.05], 1e-7));
      expect(c.coefficients(5), everyElement(0));
      c
        ..smooth = false
        ..bypass = true
        ..zero = true;
      expect([c.smooth, c.bypass, c.zero], [false, true, true]);
      c.dispose();
      final big = BiquadCascade(capacity: 1000);
      expect(big.capacity, 64);
      big.dispose();
    });

    test('a new cascade passes its input', () {
      final c = BiquadCascade();
      final x = DspBlock.fromList([1, -2, 3, 0.5]);
      final y = DspBlock(4);
      c.process(x, y);
      expect(y.samples, x.samples);
      c.dispose();
    });

    test('the impulse response is the reference biquad', () {
      final coefficients = FilterCoefficients.compute(
        FilterType.lowpass,
        frequency: 1000,
        q: 0.7071,
        sampleRate: 48000,
      );
      final c = BiquadCascade()..smooth = false;
      c.setCoefficients(coefficients);
      final h = _impulse(512);
      c.process(h, h);
      expect(h.samples, _closeList(_biquadImpulse(coefficients, 512), 1e-5));

      c.bypass = true;
      final x = _impulse(16);
      c.process(x, x);
      expect(x.samples[0], 1);
      c
        ..bypass = false
        ..zero = true;
      final z = _impulse(16);
      c.process(z, z);
      expect(z.samples, everyElement(0));
      c.dispose();
    });

    test('processSample matches process', () {
      final coefficients = [0.3, 0.2, 0.1, -0.2, 0.1];
      final a = BiquadCascade()..smooth = false;
      final b = BiquadCascade()..smooth = false;
      a.setCoefficients(coefficients);
      b.setCoefficients(coefficients);
      final h = _impulse(32);
      a.process(h, h);
      for (var n = 0; n < 32; n++) {
        expect(b.processSample(n == 0 ? 1 : 0), closeTo(h.samples[n], 1e-7));
      }
      a.dispose();
      b.dispose();
    });
  });

  group('Crossover', () {
    test('settings round-trip', () {
      final c = Crossover()..cutoff = 2500;
      expect(c.cutoff, 2500);
      c.dispose();
    });

    test('the bands sum to an allpass; DC goes low', () {
      final c = Crossover()..cutoff = 1000;
      final x = _impulse(8192);
      final low = DspBlock(8192), high = DspBlock(8192);
      c.process(x, lowpass: low, highpass: high);
      final sum = [
        for (var n = 0; n < 8192; n++) low.samples[n] + high.samples[n],
      ];
      expect(_energy(sum), closeTo(1, 1e-3));
      c.clear();
      final step = DspBlock(48000)..fill(1);
      final lo = DspBlock(48000), hi = DspBlock(48000);
      c.process(step, lowpass: lo, highpass: hi);
      expect(lo.samples.last, closeTo(1, 1e-4));
      expect(hi.samples.last, closeTo(0, 1e-4));
      c.dispose();
    });

    test('processSample and processSignal match process', () {
      final a = Crossover()..cutoff = 600;
      final b = Crossover()..cutoff = 600;
      final s = Crossover();
      final x = _impulse(32);
      final lo = DspBlock(32), hi = DspBlock(32);
      final slo = DspBlock(32);
      a.process(x, lowpass: lo, highpass: hi);
      s.processSignal(x, cutoff: DspBlock(32)..fill(600), lowpass: slo);
      expect(slo.samples, _closeList(lo.samples, 1e-7));
      for (var n = 0; n < 32; n++) {
        final r = b.processSample(x.samples[n]);
        expect(r.lowpass, lo.samples[n]);
        expect(r.highpass, hi.samples[n]);
      }
      a.dispose();
      b.dispose();
      s.dispose();
    });
  });

  group('FilterBank', () {
    test('size, defaults and per-filter settings', () {
      final bank = FilterBank(filters: 6);
      expect(bank.size, 6);
      expect(bank.frequency(0), 100);
      expect(bank.frequency(1), 200);
      bank
        ..setFrequency(2, 900)
        ..setQ(2, 7)
        ..setGain(2, 0.5);
      expect([bank.frequency(2), bank.q(2), bank.gain(2)], [900, 7, 0.5]);
      // Past the bank: setters ignore, getters read the last filter.
      bank.setFrequency(99, 1234);
      expect(bank.frequency(99), bank.frequency(5));
      bank.setHarmonic(110);
      expect(bank.frequency(3), closeTo(440, 1e-3));
      bank.setFrequencyRatio(100, 2);
      expect(bank.frequency(4), closeTo(1600, 1e-2));
      bank
        ..setFrequencyAll(250)
        ..setQAll(3)
        ..setGainAll(0.25);
      expect([bank.frequency(5), bank.q(0), bank.gain(1)], [250, 3, 0.25]);
      bank.dispose();
      final defaults = FilterBank();
      expect(defaults.size, 4);
      defaults.dispose();
    });

    test('each output is the impulse response of its coefficients', () {
      final bank = FilterBank(filters: 3)
        ..setFrequency(0, 300)
        ..setFrequency(2, 3000)
        ..setQAll(5);
      final outputs = [DspBlock(256), null, DspBlock(256)];
      expect(bank.process(_impulse(256), outputs), 256);
      for (final i in [0, 2]) {
        expect(
          outputs[i]!.samples,
          _closeList(_biquadImpulse(bank.coefficients(i), 256), 1e-5),
          reason: 'filter $i',
        );
      }
      // An empty list runs the bank without reading it.
      expect(bank.process(_impulse(16), const []), 16);
      bank.dispose();
    });

    test('its coefficients are the gain-bandpass design', () {
      final bank = FilterBank(filters: 2)
        ..setFrequency(1, 1500)
        ..setQ(1, 3)
        ..setGain(1, 0.5);
      final design = FilterCoefficients()
        ..type = FilterType.gainBandpass
        ..frequency = 1500
        ..q = 3
        ..gain = 0.5;
      expect(bank.coefficients(1), _closeList(design.coefficients, 1e-6));
      bank.dispose();
      design.dispose();
    });
  });

  group('FilterCoefficients', () {
    test('defaults and settings round-trip', () {
      final f = FilterCoefficients();
      expect(f.type, FilterType.lowpass);
      expect(f.frequency, 1000);
      expect(f.gain, 1);
      f
        ..type = FilterType.peakNotch
        ..frequency = 2000
        ..gain = 2
        ..q = 3
        ..resampling = 8;
      expect(f.type, FilterType.peakNotch);
      expect([f.frequency, f.gain, f.q], [2000, 2, 3]);
      expect(f.resampling, 8);
      f.dispose();
    });

    test('compute is the cookbook lowpass', () {
      const fs = 48000.0, f0 = 1000.0, q = 0.7071;
      final w = 2 * math.pi * f0 / fs;
      final alpha = math.sin(w) / (2 * q);
      final a0 = 1 + alpha;
      final expected = [
        (1 - math.cos(w)) / 2 / a0,
        (1 - math.cos(w)) / a0,
        (1 - math.cos(w)) / 2 / a0,
        -2 * math.cos(w) / a0,
        (1 - alpha) / a0,
      ];
      final got = FilterCoefficients.compute(
        FilterType.lowpass,
        frequency: f0,
        q: q,
        sampleRate: fs,
      );
      expect(got, _closeList(expected, 1e-6));
      expect(
        FilterCoefficients.compute(
          FilterType.lowpass,
          frequency: f0,
          q: q,
          sampleRate: 0,
        ),
        everyElement(0),
      );
      final matched = FilterCoefficients.computeMatched(
        FilterType.bandpass,
        frequency: 5000,
        q: 2,
        sampleRate: fs,
      );
      final plain = FilterCoefficients.compute(
        FilterType.bandpass,
        frequency: 5000,
        q: 2,
        sampleRate: fs,
      );
      expect(matched, isNot(plain));
    });

    test('process writes the coefficients as signals', () {
      final f = FilterCoefficients()
        ..type = FilterType.highpass
        ..frequency = 500
        ..q = 1;
      final c = f.coefficients;
      final a0 = DspBlock(64), b2 = DspBlock(64);
      expect(f.process(a0: a0, b2: b2, length: 64), 64);
      expect(a0.samples, everyElement(closeTo(c[0], 1e-7)));
      expect(b2.samples, everyElement(closeTo(c[4], 1e-7)));

      final g = FilterCoefficients()..type = FilterType.highpass;
      final b1 = DspBlock(64);
      g.processSignal(
        frequency: DspBlock(64)..fill(500),
        gain: DspBlock(64)..fill(1),
        q: DspBlock(64)..fill(1),
        b1: b1,
      );
      expect(b1.samples, everyElement(closeTo(c[3], 1e-6)));
      f.dispose();
      g.dispose();
    });
  });

  group('smoothing', () {
    test('Slide moves by 1/up of the distance per sample', () {
      final s = Slide()
        ..up = 10
        ..down = 20;
      expect([s.up, s.down], [10, 20]);
      expect(s.processSample(1), closeTo(0.1, 1e-6));
      expect(s.value, closeTo(0.1, 1e-6));
      s.reset();
      expect(s.value, 0);
      final block = DspBlock(4)..fill(1);
      s.process(block, block);
      expect(block.samples[0], closeTo(0.1, 1e-6));
      s.dispose();
    });

    test('RampSmooth ramps linearly', () {
      final r = RampSmooth()
        ..up = 10
        ..down = 20;
      expect([r.up, r.down], [10, 20]);
      r.setRamp(4);
      expect([r.up, r.down], [4, 4]);
      final block = DspBlock(6)..fill(1);
      r.process(block, block);
      expect(block.samples, _closeList([0.25, 0.5, 0.75, 1, 1, 1], 1e-6));
      r.reset();
      expect(r.value, 0);
      r.dispose();
    });

    test('SlewLimiter limits the change per sample', () {
      final s = SlewLimiter()
        ..minimum = -0.1
        ..maximum = 0.2;
      expect(s.minimum, closeTo(-0.1, 1e-7));
      expect(s.maximum, closeTo(0.2, 1e-7));
      s.value = 0.5;
      expect(s.value, 0.5);
      expect(s.processSample(1), closeTo(0.7, 1e-6));
      s.reset();
      final block = DspBlock(3)..fill(-1);
      s.process(block, block);
      expect(block.samples, _closeList([-0.1, -0.2, -0.3], 1e-6));
      final signal = DspBlock(3)..fill(-1);
      final t = SlewLimiter();
      t.processSignal(
        signal,
        signal,
        minimum: DspBlock(3)..fill(-0.5),
        maximum: DspBlock(3)..fill(0.5),
      );
      expect(signal.samples, _closeList([-0.5, -1, -1], 1e-6));
      s.dispose();
      t.dispose();
    });

    test('Slide and RampSmooth read their settings per sample', () {
      final s = Slide();
      final x = DspBlock(2)..fill(1);
      s.processSignal(
        x,
        x,
        up: DspBlock(2)..fill(2),
        down: DspBlock(2)..fill(2),
      );
      expect(x.samples, _closeList([0.5, 0.75], 1e-6));
      final r = RampSmooth();
      final y = DspBlock(2)..fill(1);
      r.processSignal(
        y,
        y,
        up: DspBlock(2)..fill(2),
        down: DspBlock(2)..fill(2),
      );
      expect(y.samples, _closeList([0.5, 1], 1e-6));
      s.dispose();
      r.dispose();
    });
  });

  test('FilterType mirrors every C filter type', () {
    expect(FilterType.values, hasLength(16));
    expect(FilterType.gainAllpass.native.value, 15);
    expect(FrequencyMode.values.map((m) => m.native.value), [0, 1, 2]);
  });
}
