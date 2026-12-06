import 'dart:ffi';

import 'dsp_phasor_toolkit.dart';
import 'dsp_processor.dart';
import 'dsp_sample_buffer.dart';
import 'exception.dart';
import 'library.dart';

part 'dsp_oscillators.g.dart';

// The oscillators, noise and phase shapers (yse_dsp_oscillators.h, #120).
// The plain accessors come from dsp_oscillators.g.dart
// (tool/gen_dsp_processors.dart); this file holds the constructors and the
// members with a shape of their own.

/// A phase ramp: a sawtooth rising from 0 towards 1 at a given frequency in
/// Hz, then wrapping back to 0.
///
/// The phase source behind wavetable reads ([Cycle]), phase shapers
/// ([Kink], [TriangleShape], [TrapezoidShape]), the phasor toolkit and
/// sequencers. The output is the phase itself, not a bipolar audio saw, and
/// it is not band-limited; for an antialiased sawtooth use [BlSaw]. A
/// negative frequency runs the ramp down.
///
/// Mirrors the engine's `YSE::DSP::phasor`.
final class Phasor extends DspProcessor with _PhasorGenerated {
  /// A phase ramp at phase 0.
  Phasor() : super.adopt(bindings.dsp_phasor_create(), 'yse_dsp_phasor_create');

  /// Produces one block following a beat clock: one cycle every
  /// [periodBeats] beats of [span], a [BeatSpan] read for this block.
  ///
  /// Unlocked (the default) the ramp keeps its own phase and takes its speed
  /// from the clock; with [lock] the phase is the clock's beat over
  /// [periodBeats] plus [offset], wrapped. A period that is not above 0, or
  /// a span without a reading, holds the ramp.
  ///
  /// The block is the span's length ([BeatSpan.length], at most 128; 128
  /// for a span never read): it writes that many samples into [output] and
  /// returns the count, or writes nothing and returns 0 when [output] holds
  /// fewer. One span is one block, so read the span again before each call.
  int processSpan(
    BeatSpan span,
    DspBlock output, {
    required double periodBeats,
    bool lock = false,
    double offset = 0,
  }) => bindings.dsp_phasor_process_span(
    handle,
    span.handle,
    periodBeats,
    lock ? 1 : 0,
    offset,
    output.pointer,
    output.length,
  );
}

/// A wavetable oscillator: reads one cycle of a waveform over and over at a
/// given frequency, with linear interpolation, and adds a phase input to
/// the running phase for phase modulation.
///
/// The default waveform is a cosine from a built-in table of 16384 points,
/// so at phase 0 the output is 1. [setTable] swaps in any other
/// single-cycle waveform; [cosine] goes back.
///
/// Mirrors the engine's `YSE::DSP::cycle`.
final class Cycle extends DspProcessor with _CycleGenerated {
  /// A cosine oscillator at phase 0.
  Cycle() : super.adopt(bindings.dsp_cycle_create(), 'yse_dsp_cycle_create');

  /// The block [setTable] reads, kept reachable while the oscillator may
  /// read it.
  DspBlock? _table;

  /// Reads the first [length] samples of [table] (by default all of it) as
  /// the waveform from the next block on.
  ///
  /// The samples are not copied: the oscillator reads [table] itself, so a
  /// change to its samples is heard from the next block. The oscillator
  /// keeps the block alive until the next [setTable], or until it is
  /// disposed. A length of 0 is an empty table, which outputs silence.
  void setTable(DspBlock table, {int? length}) {
    final n = DspBlock.span(length, table);
    bindings.dsp_cycle_set_table(handle, table.pointer, n);
    _table = table;
  }

  /// The block passed to the last [setTable], or null.
  DspBlock? get table => _table;

  /// Reads channel 0 of [buffer] as the waveform, from frame [offset] for
  /// [size] frames (0, the default: 512; negative: to the end of the
  /// buffer; cut short at the end). An empty buffer, or an offset past its
  /// end, is silence.
  ///
  /// The buffer is read afresh every 128-sample block, so an edit or a
  /// reload is heard from the next block. The oscillator takes a share of
  /// the buffer of its own: the buffer lives on after every [SampleBuffer]
  /// handle on it is disposed. [setTable] and [cosine] switch to another
  /// table but keep the binding until the next [setBuffer]; null lets go
  /// of it (and goes back to the cosine when the buffer was the table in
  /// use). Allocates and locks: call it off a real-time loop.
  void setBuffer(SampleBuffer? buffer, {int offset = 0, int size = 0}) {
    RangeError.checkValueInInterval(size, -0x80000000, 0x7FFFFFFF, 'size');
    checkStatus(
      bindings.dsp_cycle_set_buffer(
        handle,
        buffer?.handle ?? nullptr,
        checkUnsigned(offset, 'offset'),
        size,
      ),
      bindings,
    );
    keepAlive(buffer);
  }
}

