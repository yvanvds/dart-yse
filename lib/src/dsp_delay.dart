import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'dsp_processor.dart';
import 'enums.dart' show PitchQuality;
import 'library.dart';
import 'music.dart' show Scale;

part 'dsp_delay.g.dart';

// The delay lines and shifters (yse_dsp_delay.h, #122): a comb filter, a
// delay line with any number of taps, a sample-accurate delay, a pitch
// shifter, a pitch corrector with its tuning, and a frequency shifter. The
// plain accessors come from dsp_delay.g.dart (tool/gen_dsp_processors.dart);
// this file holds the constructors, the line and tap calls (one block of at
// most 128 samples each), the static helpers and the members with a shape
// of their own.
//
// Every line's memory is allocated by its constructor; no setter
// allocates. A longer line is a new processor.

/// Two floats for the per-sample calls with two outputs and the calls that
/// write one value, allocated once per isolate (and never freed: they are
/// as long-lived as the isolate). Only ever used inside one synchronous
/// call.
final Pointer<Float> _scratch = calloc<Float>(2);

/// A comb filter with a feedforward and a feedback path, each with its own
/// delay: flanging, Karplus-Strong strings, resonators.
///
/// Each sample is `y(n) = a x(n) + b x(n - F) + c y(n - B)`, with `a` the
/// [gain], `b` the [feedforward] gain, `c` the [feedback] gain, and `F` and
/// `B` the [feedforwardDelay] and [feedbackDelay] in samples. With `c` 0
/// it is a feedforward comb; with `b` 0 a feedback comb whose peaks ring at
/// multiples of `1 / B` and decay by `c` per echo. [setDelay] sets both
/// delays, as Max's `comb~`; [processTeeth] reads them apart, as `teeth~`.
///
/// The delays are in ms, follow the live sample rate and are read with
/// linear interpolation. Every delay and gain starts at 0, so a new comb
/// is silent until a gain is set. A setting that is not finite is ignored.
///
/// Mirrors the engine's `YSE::DSP::comb`.
final class Comb extends DspProcessor with _CombGenerated {
  /// A silent comb whose delays reach [maximumDelay] ms (clamped to 0 ..
  /// 60000; not finite: the default) at sample rates up to
  /// [highestSampleRate]. Allocates both delay lines.
  Comb({double maximumDelay = 10, int highestSampleRate = 192000})
    : super.adopt(
        bindings.dsp_comb_create(
          maximumDelay,
          checkUnsigned(highestSampleRate, 'highestSampleRate'),
        ),
        'yse_dsp_comb_create',
      );
}

/// A delay line one writer fills and any number of [DelayTap]s read, each
/// at its own delay: Max's `tapin~`.
///
/// Work one block at a time, of at most [blockSize] samples: per block,
/// [beginBlock], then [write] and the tap reads in any order, all of the
/// same length. A tap reads relative to where the line was at
/// [beginBlock], never closer than the block, so it gives the same output
/// whether it reads before or after the block's [write]: feeding a tap's
/// output back into the line is legal.
///
/// The memory is allocated by the constructor, for the longest delay at
/// the highest sample rate it supports, plus a block; at a lower rate the
/// line uses less of it. [isFrozen] loops what the line holds.
///
/// Mirrors the engine's `YSE::DSP::delayLine`.
final class DelayLine extends DspProcessor with _DelayLineGenerated {
  /// A silent line holding up to [maximumDelay] ms (below 0: 0) at sample
  /// rates up to [highestSampleRate]. Throws [YseException] for a delay
  /// that is not finite or a line too long to address.
  DelayLine({double maximumDelay = 100, int highestSampleRate = 192000})
    : super.adopt(
        bindings.dsp_delay_line_create(
          maximumDelay,
          checkUnsigned(highestSampleRate, 'highestSampleRate'),
        ),
        'yse_dsp_delay_line_create',
      );

  /// The most samples one [write] or tap call takes.
  static const int blockSize = 128;

  /// Records one block of [length] samples of [input] (by default all of
  /// it), or loops the line when [isFrozen]. Returns the number of samples
  /// taken. Throws [RangeError] when [length] is past [blockSize] or the
  /// block.
  int write(DspBlock input, {int? length}) {
    final n = _blockSpan(length, input);
    return bindings.dsp_delay_line_write(handle, input.pointer, n);
  }
}

/// The span of a line or tap call: [DspBlock.span], at most a
/// [DelayLine.blockSize].
int _blockSpan(int? length, DspBlock first) {
  final n = DspBlock.span(length, first);
  if (n > DelayLine.blockSize) {
    throw RangeError.range(n, 0, DelayLine.blockSize, 'length');
  }
  return n;
}

