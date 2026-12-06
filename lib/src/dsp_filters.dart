import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_filters.g.dart';

// The filter and smoothing processors (yse_dsp_filters.h, #113). The plain
// accessors come from dsp_filters.g.dart (tool/gen_dsp_processors.dart);
// this file holds the constructors and the members with a shape of their
// own.

/// A single-pole lowpass, 6 dB per octave: gentle smoothing and tone
/// control.
///
/// Mirrors the engine's `YSE::DSP::onePole`.
final class OnePole extends DspProcessor with _OnePoleGenerated {
  /// A one-pole lowpass.
  OnePole()
    : super.adopt(bindings.dsp_one_pole_create(), 'yse_dsp_one_pole_create');
}

/// A two-pole resonant lowpass, 12 dB per octave, with a cutoff in Hz and a
/// resonance from 0 (no peak) to 1: the classic synth filter. Its gain at
/// 0 Hz is exactly 1.
///
/// Mirrors the engine's `YSE::DSP::lores`.
final class Lores extends DspProcessor with _LoresGenerated {
  /// A resonant lowpass.
  Lores() : super.adopt(bindings.dsp_lores_create(), 'yse_dsp_lores_create');
}

/// A constant-gain resonant bandpass with a gain, a center frequency in Hz
/// and a Q: formants, modal synthesis, resonators. The gain at the center
/// frequency is exactly [gain], whatever the frequency and the Q. A new
/// reson's [frequency] is 0, which passes nothing: set it first.
///
/// Mirrors the engine's `YSE::DSP::reson`.
final class Reson extends DspProcessor with _ResonGenerated {
  /// A resonant bandpass.
  Reson() : super.adopt(bindings.dsp_reson_create(), 'yse_dsp_reson_create');
}

/// A two-pole state-variable filter that produces a lowpass, a highpass, a
/// bandpass and a notch output at once, from one center frequency and one
/// resonance.
///
/// Mirrors the engine's `YSE::DSP::stateVariableFilter`.
final class StateVariableFilter extends DspProcessor
    with _StateVariableFilterGenerated {
  /// A state-variable filter.
  StateVariableFilter()
    : super.adopt(bindings.dsp_svf_create(), 'yse_dsp_svf_create');

  /// Runs one sample, [input], through the filter and returns all four
  /// outputs.
  ({double lowpass, double highpass, double bandpass, double notch})
  processSample(double input) {
    final out = _scratch;
    bindings.dsp_svf_process_sample(
      handle,
      input,
      out,
      out + 1,
      out + 2,
      out + 3,
    );
    return (lowpass: out[0], highpass: out[1], bandpass: out[2], notch: out[3]);
  }
}

/// Four floats for the per-sample calls with several outputs, allocated once
/// per isolate (and never freed: they are as long-lived as the isolate).
/// Only ever used inside one synchronous call.
final Pointer<Float> _scratch = calloc<Float>(4);

/// A Schroeder allpass: a delay line with a feedforward and a feedback path
/// of opposite gain, for reverb diffusers and phase smearing. Every
/// frequency passes at gain 1; only the phase changes.
///
/// Mirrors the engine's `YSE::DSP::allpass`.
final class Allpass extends DspProcessor with _AllpassGenerated {
  /// An allpass whose delay can reach [maximumDelay] milliseconds (clamped
  /// to 0 .. 60000), with memory for sample rates up to
  /// [highestSampleRate] (0 means 192000). Both are fixed here, so the
  /// filter allocates nothing afterwards.
  Allpass({double maximumDelay = 10, int highestSampleRate = 0})
    : super.adopt(
        bindings.dsp_allpass_create(
          maximumDelay,
          checkUnsigned(highestSampleRate, 'highestSampleRate'),
        ),
        'yse_dsp_allpass_create',
      );
}

/// A second-order allpass with a center frequency in Hz and a Q: phaser
/// stages and phase distortion. The phase turns from 0 at 0 Hz through
/// -180 degrees at the center frequency to -360 degrees at half the sample
/// rate.
///
/// Mirrors the engine's `YSE::DSP::phaseShift`.
final class PhaseShift extends DspProcessor with _PhaseShiftGenerated {
  /// A second-order allpass at 1000 Hz, Q 1.
  PhaseShift()
    : super.adopt(
        bindings.dsp_phase_shift_create(),
        'yse_dsp_phase_shift_create',
      );
}