/// An antialiased sawtooth, rising from -1 to 1 once per cycle: the bright
/// waveform of subtractive synthesis. The jump is smoothed with polyBLEP,
/// so high pitches do not alias.
///
/// The sync calls reset the phase whenever a sync signal rises across
/// [syncThreshold] (hard sync). Mirrors the engine's `YSE::DSP::blSaw`.
final class BlSaw extends DspProcessor with _BlSawGenerated {
  /// A sawtooth at phase 0.
  BlSaw() : super.adopt(bindings.dsp_bl_saw_create(), 'yse_dsp_bl_saw_create');
}

/// An antialiased pulse wave between -1 and 1 with a variable width:
/// a square wave at width 0.5, thinner pulses towards 0 or 1, and
/// pulse-width modulation when the width is swept. The width is wrapped
/// into 0 .. 1; at 0 the output is a constant -1.
///
/// Mirrors the engine's `YSE::DSP::blRect`.
final class BlRect extends DspProcessor with _BlRectGenerated {
  /// A square wave at phase 0.
  BlRect()
    : super.adopt(bindings.dsp_bl_rect_create(), 'yse_dsp_bl_rect_create');
}

/// An antialiased triangle between -1 and 1 with a variable duty cycle: a
/// symmetric triangle at 0.5, skewed towards a falling or a rising sawtooth
/// towards 0.05 or 0.95 (the duty is held within that range).
///
/// Mirrors the engine's `YSE::DSP::blTri`.
final class BlTri extends DspProcessor with _BlTriGenerated {
  /// A triangle at phase 0.
  BlTri() : super.adopt(bindings.dsp_bl_tri_create(), 'yse_dsp_bl_tri_create');
}

/// Pink noise: random samples with equal energy in every octave, falling by
/// 3 dB per octave. Sounds like wind or rain; the usual test signal for a
/// room or a speaker.
///
/// A new generator starts from the same seed, so two renders are the same;
/// [seed] restarts the sequence. Mirrors the engine's `YSE::DSP::pinkNoise`.
final class PinkNoise extends DspProcessor with _PinkNoiseGenerated {
  /// A pink noise generator at the default seed.
  PinkNoise()
    : super.adopt(
        bindings.dsp_pink_noise_create(),
        'yse_dsp_pink_noise_create',
      );
}

/// A band-limited random signal: a new random value in -1 .. 1 every
/// `1 / frequency` seconds, with straight lines in between. Slow random
/// modulation: vibrato drift, a wandering cutoff or pan.
///
/// A new generator starts from the same seed, so two renders are the same;
/// [seed] restarts the sequence. Mirrors the engine's
/// `YSE::DSP::bandLimitedRandom`.
final class BandLimitedRandom extends DspProcessor
    with _BandLimitedRandomGenerated {
  /// A band-limited random generator at the default seed.
  BandLimitedRandom()
    : super.adopt(
        bindings.dsp_band_limited_random_create(),
        'yse_dsp_band_limited_random_create',
      );
}

/// An impulse generator: a single-sample impulse, or a short stored
/// waveform ([setWaveform]), each time it is triggered, and silence
/// otherwise. An excitation for filters and resonators.
///
/// Mirrors the engine's `YSE::DSP::click`.
final class Click extends DspProcessor with _ClickGenerated {
  /// A unit-impulse generator.
  Click() : super.adopt(bindings.dsp_click_create(), 'yse_dsp_click_create');
}

/// A rectangular pulse train between 0 and 1 with its period in
/// milliseconds: clocks, gates and rhythmic modulation. Each period is one
/// cycle; the output is 1 for the first [width] of it, counted from the
/// [phase] offset.
///
/// Mirrors the engine's `YSE::DSP::pulseTrain`.
final class PulseTrain extends DspProcessor with _PulseTrainGenerated {
  /// A pulse train of one pulse per second, half on.
  PulseTrain()
    : super.adopt(
        bindings.dsp_pulse_train_create(),
        'yse_dsp_pulse_train_create',
      );
}

/// Phase distortion: bends a 0 .. 1 ramp (a [Phasor] output) so it reaches
/// 0.5 sooner or later than the input, the core of Casio-CZ-style synthesis
/// when the bent phase reads a cosine.
///
/// For a phase `x` and a slope `s`, the output is `x * s` up to the knee
/// where it reaches 0.5, then a second line to 1 at `x = 1`. A slope of 1
/// leaves the ramp unchanged. Mirrors the engine's `YSE::DSP::kink`.
final class Kink extends DspProcessor with _KinkGenerated {
  /// A phase bender.
  Kink() : super.adopt(bindings.dsp_kink_create(), 'yse_dsp_kink_create');

