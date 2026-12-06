// The signal operators of package:yse/dsp.dart (#121): each stateless
// operator's block output matches its static value formula and the formula
// gives the documented result, the stateful ones (accumulator, delta,
// degrade, downsample) keep and reset their state, the two-output
// converters fill only the outputs they are given, and dispose is
// idempotent.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// A block of [values].
DspBlock _block(List<double> values) => DspBlock.fromList(values);

/// Some samples across the range most operators care about.
const _inputs = <double>[-3.7, -1.5, -1, -0.5, -0.25, 0, 0.3, 0.5, 1, 2.25, 7];

/// Runs [process] over [_inputs] into a new block and returns the output.
List<double> _run(int Function(DspBlock input, DspBlock output) process) {
  final input = _block(_inputs);
  final output = DspBlock(_inputs.length);
  expect(process(input, output), _inputs.length);
  return output.samples;
}

Matcher _closeTo(List<double> expected, [double tolerance = 1e-5]) =>
    pairwiseCompare<double, double>(
      expected,
      (e, a) => (e - a).abs() <= tolerance,
      'within $tolerance of',
    );

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every operator disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      Accumulator.new,
      ReverseSubtract.new,
      ReverseDivide.new,
      Modulo.new,
      Bitwise.new,
      Bitnot.new,
      Bitshift.new,
      Bitsafe.new,
      Compare.new,
      Minimum.new,
      Maximum.new,
      Degrade.new,
      Delta.new,
      Downsample.new,
      Fold.new,
      Overdrive.new,
      CartToPolar.new,
      PolarToCart.new,
      PhaseWrap.new,
      Round.new,
      Trunc.new,
      Scale.new,
      Trig.new,
      ArcTangent2.new,
      AmpToDb.new,
      DbToAmp.new,
      MsToSamples.new,
      SamplesToMs.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('the binary operators', () {
    test('give the documented values', () {
      expect(ReverseSubtract.value(0.25, 1), 0.75);
      expect(ReverseDivide.value(4, 1), 0.25);
      expect(ReverseDivide.value(0, 1), 0);
      expect(Modulo.value(5.5, 2), 1.5);
      expect(Modulo.value(-5.5, 2), -1.5);
      expect(Modulo.value(3, 0), 0);
      expect(Minimum.value(2, 3), 2);
      expect(Maximum.value(2, 3), 3);
      expect(Maximum.value(double.nan, 3), 3);
      expect(ArcTangent2.value(1, 0), closeTo(math.pi / 2, 1e-6));
    });

    test('process a block with a number as the value formula does', () {
      final cases = <String, (DspProcessor, double Function(double))>{
        'reverse subtract': (
          ReverseSubtract(),
          (x) => ReverseSubtract.value(x, 1),
        ),
        'reverse divide': (ReverseDivide(), (x) => ReverseDivide.value(x, 1)),
        'modulo': (Modulo(), (x) => Modulo.value(x, 1)),
        'minimum': (Minimum(), (x) => Minimum.value(x, 1)),
        'maximum': (Maximum(), (x) => Maximum.value(x, 1)),
      };
      for (final MapEntry(key: name, value: (p, f)) in cases.entries) {
        final out = _run(
          (i, o) => switch (p) {
            final ReverseSubtract p => p.process(i, o, right: 1),
            final ReverseDivide p => p.process(i, o, right: 1),
            final Modulo p => p.process(i, o, divisor: 1),
            final Minimum p => p.process(i, o, right: 1),
            final Maximum p => p.process(i, o, right: 1),
            _ => throw StateError(name),
          },
        );
        expect(out, _closeTo([for (final x in _inputs) f(x)]), reason: name);
        p.dispose();
      }
    });

    test('read a second signal per sample', () {
      final min = Minimum();
      final right = _block([for (var i = 0; i < _inputs.length; i++) i - 5.0]);
      final out = _run((i, o) => min.processSignal(i, o, right: right));
      expect(
        out,
        _closeTo([
          for (var i = 0; i < _inputs.length; i++)
            math.min(_inputs[i], i - 5.0),
        ]),
      );
      min.dispose();
    });

    test('compare, with and without a tolerance', () {
      expect(Compare.value(CompareOp.greater, 2, 1), 1);
      expect(Compare.value(CompareOp.less, 2, 1), 0);
      expect(Compare.value(CompareOp.equal, 1.05, 1), 0);
      expect(Compare.value(CompareOp.equal, 1.05, 1, fuzzy: 0.1), 1);
      final c = Compare(op: CompareOp.greaterEqual);
      expect(c.op, CompareOp.greaterEqual);
      final out = _run((i, o) => c.process(i, o, right: 0.5));
      expect(out, [for (final x in _inputs) x >= 0.5 ? 1.0 : 0.0]);
      c
        ..op = CompareOp.notEqual
        ..fuzzy = -1;
      expect(c.op, CompareOp.notEqual);
      expect(c.fuzzy, 0, reason: 'a negative tolerance is taken as 0');
      c.dispose();
    });
  });

  group('the bit operators', () {
    test('and, or and xor read as integers', () {
      expect(Bitwise.value(BitwiseOp.and, 6, 3, mode: BitMode.integer), 2);
      expect(Bitwise.value(BitwiseOp.or, 6, 3, mode: BitMode.integer), 7);
      expect(Bitwise.value(BitwiseOp.xor, 6, 3, mode: BitMode.integer), 5);
      // As a bit pattern, a full mask keeps the float as it is.
      expect(Bitwise.value(BitwiseOp.and, 1.5, 0xFFFFFFFF), 1.5);
    });

    test('a bitwise block works against the mask', () {
      final b = Bitwise(op: BitwiseOp.and, mask: 3, mode: BitMode.integer);
      expect(b.mask, 3);
      expect(b.mode, BitMode.integer);
      final input = _block([4, 5, 6, 7]);
      final out = DspBlock(4);
      b.process(input, out);
      expect(out.samples, [0, 1, 2, 3]);
      expect(() => b.mask = -1, throwsRangeError);
      b.dispose();
    });

    test('not and shift', () {
      expect(Bitnot.value(5, mode: BitMode.integer), -6);
      expect(Bitshift.value(3, 2, mode: BitMode.integer), 12);
      expect(Bitshift.value(12, -2, mode: BitMode.integer), 3);
      final s = Bitshift(shift: 1, mode: BitMode.integer);
      expect(s.shift, 1);
      final out = DspBlock(3);
      s.process(_block([1, 2, 3]), out);
      expect(out.samples, [2, 4, 6]);
      s.dispose();
    });

    test('bitsafe replaces NaN and infinity with 0, in place', () {
      expect(Bitsafe.value(double.nan), 0);
      expect(Bitsafe.value(double.infinity), 0);
      expect(Bitsafe.value(0.25), 0.25);
      final b = Bitsafe();
      final block = _block([1, double.nan, -2, double.negativeInfinity]);
      b.process(block, block);
      expect(block.samples, [1, 0, -2, 0]);
      b.dispose();
    });
  });

  group('the unary operators', () {
    test('match their value formula on a block', () {
      final cases = <String, (DspProcessor, double Function(double))>{
        'round': (Round(step: 0.5), (x) => Round.value(x, 0.5)),
        'trunc': (Trunc(), Trunc.value),
        'phase wrap': (PhaseWrap(), PhaseWrap.value),
        'trig': (Trig(function: TrigFunction.sin), (x) => math.sin(x)),
        'amp to db': (AmpToDb(), AmpToDb.value),
        'db to amp': (DbToAmp(), DbToAmp.value),
        'fold': (Fold(), (x) => Fold.value(x, 0, 1)),
        'scale': (Scale(), (x) => Scale.value(x)),
      };
      for (final MapEntry(key: name, value: (p, f)) in cases.entries) {
        final out = _run(
          (i, o) => switch (p) {
            final Round p => p.process(i, o),
            final Trunc p => p.process(i, o),
            final PhaseWrap p => p.process(i, o),
            final Trig p => p.process(i, o),
            final AmpToDb p => p.process(i, o),
            final DbToAmp p => p.process(i, o),
            final Fold p => p.process(i, o),
            final Scale p => p.process(i, o),
            _ => throw StateError(name),
          },
        );
        expect(
          out,
          _closeTo([for (final x in _inputs) f(x)], 1e-4),
          reason: name,
        );
        p.dispose();
      }
    });

    test('give the documented values', () {
      expect(Round.value(0.5, 1), 1);
      expect(Round.value(-0.5, 1), -1);
      expect(Round.value(0.9, 1, nearest: false), 0);
      expect(Round.value(0.37, 0), closeTo(0.37, 1e-6));
      expect(Trunc.value(-1.7), -1);
      expect(PhaseWrap.value(3 * math.pi / 2), closeTo(-math.pi / 2, 1e-5));
      expect(Trig.value(TrigFunction.acos, 2), 0);
      expect(AmpToDb.value(1), 0);
      expect(AmpToDb.value(0), AmpToDb.floor);
      expect(DbToAmp.value(-20), closeTo(0.1, 1e-6));
      expect(Fold.value(1.25, 0, 1), closeTo(0.75, 1e-6));
      expect(Fold.value(1.25, 0, 1, mode: FoldMode.wrap), closeTo(0.25, 1e-6));
      expect(Fold.value(1.25, 0, 1, mode: FoldMode.clip), 1);
      expect(Scale.value(0.5, outHigh: 10), closeTo(5, 1e-5));
      expect(Scale.value(0.5, outHigh: 10, exponent: 2), closeTo(2.5, 1e-5));
      expect(MsToSamples.value(1000, 48000), 48000);
      expect(SamplesToMs.value(24000, 48000), 500);
      expect(SamplesToMs.value(1, 0), 0);
    });

    test('keep their settings', () {
      final r = Round(step: 2, nearest: false);
      expect(r.step, 2);
      expect(r.nearest, isFalse);
      r.nearest = true;
      expect(r.nearest, isTrue);
      r.dispose();

      final f = Fold()
        ..mode = FoldMode.clip
        ..setRange(-1, 1);
      expect(f.mode, FoldMode.clip);
      expect((f.low, f.high), (-1, 1));
      f.high = double.nan;
      expect(f.high, 1, reason: 'a limit that is not finite is ignored');
      expect(f.processSample(3), 1);
      f.dispose();

      final s = Scale()
        ..setInRange(0, 127)
        ..setOutRange(-1, 1)
        ..mode = ScaleMode.classic;
      expect((s.inLow, s.inHigh, s.outLow, s.outHigh), (0, 127, -1, 1));
      expect(s.mode, ScaleMode.classic);
      s.dispose();

      final t = Trig(function: TrigFunction.tanh);
      expect(t.function, TrigFunction.tanh);
      t.dispose();
    });

    test('the per-sample settings of a fold also set its limits', () {
      final f = Fold();
      final out = DspBlock(2);
      f.processSignal(
        _block([5, 5]),
        out,
        low: _block([0, 0]),
        high: _block([2, 4]),
      );
      expect(out.samples, _closeTo([1, 3]));
      expect(f.high, 4);
      f.dispose();
    });
  });

  group('the stateful operators', () {
    test('an accumulator sums and resets', () {
      final a = Accumulator(initial: 10);
      expect(a.sum, 10);
      final out = DspBlock(4);
      a.process(_block([1, 1, 1, 1]), out);
      expect(out.samples, [11, 12, 13, 14]);
      expect(a.sum, 14);
      a.sum = 0;
      expect(a.processSample(2), 2);
      a.processReset(_block([1, 1, 1, 1]), out, reset: _block([0, 1, 0, 0]));
      expect(out.samples, [3, 1, 2, 3]);
      expect(a.processSampleReset(5, 1), 5);
      a.reset();
      expect(a.sum, 0);
      a.dispose();
    });

    test('a delta differentiates, remembering the last sample', () {
      final d = Delta();
      final out = DspBlock(4);
      d.process(_block([1, 3, 6, 10]), out);
      expect(out.samples, [1, 2, 3, 4]);
      expect(d.previous, 10);
      d.previous = 20;
      expect(d.processSample(25), 5);
      d.reset();
      expect(d.previous, 0);
      d.dispose();
    });

    test('a degrade holds every second sample at ratio 0.5', () {
      final d = Degrade()..ratio = 0.5;
      expect(d.ratio, 0.5);
      expect(d.bits, 24);
      final out = DspBlock(6);
      d.process(_block([0.1, 0.2, 0.3, 0.4, 0.5, 0.6]), out);
      // Takes at samples 0, 2, 4, each held one more sample.
      expect(out.samples, _closeTo([0.1, 0.1, 0.3, 0.3, 0.5, 0.5]));
      d
        ..ratio = 1
        ..bits = 1;
      expect(d.processSample(0.7), 0, reason: '1 bit: -1 or 0');
      expect(d.processSample(-0.3), -1);
      d.bits = 99;
      expect(d.bits, 24, reason: 'clamped to 1 .. 24');
      d.dispose();
    });

    test('a downsample holds each take for the period', () {
      final d = Downsample()..period = 3;
      expect(d.period, 3);
      final out = DspBlock(7);
      d.process(_block([1, 2, 3, 4, 5, 6, 7]), out);
      expect(out.samples, [1, 1, 1, 4, 4, 4, 7]);
      expect(d.held, 7);
      d.period = 0.25;
      expect(d.period, 1, reason: 'raised to 1');
      d.dispose();
    });

    test('an overdrive at drive 1 passes the range and clips past it', () {
      final o = Overdrive();
      expect(o.drive, 1);
      expect(o.processSample(0.5), closeTo(0.5, 1e-6));
      expect(o.processSample(3), 1);
      o.drive = 4;
      expect(o.processSample(0.1), greaterThan(0.3));
      o.dispose();
    });
  });

  group('the converters with two outputs', () {
    test('the value formulas give a record and invert each other', () {
      final polar = CartToPolar.value(3, 4);
      expect(polar.magnitude, closeTo(5, 1e-5));
      expect(polar.phase, closeTo(math.atan2(4, 3), 1e-5));
      final cart = PolarToCart.value(polar.magnitude, polar.phase);
      expect(cart.re, closeTo(3, 1e-4));
      expect(cart.im, closeTo(4, 1e-4));
    });

    test('a block fills only the outputs it is given', () {
      final c = CartToPolar();
      final re = _block([3, 0, -1]);
      final magnitude = DspBlock(3);
      expect(c.process(re: re, im: 4, magnitude: magnitude), 3);
      expect(magnitude.samples, _closeTo([5, 4, math.sqrt(17)]));
      final phase = DspBlock(3);
      expect(c.processSignal(re: re, im: _block([0, 1, 0]), phase: phase), 3);
      expect(phase.samples, _closeTo([0, math.pi / 2, math.pi]));
      expect(c.process(re: re, im: 0), 3, reason: 'no output still runs');
      c.dispose();

      final p = PolarToCart();
      final real = DspBlock(2);
      final imaginary = DspBlock(2);
      p.process(magnitude: _block([2, 2]), phase: 0, re: real, im: imaginary);
      expect(real.samples, _closeTo([2, 2]));
      expect(imaginary.samples, _closeTo([0, 0]));
      p.dispose();
    });
  });

  test('the unit converters follow the live sample rate', () {
    final m = MsToSamples();
    final s = SamplesToMs();
    final out = DspBlock(1);
    m.process(_block([1000]), out);
    final rate = out.samples[0];
    expect(rate, inInclusiveRange(8000, 384000));
    s.process(_block([rate]), out);
    expect(out.samples[0], closeTo(1000, 1e-2));
    m.dispose();
    s.dispose();
  });

  test('a block shorter than the length throws', () {
    final m = Minimum();
    expect(
      () => m.processSignal(DspBlock(8), DspBlock(8), right: DspBlock(4)),
      throwsRangeError,
    );
    m.dispose();
  });
}