/// A cascade of biquad sections in series: the higher-order filters a
/// [FilterDesign], [FilterBands] or [ZPlane] produces.
///
/// Each section computes
/// `y(n) = a0 x(n) + a1 x(n-1) + a2 x(n-2) - b1 y(n-1) - b2 y(n-2)`
/// (the feedback coefficients are subtracted), and feeds the next. A new
/// cascade has no sections in use and passes its input unchanged until
/// [setCoefficients] is called.
///
/// Mirrors the engine's `YSE::DSP::biquadCascade`.
final class BiquadCascade extends DspProcessor with _BiquadCascadeGenerated {
  /// A cascade with room for [capacity] sections (clamped to 1 .. 64).
  BiquadCascade({int capacity = 16})
    : super.adopt(
        bindings.dsp_biquad_cascade_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_biquad_cascade_create',
      );

  /// Sets the sections from [values] in sets of five (a0 a1 a2 b1 b2 per
  /// section): `values.length ~/ 5` sections are used, at most [capacity].
  /// Fewer than five values change nothing.
  void setCoefficients(List<double> values) {
    withFloats(
      values,
      (p) => bindings.dsp_biquad_cascade_set_coefficients(
        handle,
        p,
        values.length,
      ),
    );
  }

  /// The five target coefficients (a0 a1 a2 b1 b2) of [section]; all 0 for
  /// a section not in use.
  Float32List coefficients(int section) => readFive(
    (out) => bindings.dsp_biquad_cascade_get_coefficients(
      handle,
      checkUnsigned(section, 'section'),
      out,
    ),
  )!;
}

/// A third-order crossover: splits a signal into a lowpass and a highpass
/// band at one cutoff, 18 dB per octave each, that add back up to a flat
/// response.
///
/// Mirrors the engine's `YSE::DSP::crossover`.
final class Crossover extends DspProcessor with _CrossoverGenerated {
  /// A crossover.
  Crossover()
    : super.adopt(bindings.dsp_crossover_create(), 'yse_dsp_crossover_create');

  /// Runs one sample, [input], through the crossover and returns both bands.
  ({double lowpass, double highpass}) processSample(double input) {
    final out = _scratch;
    bindings.dsp_crossover_process_sample(handle, input, out, out + 1);
    return (lowpass: out[0], highpass: out[1]);
  }
}

/// A bank of bandpass filters in parallel: one input feeds every filter,
/// and each has its own center frequency, Q, gain and output. For
/// vocoders, spectral shaping and resonator banks.
///
/// A new bank's filters are spaced in octaves from 100 Hz (100, 200,
/// 400 Hz, ...). A filter index past the bank is ignored by the setters and
/// reads the last filter in the getters.
///
/// Mirrors the engine's `YSE::DSP::filterBank`.
final class FilterBank extends DspProcessor with _FilterBankGenerated {
  /// A bank of [filters] filters (clamped to 1 .. 128).
  factory FilterBank({int filters = 4}) => FilterBank._(
    bindings.dsp_filter_bank_create(checkUnsigned(filters, 'filters')),
  );

  FilterBank._(Pointer<YseDspProcessor> handle)
    : super.adopt(handle, 'yse_dsp_filter_bank_create') {
    _outputs = calloc<Pointer<Float>>(size);
    _outputsFinalizer.attach(this, _outputs.cast(), detach: this);
  }

  static final _outputsFinalizer = NativeFinalizer(calloc.nativeFree);

  /// The native array of output addresses [process] passes; [size] entries.
  late final Pointer<Pointer<Float>> _outputs;

  /// The five coefficients (a0 a1 a2 b1 b2) of filter [index] at the live
  /// sample rate.
  Float32List coefficients(int index) => readFive(
    (out) => bindings.dsp_filter_bank_get_coefficients(
      handle,
      checkUnsigned(index, 'index'),
      out,
    ),
  )!;