  /// One sample of the shape, without a processor: [phase] bent by [slope].
  static double value(double phase, double slope) =>
      bindings.dsp_kink_value(phase, slope);
}

/// A bank of table-lookup oscillators summed into one signal: additive
/// synthesis, and resynthesis from analysis data.
///
/// Each oscillator has a frequency in Hz, a magnitude (its amplitude) and a
/// running phase; the output is the sum of every running oscillator's
/// `magnitude * table(phase)`. The table is a sine until [setTable] gives
/// another. A new frequency or magnitude ramps over [frequencySmoothing] or
/// [magnitudeSmoothing] samples.
///
/// Mirrors the engine's `YSE::DSP::oscillatorBank`.
final class OscillatorBank extends DspProcessor with _OscillatorBankGenerated {
  /// A bank of [capacity] oscillators, all at frequency 0 and magnitude 0,
  /// reading a table of [tableSize] points (rounded to a power of two in
  /// 2 .. 65536), between points when [interpolating].
  OscillatorBank({
    int capacity = 64,
    bool interpolating = false,
    int tableSize = 4096,
  }) : super.adopt(
         bindings.dsp_oscillator_bank_create(
           checkUnsigned(capacity, 'capacity'),
           interpolating ? 1 : 0,
           checkUnsigned(tableSize, 'tableSize'),
         ),
         'yse_dsp_oscillator_bank_create',
       );

  /// Sets oscillators 0, 1, ... from [pairs], a frequency (Hz) and a
  /// magnitude per oscillator; every other oscillator ramps to magnitude 0.
  /// A trailing odd value is ignored.
  void setPairs(List<double> pairs) {
    withFloats(
      pairs,
      (p) =>
          bindings.dsp_oscillator_bank_set_pairs(handle, p, pairs.length ~/ 2),
    );
  }
}

/// A triangle with a movable peak, read by a 0 .. 1 phase (a [Phasor]
/// output): LFO shapes and envelopes.
///
/// For a phase `x` and a peak position `p` it rises in a line from [lo] at
/// `x = 0` to [hi] at `x = p`, then falls back to [lo] at `x = 1`. A peak of
/// 0 is a falling sawtooth, 1 a rising one. Mirrors the engine's
/// `YSE::DSP::triangleShape`.
final class TriangleShape extends DspProcessor with _TriangleShapeGenerated {
  /// A triangle shaper with the range -1 .. 1.
  TriangleShape()
    : super.adopt(
        bindings.dsp_triangle_shape_create(),
        'yse_dsp_triangle_shape_create',
      );

  /// One sample of the shape, without a processor: the triangle at [phase]
  /// with its peak at [peak], scaled into [lo] .. [hi].
  static double value(
    double phase,
    double peak, {
    double lo = -1,
    double hi = 1,
  }) => bindings.dsp_triangle_shape_value(phase, peak, lo, hi);
}

/// A trapezoid read by a 0 .. 1 phase (a [Phasor] output): it rises from
/// [lo] to [hi] until the ramp-up point, holds [hi] until the ramp-down
/// point, then falls back to [lo]. The defaults 0.1 and 0.9 give a
/// trapezoid, 0.5 and 0.5 a triangle.
///
/// Mirrors the engine's `YSE::DSP::trapezoidShape`.
final class TrapezoidShape extends DspProcessor with _TrapezoidShapeGenerated {
  /// A trapezoid shaper with the range 0 .. 1, wrapping its phase.
  TrapezoidShape()
    : super.adopt(
        bindings.dsp_trapezoid_shape_create(),
        'yse_dsp_trapezoid_shape_create',
      );

  /// One sample of the shape, without a processor: the trapezoid at [phase]
  /// with its ramp-up point at [up] and its ramp-down point at [down],
  /// scaled into [lo] .. [hi], the phase wrapped into 0 .. 1 when [wrap]
  /// and clipped otherwise.
  static double value(
    double phase, {
    double up = 0.1,
    double down = 0.9,
    double lo = 0,
    double hi = 1,
    bool wrap = true,
  }) =>
      bindings.dsp_trapezoid_shape_value(phase, up, down, lo, hi, wrap ? 1 : 0);
}

/// A signal that counts samples: up by 1 at every sample from [minimum],
/// looping below [limit]. For indexing into buffers and sample-accurate
/// timers.
///
/// Mirrors the engine's `YSE::DSP::sampleCounter`.
final class SampleCounter extends DspProcessor with _SampleCounterGenerated {
  /// A counter, stopped.
  SampleCounter()
    : super.adopt(
        bindings.dsp_sample_counter_create(),
        'yse_dsp_sample_counter_create',
      );
}
