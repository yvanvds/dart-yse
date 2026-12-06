import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'dsp_processor.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_operators.g.dart';

// The signal operators (yse_dsp_operators.h, #121): arithmetic the other
// way round, bit manipulation, comparison, rounding, folding, mapping,
// trigonometry and unit conversion. The plain accessors come from
// dsp_operators.g.dart (tool/gen_dsp_processors.dart); this file holds the
// constructors, the static `value` formulas and the members with a shape
// of their own.
//
// The stateless operators have a static `value` that computes one sample
// without a processor, every setting an argument.

/// A running sum: each output sample is the sum of every input sample so
/// far, the current one included.
///
/// Integrates a signal: a constant input becomes a ramp, a stream of 1s
/// counts samples, and a frequency over the sample rate becomes a phase.
/// The sum is kept in double precision, so a long accumulation of small
/// values does not drift; nothing wraps or limits it. [reset], [sum] and a
/// reset signal ([processReset]) start it over.
///
/// Mirrors the engine's `YSE::DSP::accumulator`.
final class Accumulator extends DspProcessor with _AccumulatorGenerated {
  /// An accumulator whose sum starts at [initial].
  Accumulator({double initial = 0})
    : super.adopt(
        bindings.dsp_accumulator_create(initial),
        'yse_dsp_accumulator_create',
      );

  /// The sum, kept in double precision: the last sample output, or the
  /// value set since. Setting it makes the next output that value plus
  /// that sample's input.
  double get sum => bindings.dsp_accumulator_get_sum(handle);
  set sum(double value) => bindings.dsp_accumulator_set(handle, value);
}

/// Reversed subtraction, `right - input` per sample: with a right operand
/// of 1 it turns a 0 .. 1 envelope or ramp upside down.
///
/// Mirrors the engine's `YSE::DSP::reverseSubtract`.
final class ReverseSubtract extends DspProcessor
    with _ReverseSubtractGenerated {
  /// A reversed subtraction.
  ReverseSubtract()
    : super.adopt(
        bindings.dsp_reverse_subtract_create(),
        'yse_dsp_reverse_subtract_create',
      );

  /// One sample, without a processor: `right - input`.
  static double value(double input, double right) =>
      bindings.dsp_reverse_subtract_value(input, right);
}

/// Reversed division, `right / input` per sample: with a right operand of
/// 1 it gives the reciprocal. An input of exactly 0 gives 0 rather than an
/// infinity.
///
/// Mirrors the engine's `YSE::DSP::reverseDivide`.
final class ReverseDivide extends DspProcessor with _ReverseDivideGenerated {
  /// A reversed division.
  ReverseDivide()
    : super.adopt(
        bindings.dsp_reverse_divide_create(),
        'yse_dsp_reverse_divide_create',
      );

  /// One sample, without a processor: `right / input`, or 0 when [input] is
  /// 0.
  static double value(double input, double right) =>
      bindings.dsp_reverse_divide_value(input, right);
}

/// The floating remainder of `input / divisor` per sample, as C's `fmod`:
/// the remainder has the sign of the input (`-5.5 % 2` is -1.5). A divisor
/// of 0 gives 0.
///
/// Mirrors the engine's `YSE::DSP::modulo`.
final class Modulo extends DspProcessor with _ModuloGenerated {
  /// A remainder.
  Modulo() : super.adopt(bindings.dsp_modulo_create(), 'yse_dsp_modulo_create');

  /// One sample, without a processor: the remainder of `input / divisor`,
  /// or 0 when [divisor] is 0.
  static double value(double input, double divisor) =>
      bindings.dsp_modulo_value(input, divisor);
}

/// Bitwise and, or or exclusive-or of a signal with a 32-bit [mask] or a
/// second signal: glitch and bitcrush sounds.
///
/// [mode] says how a sample is read as 32 bits: its float bit pattern
/// ([BitMode.bits]: [BitwiseOp.and] with `0xFFFF0000` drops the low mantissa
/// bits) or the integer it converts to. A bit-pattern result that is NaN or
/// infinity gives 0, so none leaves the processor.
///
/// Mirrors the engine's `YSE::DSP::bitwise`.
final class Bitwise extends DspProcessor with _BitwiseGenerated {
  /// A bitwise [op] against [mask], reading the operands as [mode].
  Bitwise({
    BitwiseOp op = BitwiseOp.and,
    int mask = 0,
    BitMode mode = BitMode.bits,
  }) : super.adopt(
         bindings.dsp_bitwise_create(
           op.native,
           checkUnsigned(mask, 'mask'),
           mode.native,
         ),
         'yse_dsp_bitwise_create',
       );