/// One reader of a [DelayLine] at a delay in ms: Max's `tapout~`. Any
/// number of taps read one line.
///
/// The shortest delay is one block (the call's length, as in MSP): a tap
/// never reads the block being written. The longest is the line's
/// [DelayLine.maximumDelay]. A delay outside the range is clamped to it.
/// A tap does not hold its line: every call names it, so either may be
/// disposed first.
///
/// Mirrors the engine's `YSE::DSP::delayTap`.
final class DelayTap extends DspProcessor with _DelayTapGenerated {
  /// A tap.
  DelayTap()
    : super.adopt(bindings.dsp_delay_tap_create(), 'yse_dsp_delay_tap_create');

  /// Reads one block of [line] at a fixed [delay] in ms, rounded to whole
  /// samples (a jump in the delay is heard as a jump), into [length]
  /// samples of [output] (by default all of it). Returns the number of
  /// samples written. Throws [RangeError] when [length] is past
  /// [DelayLine.blockSize] or the block.
  int process(
    DelayLine line,
    DspBlock output, {
    required double delay,
    int? length,
  }) {
    final n = _blockSpan(length, output);
    return bindings.dsp_delay_tap_process(
      handle,
      line.handle,
      delay,
      output.pointer,
      n,
    );
  }

  /// Reads one block of [line] with the delay in ms read per sample from
  /// [delay], with cubic interpolation, so a moving delay bends the pitch
  /// smoothly (a chorus, a flanger); the shortest delay is two samples more
  /// than the block. Writes [length] samples of [output] (by default all of
  /// it); [delay] must hold as many. Returns the number of samples written.
  /// Throws [RangeError] when [length] is past [DelayLine.blockSize] or a
  /// block.
  int processSignal(
    DelayLine line,
    DspBlock output, {
    required DspBlock delay,
    int? length,
  }) {
    final n = _blockSpan(length, output);
    DspBlock.check(n, delay, 'delay');
    return bindings.dsp_delay_tap_process_signal(
      handle,
      line.handle,
      delay.pointer,
      output.pointer,
      n,
    );
  }
}

/// A delay counted in samples, from none at all (the input passes
/// unchanged) up to the memory: alignment, short delays, Karplus-Strong.
/// Max's `delay~`.
///
/// Each sample is written before it is read, so nothing can feed the
/// output back into the input within a block; use a [Comb] or a
/// [DelayLine] for feedback. [delay] sets the delay in samples (it does
/// not follow the sample rate), [setDelayMs] in ms (it does). With a
/// [ramp] a new delay crossfades from the old one instead of jumping.
///
/// Mirrors the engine's `YSE::DSP::sampleDelay`.
final class SampleDelay extends DspProcessor with _SampleDelayGenerated {
  /// A silent delay holding up to [memory] samples (clamped to 11520000, a
  /// minute at 192 kHz). Allocates the line; the delay and the ramp start
  /// at 0.
  SampleDelay({int memory = 512})
    : super.adopt(
        bindings.dsp_sample_delay_create(checkUnsigned(memory, 'memory')),
        'yse_dsp_sample_delay_create',
      );
}

/// Shifts the pitch of a signal by a [ratio] or in [cents], in real time,
/// keeping its duration. MSP's `pitchshift~`.
///
/// [quality] picks the algorithm: a granular dual delay line
/// ([PitchQuality.basic], [PitchQuality.good]) for low latency, or a phase
/// vocoder ([PitchQuality.better], [PitchQuality.best]) for a steadier
/// tone at more latency. [latency] says how late the output is. Formants
/// move with the pitch: a voice shifted up sounds smaller.
///
/// Mirrors the engine's `YSE::DSP::pitchShifter`.
final class PitchShifter extends DspProcessor with _PitchShifterGenerated {
  /// A shifter at ratio 1 in [quality]. Allocates every engine it may use.
  PitchShifter({PitchQuality quality = PitchQuality.basic})
    : super.adopt(
        bindings.dsp_pitch_shifter_create(quality.native),
        'yse_dsp_pitch_shifter_create',
      );

  /// The lowest [ratio]: two octaves down.
  static const double minimumRatio = 0.25;

  /// The highest [ratio]: two octaves up.
  static const double maximumRatio = 4;

  /// The ratio [cents] make, `2^(cents / 1200)`, held to [minimumRatio] ..
  /// [maximumRatio]; 1 for a value that is not finite.
  static double centsToRatio(double cents) =>
      bindings.dsp_pitch_shifter_cents_to_ratio(cents);
}