  /// Runs [length] samples of [input] (by default all of it) through every
  /// filter. `outputs[i]` receives filter `i`; a null entry, and entries
  /// past the bank's [size], are skipped, and fewer entries than filters
  /// run the rest without reading them. Every block must hold at least
  /// [length] samples. Returns the number of samples written.
  int process(DspBlock input, List<DspBlock?> outputs, {int? length}) {
    final n = DspBlock.span(length, input);
    final count = outputs.length < size ? outputs.length : size;
    final table = _outputs;
    for (var i = 0; i < count; i++) {
      table[i] = DspBlock.optional(n, outputs[i], 'outputs[$i]');
    }
    final written = bindings.dsp_filter_bank_process(
      handle,
      input.pointer,
      table,
      count,
      n,
    );
    // The table holds raw addresses: keep the blocks reachable until the
    // native call has returned.
    keepAlive(outputs);
    return written;
  }

  @override
  void dispose() {
    if (!isDisposed) {
      _outputsFinalizer.detach(this);
      calloc.free(_outputs);
    }
    super.dispose();
  }
}

/// Signal-rate biquad coefficients: a generator with no audio input that
/// writes the five coefficients (a0 a1 a2 b1 b2) of its design as five
/// signals, for a biquad you run yourself. Also computes one design on
/// demand ([compute]).
///
/// Starts as a lowpass at 1000 Hz, gain 1. Mirrors the engine's
/// `YSE::DSP::filterCoefficients`.
final class FilterCoefficients extends DspProcessor
    with _FilterCoefficientsGenerated {
  /// A coefficient generator.
  FilterCoefficients()
    : super.adopt(
        bindings.dsp_filter_coefficients_create(),
        'yse_dsp_filter_coefficients_create',
      );

  /// The five coefficients (a0 a1 a2 b1 b2) for the current settings at the
  /// live sample rate.
  Float32List get coefficients => readFive(
    (out) => bindings.dsp_filter_coefficients_get_coefficients(handle, out),
  )!;

  /// The five coefficients (a0 a1 a2 b1 b2) of [type] at [frequency] Hz,
  /// linear [gain] and [q], at [sampleRate]. No processor needed. A
  /// setting that is not finite, or a sample rate not above 0, gives all 0.
  static Float32List compute(
    FilterType type, {
    required double frequency,
    double gain = 1,
    required double q,
    required double sampleRate,
  }) => readFive(
    (out) => bindings.dsp_filter_coefficients_compute(
      type.native,
      frequency,
      gain,
      q,
      sampleRate,
      out,
    ),
  )!;

  /// As [compute], with the matched "imitation analog" design for
  /// [FilterType.bandpass], [FilterType.gainBandpass] and
  /// [FilterType.peakNotch]; the other types are [compute]'s.
  static Float32List computeMatched(
    FilterType type, {
    required double frequency,
    double gain = 1,
    required double q,
    required double sampleRate,
  }) => readFive(
    (out) => bindings.dsp_filter_coefficients_compute_matched(
      type.native,
      frequency,
      gain,
      q,
      sampleRate,
      out,
    ),
  )!;
}

/// A logarithmic slide: the output moves towards the input by a fraction of
/// the distance each sample, with separate amounts up and down. Envelope
/// following and portamento.
///
/// Mirrors the engine's `YSE::DSP::slide`.
final class Slide extends DspProcessor with _SlideGenerated {
  /// A slide.
  Slide() : super.adopt(bindings.dsp_slide_create(), 'yse_dsp_slide_create');
}

/// Linear smoothing: the output ramps to each new input value over a set
/// number of samples, with separate lengths up and down.
///
/// Mirrors the engine's `YSE::DSP::rampSmooth`.
final class RampSmooth extends DspProcessor with _RampSmoothGenerated {
  /// A linear smoother.
  RampSmooth()
    : super.adopt(
        bindings.dsp_ramp_smooth_create(),
        'yse_dsp_ramp_smooth_create',
      );
}

/// Limits how fast a signal may change: the output follows the input, but
/// moves by at most [maximum] and at least [minimum] per sample.
///
/// Mirrors the engine's `YSE::DSP::slewLimiter`.
final class SlewLimiter extends DspProcessor with _SlewLimiterGenerated {
  /// A slew limiter.
  SlewLimiter()
    : super.adopt(
        bindings.dsp_slew_limiter_create(),
        'yse_dsp_slew_limiter_create',
      );
}