  /// One sample, without a processor: [left] [op] the 32 bits [rightBits],
  /// the operands read as [mode].
  static double value(
    BitwiseOp op,
    double left,
    int rightBits, {
    BitMode mode = BitMode.bits,
  }) => bindings.dsp_bitwise_value(
    op.native,
    mode.native,
    left,
    checkUnsigned(rightBits, 'rightBits'),
  );
}

/// Inverts every bit of every sample: in [BitMode.bits] the sign, exponent
/// and mantissa bits of the float, in [BitMode.integer] `-n - 1`. A
/// bit-pattern result that is NaN or infinity gives 0.
///
/// Mirrors the engine's `YSE::DSP::bitnot`.
final class Bitnot extends DspProcessor with _BitnotGenerated {
  /// A bit inverter reading the samples as [mode].
  Bitnot({BitMode mode = BitMode.bits})
    : super.adopt(
        bindings.dsp_bitnot_create(mode.native),
        'yse_dsp_bitnot_create',
      );

  /// One sample, without a processor: [input] with every bit inverted,
  /// read as [mode].
  static double value(double input, {BitMode mode = BitMode.bits}) =>
      bindings.dsp_bitnot_value(mode.native, input);
}

/// Shifts the bits of every sample left (a positive [shift], toward the
/// sign bit) or right (a negative one).
///
/// In [BitMode.bits] the shift is logical on the float bit pattern; in
/// [BitMode.integer] a left shift doubles the integer per bit and a right
/// shift halves it, keeping the sign. A bit-pattern result that is NaN or
/// infinity gives 0.
///
/// Mirrors the engine's `YSE::DSP::bitshift`.
final class Bitshift extends DspProcessor with _BitshiftGenerated {
  /// A shift of [shift] bits, reading the samples as [mode].
  Bitshift({int shift = 0, BitMode mode = BitMode.bits})
    : super.adopt(
        bindings.dsp_bitshift_create(shift, mode.native),
        'yse_dsp_bitshift_create',
      );

  /// One sample, without a processor: [input] shifted by [shift] bits, read
  /// as [mode].
  static double value(double input, int shift, {BitMode mode = BitMode.bits}) =>
      bindings.dsp_bitshift_value(mode.native, shift, input);
}

/// Replaces NaN and infinite samples with 0 and passes every other sample
/// through bit for bit: the guard at the end of a feedback path, where one
/// NaN otherwise stays for good. Process in place to clean a block.
///
/// Mirrors the engine's `YSE::DSP::bitsafe`.
final class Bitsafe extends DspProcessor with _BitsafeGenerated {
  /// A NaN guard.
  Bitsafe()
    : super.adopt(bindings.dsp_bitsafe_create(), 'yse_dsp_bitsafe_create');

  /// One sample, without a processor: 0 for NaN or infinity, else [input].
  static double value(double input) => bindings.dsp_bitsafe_value(input);
}

/// Compares a signal with a number or a second signal per sample: exactly
/// 1 where `input op right` holds and 0 where it does not, ready to gate,
/// count or switch with.
///
/// [fuzzy] widens equality. A NaN compares false everywhere, so it gives 0
/// for every [op] but [CompareOp.notEqual].
///
/// Mirrors the engine's `YSE::DSP::compare`.
final class Compare extends DspProcessor with _CompareGenerated {
  /// A comparison [op], exact.
  Compare({CompareOp op = CompareOp.equal})
    : super.adopt(
        bindings.dsp_compare_create(op.native),
        'yse_dsp_compare_create',
      );

  /// One sample, without a processor: 1 when `input op right` holds within
  /// [fuzzy], else 0.
  static double value(
    CompareOp op,
    double input,
    double right, {
    double fuzzy = 0,
  }) => bindings.dsp_compare_value(op.native, input, right, fuzzy);
}

/// The smaller of a signal and a number or a second signal, per sample:
/// against a number it clamps the signal from above. Where one side is NaN
/// the other is the result.
///
/// Mirrors the engine's `YSE::DSP::minimum`.
final class Minimum extends DspProcessor with _MinimumGenerated {
  /// A minimum.
  Minimum()
    : super.adopt(bindings.dsp_minimum_create(), 'yse_dsp_minimum_create');

  /// One sample, without a processor: the smaller of [input] and [right].
  static double value(double input, double right) =>
      bindings.dsp_minimum_value(input, right);
}