/// The notes a [Retune] corrects toward: a scale of degrees in cents above
/// a base note, repeated every octave, of which any subset is enabled.
///
/// Degree 0 is the [base] note itself; [setNotes] sets the others, as a
/// Scala note list does. The base note is [base] semitones above C, in
/// equal temperament from the A at [standardPitch]. Only an enabled degree
/// ([enable], [enabledMask], [midiNote]) is a target. A new tuning is the
/// chromatic scale on C, every note enabled, A at 440 Hz.
///
/// A tuning processes no samples: set it up, then copy it into a retune
/// with [Retune.setTuning].
///
/// Mirrors the engine's `YSE::DSP::tuning`.
final class Tuning extends DspProcessor with _TuningGenerated {
  /// The chromatic scale on C, every note enabled, A at 440 Hz.
  Tuning() : super.adopt(bindings.dsp_tuning_create(), 'yse_dsp_tuning_create');

  /// The most degrees a tuning has, degree 0 included.
  static const int maxNotes = 64;

  /// [ratio] in cents, `1200 log2(ratio)` (a ratio such as 9/8 as a Scala
  /// degree); 0 for a ratio that is not a finite number above 0.
  static double ratioToCents(double ratio) =>
      bindings.dsp_tuning_ratio_to_cents(ratio);

  /// Sets the pitch classes of a music [Scale] (`package:yse/yse.dart`,
  /// not `dsp.Scale`) as the degrees: base C, each of the scale's classes
  /// a degree above it, all of them enabled, and C (degree 0) enabled only
  /// when the scale has it. The standard pitch stays. Throws [StateError]
  /// for a disposed scale.
  void setScale(Scale scale) {
    final h = scale.handle;
    if (h.address == 0) {
      throw StateError('Scale was used after dispose()');
    }
    bindings.dsp_tuning_set_scale(handle, h);
  }

  /// The enabled pitch nearest [cents], both in cents from the standard
  /// pitch, at any octave (the lower on a tie); null when no degree is
  /// enabled or [cents] is not finite.
  double? nearest(double cents) {
    final found = bindings.dsp_tuning_nearest(handle, cents, _scratch);
    return found == 0 ? null : _scratch[0];
  }
}

/// Detects the pitch of a monophonic signal and shifts it toward the
/// nearest enabled note of a [Tuning], or toward a pitch given per sample
/// ([processLock]): autotune. MSP's `retune~`.
///
/// A pitch tracker analyses the input every [period] samples
/// ([frequency]); the deviation from the nearest note beyond [threshold]
/// cents is corrected by [amount] percent ([correction]), followed through
/// a [slur] glide, by a pitch shifter in [quality]. Sibilant input
/// ([sibilance] above [bypass]) passes uncorrected.
///
/// Mirrors the engine's `YSE::DSP::retune`.
final class Retune extends DspProcessor with _RetuneGenerated {
  /// A corrector shifting in [quality], its tuning a new [Tuning]'s (the
  /// chromatic scale on C). Allocates every engine it may use.
  Retune({PitchQuality quality = PitchQuality.basic})
    : super.adopt(
        bindings.dsp_retune_create(quality.native),
        'yse_dsp_retune_create',
      );

  /// Copies [tuning] in as the notes to correct toward. A plain copy of a
  /// few hundred bytes, so it may run between blocks; later changes to
  /// [tuning] need another call.
  void setTuning(Tuning tuning) =>
      bindings.dsp_retune_set_tuning(handle, tuning.handle);

  /// Copies the notes corrected toward into [into], or into a new [Tuning]
  /// (which you dispose), and returns it.
  Tuning copyTuning({Tuning? into}) {
    final tuning = into ?? Tuning();
    bindings.dsp_retune_get_tuning(handle, tuning.handle);
    return tuning;
  }
}

/// A single-sideband frequency shifter: moves every frequency of a signal
/// up or down by the same number of Hz ([shift]). Max's `freqshift~`.
///
/// Unlike a pitch shift, harmonics no longer sit at whole multiples of the
/// fundamental: small shifts give a slow beating or phasing, larger ones
/// inharmonic, metallic sounds. Each call gives both sidebands: `up`, the
/// input shifted up, and `down`, shifted down.
///
/// Mirrors the engine's `YSE::DSP::frequencyShifter`.
final class FrequencyShifter extends DspProcessor
    with _FrequencyShifterGenerated {
  /// A shifter at 0 Hz, which passes the input (through allpasses) to both
  /// outputs.
  FrequencyShifter()
    : super.adopt(
        bindings.dsp_frequency_shifter_create(),
        'yse_dsp_frequency_shifter_create',
      );

  /// Runs one sample, [input], through the shifter and returns both
  /// outputs.
  ({double up, double down}) processSample(double input) {
    final out = _scratch;
    bindings.dsp_frequency_shifter_process_sample(handle, input, out, out + 1);
    return (up: out[0], down: out[1]);
  }
}
