// The filter-design toolkit of package:yse/dsp.dart (#113): FilterDesign,
// FilterResponse, FilterBands and ZPlane. Construct, settings round-trip,
// a designed filter behaves as designed (DC through a Butterworth lowpass,
// unit-circle poles), the classes hand coefficient lists to each other and
// to a BiquadCascade, and dispose is idempotent.
//
// The designs below set their own sample rate where a number depends on it.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

Matcher _closeList(List<double> expected, double tolerance) => pairwiseCompare(
  expected,
  (double e, double a) => (e - a).abs() <= tolerance,
  'within $tolerance of',
);

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every class disposes twice without harm', () {
    for (final make in <DspProcessor Function()>[
      FilterDesign.new,
      FilterResponse.new,
      FilterBands.new,
      ZPlane.new,
    ]) {
      final p = make()
        ..dispose()
        ..dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('FilterDesign', () {
    test('defaults and settings round-trip', () {
      final d = FilterDesign();
      expect(d.response, DesignResponse.lowpass);
      expect(d.topology, DesignTopology.butterworth);
      expect(d.order, 2);
      expect(d.frequency, 1000);
      expect(d.secondFrequency, 2000);
      expect(d.units, DesignUnits.hertz);
      expect(d.passbandRipple, 1);
      expect(d.stopbandAttenuation, 40);
      expect(d.sections, 0);
      expect(d.coefficients(), isEmpty);

      d
        ..response = DesignResponse.bandpass
        ..topology = DesignTopology.chebyshev1
        ..order = 5
        ..units = DesignUnits.normalized
        ..sampleRate = 44100
        ..passbandRipple = 0.5
        ..stopbandAttenuation = 60;
      d.setFrequencies(0.2, 0.4);
      expect(d.response, DesignResponse.bandpass);
      expect(d.topology, DesignTopology.chebyshev1);
      expect(d.order, 5);
      expect(d.units, DesignUnits.normalized);
      expect(d.sampleRate, 44100);
      expect([d.passbandRipple, d.stopbandAttenuation], [0.5, 60]);
      expect(d.frequency, closeTo(0.2, 1e-7));
      expect(d.secondFrequency, closeTo(0.4, 1e-7));
      d.frequency = 0.1;
      expect(d.frequency, closeTo(0.1, 1e-7));
      d.order = 1000;
      expect(d.order, FilterDesign.maxOrder);
      d.dispose();
    });

    test('a Butterworth lowpass passes DC at gain 1', () {
      final d = FilterDesign()
        ..order = 4
        ..frequency = 1000
        ..sampleRate = 48000;
      expect(d.design(), isTrue);
      expect(d.sections, 2);
      expect(d.poleCount, 4);
      final c = d.coefficients();
      expect(c, hasLength(10));
      expect(d.coefficientsDouble(), _closeList(c, 1e-6));
      expect(d.section(1), _closeList(c.sublist(5), 0));
      expect(d.section(9), everyElement(0));
      // A biquad's DC gain is (a0 + a1 + a2) / (1 + b1 + b2).
      var dc = 1.0;
      for (var s = 0; s < 2; s++) {
        final x = c.sublist(5 * s, 5 * s + 5);
        dc *= (x[0] + x[1] + x[2]) / (1 + x[3] + x[4]);
      }
      expect(dc, closeTo(1, 1e-4));

      final cascade = BiquadCascade()..smooth = false;
      cascade.setCoefficients(c);
      final step = DspBlock(48000)..fill(1);
      cascade.process(step, step);
      expect(step.samples.last, closeTo(1, 1e-3));
      cascade.dispose();
      d.dispose();
    });

    test('poles sit inside the unit circle; the transfer function', () {
      final d = FilterDesign()
        ..topology = DesignTopology.chebyshev2
        ..order = 6
        ..frequency = 0.3
        ..units = DesignUnits.normalized;
      expect(d.design(), isTrue);
      final poles = d.poles();
      expect(poles, hasLength(12));
      for (var i = 0; i < poles.length; i += 2) {
        expect(
          math.sqrt(poles[i] * poles[i] + poles[i + 1] * poles[i + 1]),
          lessThan(1),
        );
      }
      expect(d.zeroes(), hasLength(12));
      expect(d.gain, isNot(0));
      expect(d.numerator(), hasLength(7));
      final den = d.denominator();
      expect(den, hasLength(7));
      expect(den[0], 1);
      d.dispose();
    });

    test('an impossible design fails and has no sections', () {
      final d = FilterDesign()
        ..units = DesignUnits.normalized
        ..frequency = 0;
      expect(d.design(), isFalse);
      expect(d.sections, 0);
      d.dispose();
    });

    test('sectionRoots and sectionFromRoots invert each other', () {
      final section = FilterCoefficients.compute(
        FilterType.lowpass,
        frequency: 2000,
        q: 2,
        sampleRate: 48000,
      );
      final roots = FilterDesign.sectionRoots(section);
      expect(roots.valid, isTrue);
      expect(roots.zeroes, hasLength(4));
      // A lowpass has its zeroes at z = -1.
      expect(roots.zeroes[0], closeTo(-1, 1e-3));
      final back = FilterDesign.sectionFromRoots(
        section[0],
        roots.zeroes,
        roots.poles,
      );
      expect(back, _closeList(section, 1e-5));
      expect(FilterDesign.sectionRoots([0, 1, 1, 0, 0]).valid, isFalse);
      expect(() => FilterDesign.sectionRoots([1, 2]), throwsArgumentError);
    });
  });

  group('FilterResponse', () {
    test('capacity and points', () {
      final r = FilterResponse(capacity: 64);
      expect(r.capacity, 64);
      expect(r.points, 64);
      r.points = 32;
      expect(r.points, 32);
      r.points = 1000;
      expect(r.points, 64);
      expect(r.magnitude(), hasLength(64));
      r.dispose();
      final big = FilterResponse(capacity: 100000);
      expect(big.capacity, 16384);
      big.dispose();
    });

    test('the curves of a lowpass design', () {
      final d = FilterDesign()
        ..order = 4
        ..frequency = 0.25
        ..units = DesignUnits.normalized;
      d.design();
      final r = FilterResponse(capacity: 128);
      expect(r.analyseDesign(d), isTrue);
      expect(r.sections, 2);
      final m = r.magnitude();
      expect(m, hasLength(128));
      expect(m.first, closeTo(1, 1e-3));
      expect(m.last, lessThan(0.01));
      expect(r.frequency(64), closeTo(math.pi / 2, 1e-9));
      expect(r.phase(), hasLength(128));
      expect(r.phaseDelay(), hasLength(128));
      expect(r.groupDelay(), hasLength(128));
      expect(r.impulse()[0], isNot(0));
      expect(r.step().last, closeTo(1, 1e-2));

      final again = FilterResponse(capacity: 128);
      expect(again.analyse(d.coefficients()), isTrue);
      expect(again.magnitude(), _closeList(m, 1e-4));
      expect(again.analyseDouble(d.coefficientsDouble()), isTrue);
      expect(again.magnitude(), _closeList(m, 1e-6));
      expect(again.analyse([1, 2, 3]), isFalse);
      d.dispose();
      r.dispose();
      again.dispose();
    });

    test('a design without sections is refused', () {
      final r = FilterResponse();
      final d = FilterDesign();
      expect(r.analyseDesign(d), isFalse);
      r.dispose();
      d.dispose();
    });
  });

  group('FilterBands', () {
    test('defaults and per-band settings round-trip', () {
      final b = FilterBands();
      expect(b.bands, 1);
      expect(b.mode(0), BandMode.lowpass);
      expect(b.frequency(0), 1000);
      expect(b.gain(0), 1);
      expect(b.q(0), closeTo(0.7071, 1e-4));
      b
        ..bands = 3
        ..setMode(1, BandMode.peakNotch)
        ..setFrequency(1, 2500)
        ..setGain(1, 2)
        ..setQ(1, 3)
        ..setGainEnabled(1, true)
        ..setAnalog(1, true)
        ..setShowsHandle(1, true);
      expect(b.bands, 3);
      expect(b.mode(1), BandMode.peakNotch);
      expect([b.frequency(1), b.gain(1), b.q(1)], [2500, 2, 3]);
      expect(
        [b.gainEnabled(1), b.analog(1), b.showsHandle(1)],
        [true, true, true],
      );
      expect(b.bandwidth(1), closeTo(2500 / 3, 1e-2));
      b.setParameters(2, frequency: 500, gain: 0.5, q: 2);
      expect([b.frequency(2), b.gain(2), b.q(2)], [500, 0.5, 2]);
      b.setConstraints(
        2,
        minFrequency: 600,
        maxFrequency: 800,
        minGain: 0,
        maxGain: 0,
        minQ: 0,
        maxQ: 0,
      );
      expect(b.frequency(2), 600);
      expect(b.constraint(2, 0), 600);
      expect(b.constraint(2, 1), 800);
      b.bands = 100;
      expect(b.bands, FilterBands.maxBands);
      b.dispose();
    });

    test('display bands take coefficients; sections feed a cascade', () {
      final b = FilterBands();
      b.setMode(0, BandMode.display);
      b.setCoefficients(0, [0.5, 0.1, 0, 0, 0]);
      expect(b.coefficients(0), _closeList([0.5, 0.1, 0, 0, 0], 1e-7));
      b.setCoefficient(0, 2, 0.25);
      expect(b.coefficients(0)[2], 0.25);
      expect(b.setCascade([1, 0, 0, 0, 0, 0.5, 0, 0, 0, 0, 9]), 2);
      expect(b.bands, 2);
      expect(b.mode(1), BandMode.display);
      expect(b.sections(), _closeList([1, 0, 0, 0, 0, 0.5, 0, 0, 0, 0], 0));
      final at = b.responseAt(1000, sampleRate: 48000)!;
      expect(at.amplitude, closeTo(0.5, 1e-6));
      expect(b.setCascade([1, 2]), 0);
      expect(() => b.setCoefficients(0, [1]), throwsArgumentError);
      b.dispose();
    });

    test('a flat band; the response into FilterResponse', () {
      final b = FilterBands()..setMode(0, BandMode.lowShelf);
      b
        ..setGain(0, 4)
        ..flat(0);
      expect(b.gain(0), 1);
      b.setMode(0, BandMode.lowpass);
      final curves = FilterResponse(capacity: 64);
      expect(b.response(curves, sampleRate: 48000), isTrue);
      expect(curves.magnitude().first, closeTo(1, 1e-3));
      expect(
        b.sections(sampleRate: 48000),
        _closeList(b.coefficients(0, sampleRate: 48000), 0),
      );
      expect(b.responseAt(double.nan), isNull);
      b.dispose();
      curves.dispose();
    });
  });

  group('ZPlane', () {
    test('defaults, sections and order', () {
      final z = ZPlane();
      expect(z.sections, 1);
      expect(z.order, 2);
      expect(z.section(0), _closeList([1, 0, 0, 0, 0], 0));
      expect(z.section(5), _closeList([1, 0, 0, 0, 0], 0));
      z.order = 5;
      expect(z.sections, 3);
      expect(z.order, 6);
      z.sections = 100;
      expect(z.sections, ZPlane.maxSections);
      z.dispose();
    });

    test('coefficients in, roots and gains out', () {
      final lowpass = FilterCoefficients.compute(
        FilterType.lowpass,
        frequency: 3000,
        q: 1,
        sampleRate: 48000,
      );
      final z = ZPlane();
      expect(z.setCascade([...lowpass, ...lowpass]), 2);
      expect(z.coefficients(), _closeList([...lowpass, ...lowpass], 1e-7));
      expect(z.hasFiniteZeroes(0), isTrue);
      expect(z.gain(1), closeTo(lowpass[0], 1e-7));
      expect(z.gains(), _closeList([lowpass[0], lowpass[0]], 1e-7));
      expect(z.zero(0).real, closeTo(-1, 1e-3));
      expect(z.zeroes(), hasLength(8));
      expect(z.poles(), hasLength(8));
      final p = z.pole(0);
      expect(
        math.sqrt(p.real * p.real + p.imaginary * p.imaginary),
        lessThan(1),
      );

      z.setCoefficients(0, [1, 0, 0, 0, 0]);
      z.setCoefficient(0, 1, 0.5);
      expect(z.section(0), _closeList([1, 0.5, 0, 0, 0], 0));
      z.dispose();
    });

    test('moving roots edits the section; constrainPoles', () {
      final z = ZPlane();
      expect(z.moveZero(0, 0.5, 0.5), isTrue);
      final zero = z.zero(0);
      expect(zero.real, closeTo(0.5, 1e-6));
      expect(zero.imaginary.abs(), closeTo(0.5, 1e-6));
      expect(z.moveZero(99, 0, 0), isFalse);
      z.constrainPoles = true;
      expect(z.constrainPoles, isTrue);
      expect(z.movePole(0, 2, 0), isTrue);
      final pole = z.pole(0);
      expect(pole.real.abs(), lessThanOrEqualTo(0.9999 + 1e-6));
      z.dispose();
    });
  });
}