/// The larger of a signal and a number or a second signal, per sample:
/// against a number it clamps the signal from below (against 0, a
/// half-wave rectifier). Where one side is NaN the other is the result.
///
/// Mirrors the engine's `YSE::DSP::maximum`.
final class Maximum extends DspProcessor with _MaximumGenerated {
  /// A maximum.
  Maximum()
    : super.adopt(bindings.dsp_maximum_create(), 'yse_dsp_maximum_create');

  /// One sample, without a processor: the larger of [input] and [right].
  static double value(double input, double right) =>
      bindings.dsp_maximum_value(input, right);
}

/// A bitcrusher: holds the input at a fraction of the sample rate
/// ([ratio]) and quantizes it to a number of [bits].
///
/// The defaults, ratio 1 and 24 bits, take every sample and quantize with
/// steps of 2^-23 only. An input sample that is not finite is not taken, so
/// a stray NaN cannot latch the output.
///
/// Mirrors the engine's `YSE::DSP::degrade`.
final class Degrade extends DspProcessor with _DegradeGenerated {
  /// A bitcrusher at ratio 1 and 24 bits.
  Degrade()
    : super.adopt(bindings.dsp_degrade_create(), 'yse_dsp_degrade_create');
}

/// The first difference, `x[n] - x[n - 1]`: a ramp becomes its slope, a
/// step a one-sample impulse. On a [Phasor] the wrap shows as one large
/// negative sample, a way to find the start of each cycle.
///
/// The sample before the first is 0, so the first output is the first
/// input.
///
/// Mirrors the engine's `YSE::DSP::delta`.
final class Delta extends DspProcessor with _DeltaGenerated {
  /// A first difference.
  Delta() : super.adopt(bindings.dsp_delta_create(), 'yse_dsp_delta_create');

  /// The remembered sample: the last input, or the value set since. Setting
  /// it makes the next output that sample's input minus the value.
  double get previous => bindings.dsp_delta_get_previous(handle);
  set previous(double value) => bindings.dsp_delta_set(handle, value);
}

/// Downsamples a signal: takes an input sample every [period] samples and
/// holds it in between.
///
/// A fractional period takes at uneven distances whose average is exact.
/// An input sample that is not finite is not taken.
///
/// Mirrors the engine's `YSE::DSP::downsample`.
final class Downsample extends DspProcessor with _DownsampleGenerated {
  /// A downsampler at period 1, taking every sample.
  Downsample()
    : super.adopt(
        bindings.dsp_downsample_create(),
        'yse_dsp_downsample_create',
      );
}

/// Keeps a signal inside [low] .. [high]: a sample outside is folded back
/// from the limits, wrapped around to the other side, or clipped ([mode]).
/// Driving a sine past the limits in [FoldMode.fold] gives wavefolding.
///
/// A sample inside the range passes bit for bit.
///
/// Mirrors the engine's `YSE::DSP::fold`.
final class Fold extends DspProcessor with _FoldGenerated {
  /// A folder into 0 .. 1.
  Fold() : super.adopt(bindings.dsp_fold_create(), 'yse_dsp_fold_create');

  /// One value, without a processor: [value] limited to [low] .. [high]
  /// (either order, both finite) as [mode] says.
  static double value(
    double value,
    double low,
    double high, {
    FoldMode mode = FoldMode.fold,
  }) => bindings.dsp_fold_value(value, low, high, mode.native);
}

/// A soft clipper: amplifies a signal by [drive] and rounds its peaks off
/// into -1 .. 1.
///
/// For `|x| < 1` the output is `sign(x) * (1 - (1 - |x|)^drive)`, and
/// `sign(x)` beyond. A drive of 1 is linear inside the range.
///
/// Mirrors the engine's `YSE::DSP::overdrive`.
final class Overdrive extends DspProcessor with _OverdriveGenerated {
  /// A soft clipper at drive 1.
  Overdrive()
    : super.adopt(bindings.dsp_overdrive_create(), 'yse_dsp_overdrive_create');
}

/// Cartesian to polar per sample: a real / imaginary pair to a magnitude
/// (`hypot(re, im)`) and a phase (`atan2(im, re)`, -pi .. pi). On the two
/// outputs of a Hilbert transform it gives the envelope and the
/// instantaneous phase. A non-finite result is 0.
///
/// Mirrors the engine's `YSE::DSP::cartToPolar`.
final class CartToPolar extends DspProcessor with _CartToPolarGenerated {
  /// A Cartesian to polar converter.
  CartToPolar()
    : super.adopt(
        bindings.dsp_cart_to_polar_create(),
        'yse_dsp_cart_to_polar_create',
      );

  /// One point, without a processor: the magnitude and phase of ([re],
  /// [im]).
  static ({double magnitude, double phase}) value(double re, double im) =>
      using((arena) {
        final magnitude = arena<Float>();
        final phase = arena<Float>();
        bindings.dsp_cart_to_polar_value(re, im, magnitude, phase);
        return (magnitude: magnitude.value, phase: phase.value);
      });
}

/// Polar to Cartesian per sample: a magnitude and a phase (radians) to
/// `re = magnitude * cos(phase)` and `im = magnitude * sin(phase)`, the
/// inverse of [CartToPolar]. A non-finite result is 0.
///
/// Mirrors the engine's `YSE::DSP::polarToCart`.
final class PolarToCart extends DspProcessor with _PolarToCartGenerated {
  /// A polar to Cartesian converter.
  PolarToCart()
    : super.adopt(
        bindings.dsp_polar_to_cart_create(),
        'yse_dsp_polar_to_cart_create',
      );

  /// One point, without a processor: the real and imaginary parts of
  /// ([magnitude], [phase]).
  static ({double re, double im}) value(double magnitude, double phase) =>
      using((arena) {
        final re = arena<Float>();
        final im = arena<Float>();
        bindings.dsp_polar_to_cart_value(magnitude, phase, re, im);
        return (re: re.value, im: im.value);
      });
}

/// Wraps every sample, an angle in radians, into -pi .. pi by whole turns:
/// for a phase difference or an accumulated phase. A non-finite input
/// gives 0.
///
/// Mirrors the engine's `YSE::DSP::phaseWrap`.
final class PhaseWrap extends DspProcessor with _PhaseWrapGenerated {
  /// A phase wrapper.
  PhaseWrap()
    : super.adopt(
        bindings.dsp_phase_wrap_create(),
        'yse_dsp_phase_wrap_create',
      );

  /// One sample, without a processor: [input] wrapped into -pi .. pi.
  static double value(double input) => bindings.dsp_phase_wrap_value(input);
}

/// Rounds every sample to a multiple of [step]: 1 to whole numbers, 0.5 to
/// halves, 12 to octaves of semitones. A step of 0 passes the signal
/// through. No NaN or infinity leaves the processor.
///
/// Mirrors the engine's `YSE::DSP::round`.
final class Round extends DspProcessor with _RoundGenerated {
  /// A rounder to multiples of [step], to the nearest one when [nearest]
  /// and down otherwise.
  Round({double step = 1, bool nearest = true})
    : super.adopt(
        bindings.dsp_round_create(step, nearest ? 1 : 0),
        'yse_dsp_round_create',
      );

  /// One sample, without a processor: [input] rounded to a multiple of
  /// [step], the nearest one or the one below.
  static double value(double input, double step, {bool nearest = true}) =>
      bindings.dsp_round_value(input, step, nearest ? 1 : 0);
}

/// Drops the fractional part of every sample, toward zero: 1.7 gives 1,
/// -1.7 gives -1. A non-finite input gives 0.
///
/// Mirrors the engine's `YSE::DSP::trunc`.
final class Trunc extends DspProcessor with _TruncGenerated {
  /// A truncation.
  Trunc() : super.adopt(bindings.dsp_trunc_create(), 'yse_dsp_trunc_create');

  /// One sample, without a processor: [input] truncated toward zero.
  static double value(double input) => bindings.dsp_trunc_value(input);
}

/// Maps a signal from [inLow] .. [inHigh] onto [outLow] .. [outHigh],
/// linearly or along a curve ([exponent], [mode]).
///
/// In [ScaleMode.modern] the input is normalized to `n` and the output is
/// `outLow + (outHigh - outLow) * n^exponent`. The defaults map 0 .. 1 onto
/// 0 .. 1 in a straight line, passing the signal unchanged.
///
/// Not the music scale of `package:yse/yse.dart`: import this library with
/// the prefix `dsp` and this is `dsp.Scale`. Mirrors the engine's
/// `YSE::DSP::scale`.
final class Scale extends DspProcessor with _ScaleGenerated {
  /// A mapping of 0 .. 1 onto 0 .. 1.
  Scale() : super.adopt(bindings.dsp_scale_create(), 'yse_dsp_scale_create');

  /// One value, without a processor: [value] mapped as [mode] says.
  static double value(
    double value, {
    double inLow = 0,
    double inHigh = 1,
    double outLow = 0,
    double outHigh = 1,
    double exponent = 1,
    ScaleMode mode = ScaleMode.modern,
  }) => bindings.dsp_scale_value(
    value,
    inLow,
    inHigh,
    outLow,
    outHigh,
    exponent,
    mode.native,
  );
}

/// A trigonometric or hyperbolic [function] of every sample, in radians.
///
/// No NaN or infinity leaves the processor: input outside a function's
/// domain is clamped to its edge first.
///
/// Mirrors the engine's `YSE::DSP::trig`.
final class Trig extends DspProcessor with _TrigGenerated {
  /// A processor applying [function].
  Trig({TrigFunction function = TrigFunction.cos})
    : super.adopt(
        bindings.dsp_trig_create(function.native),
        'yse_dsp_trig_create',
      );

  /// One sample, without a processor: [function] of [input].
  static double value(TrigFunction function, double input) =>
      bindings.dsp_trig_value(function.native, input);
}

/// The two-argument arc-tangent per sample: the angle of the point (x, y)
/// in radians, -pi .. pi, `y` first as in `atan2`. The origin, and a NaN on
/// either side, gives 0.
///
/// Mirrors the engine's `YSE::DSP::arcTangent2`.
final class ArcTangent2 extends DspProcessor with _ArcTangent2Generated {
  /// An arc-tangent.
  ArcTangent2()
    : super.adopt(
        bindings.dsp_arc_tangent2_create(),
        'yse_dsp_arc_tangent2_create',
      );

  /// One sample, without a processor: the angle of ([x], [y]).
  static double value(double y, double x) =>
      bindings.dsp_arc_tangent2_value(y, x);
}

/// A linear amplitude to decibels full scale per sample,
/// `20 * log10(|amplitude|)`: 1 is 0 dB, 0.5 about -6 dB. Silence (and NaN)
/// gives [floor].
///
/// Mirrors the engine's `YSE::DSP::ampToDb`.
final class AmpToDb extends DspProcessor with _AmpToDbGenerated {
  /// An amplitude to decibel converter.
  AmpToDb()
    : super.adopt(bindings.dsp_amp_to_db_create(), 'yse_dsp_amp_to_db_create');

  /// The decibel value of silence, and the lowest one given: -999.
  static const double floor = -999;

  /// One sample, without a processor: [amplitude] in dBFS.
  static double value(double amplitude) =>
      bindings.dsp_amp_to_db_value(amplitude);
}

/// Decibels full scale to a linear amplitude per sample, `10^(db / 20)`:
/// 0 dB is 1. [AmpToDb.floor] or below (and NaN) gives 0.
///
/// Mirrors the engine's `YSE::DSP::dbToAmp`.
final class DbToAmp extends DspProcessor with _DbToAmpGenerated {
  /// A decibel to amplitude converter.
  DbToAmp()
    : super.adopt(bindings.dsp_db_to_amp_create(), 'yse_dsp_db_to_amp_create');

  /// One sample, without a processor: [db] as an amplitude.
  static double value(double db) => bindings.dsp_db_to_amp_value(db);
}

/// Milliseconds to samples per sample, at the live sample rate (read once
/// per 128 samples). A non-finite result is 0.
///
/// Mirrors the engine's `YSE::DSP::msToSamples`.
final class MsToSamples extends DspProcessor with _MsToSamplesGenerated {
  /// A milliseconds to samples converter.
  MsToSamples()
    : super.adopt(
        bindings.dsp_ms_to_samples_create(),
        'yse_dsp_ms_to_samples_create',
      );

  /// One value, without a processor: [ms] in samples at [sampleRate].
  static double value(double ms, double sampleRate) =>
      bindings.dsp_ms_to_samples_value(ms, sampleRate);
}

/// Samples to milliseconds per sample, at the live sample rate (read once
/// per 128 samples). A non-finite result is 0.
///
/// Mirrors the engine's `YSE::DSP::samplesToMs`.
final class SamplesToMs extends DspProcessor with _SamplesToMsGenerated {
  /// A samples to milliseconds converter.
  SamplesToMs()
    : super.adopt(
        bindings.dsp_samples_to_ms_create(),
        'yse_dsp_samples_to_ms_create',
      );

  /// One value, without a processor: [samples] in milliseconds at
  /// [sampleRate]; 0 for a rate of 0 or below.
  static double value(double samples, double sampleRate) =>
      bindings.dsp_samples_to_ms_value(samples, sampleRate);
}
