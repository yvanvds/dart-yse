import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_phasor_toolkit.g.dart';

// The phasor toolkit and clock followers (yse_dsp_phasor_toolkit.h, #120).
// Most of them read a 0..1 ramp (a Phasor's output) and derive rhythm from
// it. The plain accessors come from dsp_phasor_toolkit.g.dart
// (tool/gen_dsp_processors.dart); this file holds the constructors and the
// members with a shape of their own.

/// Four floats for the per-sample calls with more than one output,
/// allocated once per isolate (and never freed: they are as long-lived as
/// the isolate). Only ever used inside one synchronous call.
final Pointer<Float> _scratch = calloc<Float>(4);

/// Time-scales a 0 .. 1 ramp (a `Phasor` output): a faster or slower ramp
/// that stays in phase with it. The output runs at the input's speed
/// divided by [multiplier]: 0.25 gives four output ramps per input ramp.
///
/// Mirrors the engine's `YSE::DSP::phasorRate`.
final class PhasorRate extends DspProcessor with _PhasorRateGenerated {
  /// A rate scaler with multiplier 1.
  PhasorRate()
    : super.adopt(
        bindings.dsp_phasor_rate_create(),
        'yse_dsp_phasor_rate_create',
      );
}

/// Splits each cycle of a 0 .. 1 ramp (a `Phasor` output) into a whole
/// number ([div]) of shorter ramps: tuplets and ratchets. A duration
/// pattern ([setPattern]) and a probability pattern ([setProb]) vary the
/// steps.
///
/// Mirrors the engine's `YSE::DSP::phasorSubdiv`.
final class PhasorSubdiv extends DspProcessor with _PhasorSubdivGenerated {
  /// A subdivider with [div] 1.
  PhasorSubdiv()
    : super.adopt(
        bindings.dsp_phasor_subdiv_create(),
        'yse_dsp_phasor_subdiv_create',
      );

  /// Sets the duration pattern: each step's length in subdivision units, at
  /// most 64 steps. An empty list clears it.
  void setPattern(List<int> steps) {
    using((arena) {
      final p = arena<Int>(steps.isEmpty ? 1 : steps.length);
      for (var i = 0; i < steps.length; i++) {
        p[i] = steps[i];
      }
      bindings.dsp_phasor_subdiv_set_pattern(handle, p, steps.length);
    });
  }

  /// Runs one sample of [phase] and returns the output and the number of
  /// the step playing (-1 for a silent step in [SubdivSilent.minusOne]).
  ({double output, double index}) processSample(double phase) {
    final out = bindings.dsp_phasor_subdiv_process_sample(
      handle,
      phase,
      _scratch,
    );
    return (output: out, index: _scratch[0]);
  }
}

/// A fresh 0 .. 1 ramp for each step of a stepped function: per-step
/// envelopes in a sequence. Driven by an input ramp ([process]) or free
/// running in milliseconds ([processFree]).
///
/// Mirrors the engine's `YSE::DSP::phasorStepDiv`.
final class PhasorStepDiv extends DspProcessor with _PhasorStepDivGenerated {
  /// A step divider with no pattern.
  PhasorStepDiv()
    : super.adopt(
        bindings.dsp_phasor_step_div_create(),
        'yse_dsp_phasor_step_div_create',
      );

  /// Sets the step times from [list] in line format: `value time` pairs, or
  /// `value time curve` triples with [curves]. An incomplete last group is
  /// dropped.
  void setBreakpoints(List<double> list, {bool curves = false}) {
    withFloats(
      list,
      (p) => bindings.dsp_phasor_step_div_set_breakpoints(
        handle,
        p,
        list.length,
        curves ? 1 : 0,
      ),
    );
  }

  /// Runs one sample of [phase] and returns the output and the number of
  /// the step playing.
  ({double output, double index}) processSample(double phase) {
    final out = bindings.dsp_phasor_step_div_process_sample(
      handle,
      phase,
      _scratch,
    );
    return (output: out, index: _scratch[0]);
  }

  /// Runs one free-running sample and returns the output and the number of
  /// the step playing.
  ({double output, double index}) processFreeSample() {
    final out = bindings.dsp_phasor_step_div_process_free_sample(
      handle,
      _scratch,
    );
    return (output: out, index: _scratch[0]);
  }
}

/// Splits each cycle of a 0 .. 1 ramp (a `Phasor` output) into two full
/// ramps of unequal length: swing on a phasor clock. [swing] is the share
/// of the cycle the first ramp takes.
///
/// Mirrors the engine's `YSE::DSP::phasorSwing`.
final class PhasorSwing extends DspProcessor with _PhasorSwingGenerated {
  /// A swing of 0.5 (two equal ramps).
  PhasorSwing()
    : super.adopt(
        bindings.dsp_phasor_swing_create(),
        'yse_dsp_phasor_swing_create',
      );
}

/// Bends a linear 0 .. 1 ramp (a `Phasor` output) into an exponential
/// curve: accelerating or decelerating clocks and curved envelopes.
///
/// Mirrors the engine's `YSE::DSP::phasorTwist`.
final class PhasorTwist extends DspProcessor with _PhasorTwistGenerated {
  /// A twist with curve 0 (the ramp unchanged).
  PhasorTwist()
    : super.adopt(
        bindings.dsp_phasor_twist_create(),
        'yse_dsp_phasor_twist_create',
      );
}

/// Reports, in milliseconds, how long ago a 0 .. 1 ramp (a `Phasor`
/// output) last started its cycle and how long it will take to finish it:
/// time-aware events inside a cycle.
///
/// Mirrors the engine's `YSE::DSP::phasorWhere`.
final class PhasorWhere extends DspProcessor with _PhasorWhereGenerated {
  /// A cycle timer.
  PhasorWhere()
    : super.adopt(
        bindings.dsp_phasor_where_create(),
        'yse_dsp_phasor_where_create',
      );

  /// Runs one sample of [phase] and returns the time elapsed in the cycle
  /// and the time left of it, in milliseconds.
  ({double elapsed, double remaining}) processSample(double phase) {
    final out = bindings.dsp_phasor_where_process_sample(
      handle,
      phase,
      _scratch,
    );
    return (elapsed: out, remaining: _scratch[0]);
  }
}

/// Sends an impulse, a 1 for one sample, each time a 0 .. 1 ramp (a
/// `Phasor` output) passes one of a list of phase values ([setMatches]):
/// rhythmic triggers on a phasor clock.
///
/// Mirrors the engine's `YSE::DSP::phasorWhat`.
final class PhasorWhat extends DspProcessor with _PhasorWhatGenerated {
  /// A phase matcher with an empty list.
  PhasorWhat()
    : super.adopt(
        bindings.dsp_phasor_what_create(),
        'yse_dsp_phasor_what_create',
      );
}

/// Counts the jumps in a signal (the resets of a `Phasor`, the impulses of
/// a `Click`) through a sequence of counts ([setSequence]), and sends an
/// impulse each time a count is reached: durations in beats from a steady
/// clock.
///
/// Mirrors the engine's `YSE::DSP::stepCounter`.
final class StepCounter extends DspProcessor with _StepCounterGenerated {
  /// A step counter with an empty sequence.
  StepCounter()
    : super.adopt(
        bindings.dsp_step_counter_create(),
        'yse_dsp_step_counter_create',
      );

  /// Runs one sample of [input] and returns the output (1 on an impulse,
  /// else 0), the count of the step playing and its index in the sequence.
  ({double output, double count, double step}) processSample(double input) {
    final out = bindings.dsp_step_counter_process_sample(
      handle,
      input,
      _scratch,
      _scratch + 1,
    );
    return (output: out, count: _scratch[0], step: _scratch[1]);
  }
}

/// A breakpoint function whose segments are timed by the cycles of an
/// input ramp: each cycle of a `Phasor` plays one segment, from one value of
/// the pattern ([setPattern]) to the next. Stepped modulation and pitch
/// sequences.
///
/// Mirrors the engine's `YSE::DSP::stepFunction`.
final class StepFunction extends DspProcessor with _StepFunctionGenerated {
  /// A step function with an empty pattern (output 0).
  StepFunction()
    : super.adopt(
        bindings.dsp_step_function_create(),
        'yse_dsp_step_function_create',
      );

  /// Sets the values (and curves) from [list] in line format: `value time`
  /// pairs, or `value time curve` triples with [curves]. [initial], when
  /// given, is a value that comes first.
  void setBreakpoints(
    List<double> list, {
    bool curves = false,
    double? initial,
  }) {
    withFloats(list, (p) {
      if (initial == null) {
        bindings.dsp_step_function_set_breakpoints(
          handle,
          p,
          list.length,
          curves ? 1 : 0,
          nullptr,
        );
        return;
      }
      _scratch[0] = initial;
      bindings.dsp_step_function_set_breakpoints(
        handle,
        p,
        list.length,
        curves ? 1 : 0,
        _scratch,
      );
    });
  }
}

/// Sample and hold with memory: samples an input into a ring of stored
/// values on one trigger and plays them back on another, so a sequence of
/// sampled values can loop.
///
/// Three signals go in each sample: the input, the sample trigger and the
/// advance trigger. Mirrors the engine's `YSE::DSP::sampleHoldMemory`.
final class SampleHoldMemory extends DspProcessor
    with _SampleHoldMemoryGenerated {
  /// A memory of up to [maxSize] values, one of them in use.
  SampleHoldMemory({int maxSize = 1000})
    : super.adopt(
        bindings.dsp_sample_hold_memory_create(
          checkUnsigned(maxSize, 'maxSize'),
        ),
        'yse_dsp_sample_hold_memory_create',
      );
}

/// Stores signal values into a memory of places and recalls them: a sample
/// and hold that reads from a memory, an interpolating lookup table, or an
/// audio-rate step sequencer.
///
/// Four signals go in each sample: the input, the sample trigger, the
/// advance trigger and the write index. Mirrors the engine's
/// `YSE::DSP::signalStash`.
final class SignalStash extends DspProcessor with _SignalStashGenerated {
  /// A memory of up to [maxSize] values, one of them in use.
  SignalStash({int maxSize = 1000})
    : super.adopt(
        bindings.dsp_signal_stash_create(checkUnsigned(maxSize, 'maxSize')),
        'yse_dsp_signal_stash_create',
      );
}

/// A particle of one to four values (its dimensions), each moving at its
/// own speed while an input ramp runs: one voice of a cloud of overlapping
/// events, each started by its own `Phasor`.
///
/// A particle starts when the input rises above 0 or wraps, and ends when
/// it goes to 0 or below, at a wrap, or at a boundary in
/// [SnowfallBoundary.end] mode. Each dimension has an output. Mirrors the
/// engine's `YSE::DSP::snowfall`.
final class Snowfall extends DspProcessor with _SnowfallGenerated {
  /// A particle of [dimensions] values (clamped to 1 .. 4).
  Snowfall({int dimensions = 1})
    : super.adopt(
        bindings.dsp_snowfall_create(checkUnsigned(dimensions, 'dimensions')),
        'yse_dsp_snowfall_create',
      );

  /// The most dimensions, and outputs.
  static const maxDimensions = 4;

  /// Runs one sample of [ramp] and returns the output of each dimension
  /// ([dimensions] values).
  Float32List processSample(double ramp) {
    final out = _scratch;
    final n = bindings.dsp_snowfall_process_sample(
      handle,
      ramp,
      out,
      maxDimensions,
    );
    return Float32List.fromList(out.asTypedList(n));
  }

  /// Runs [length] samples of [ramp] (by default all of it): `outputs[d]`
  /// receives dimension `d`. A null entry is skipped, an entry past the
  /// [dimensions] gets zeroes, and at most [maxDimensions] entries are
  /// read. Every block must hold at least [length] samples. Returns the
  /// number of samples written.
  int process(DspBlock ramp, List<DspBlock?> outputs, {int? length}) {
    final n = DspBlock.span(length, ramp);
    final count = outputs.length < maxDimensions
        ? outputs.length
        : maxDimensions;
    return using((arena) {
      final table = arena<Pointer<Float>>(maxDimensions);
      for (var i = 0; i < count; i++) {
        table[i] = DspBlock.optional(n, outputs[i], 'outputs[$i]');
      }
      final written = bindings.dsp_snowfall_process(
        handle,
        ramp.pointer,
        table,
        count,
        n,
      );
      // The table holds raw addresses: keep the blocks reachable until the
      // native call has returned.
      keepAlive(outputs);
      return written;
    });
  }
}

/// The beat positions of one block's samples on a beat clock, from the one
/// beat position and tempo the clock gives per block.
///
/// Read it once per block of at most 128 samples ([read]), from a transport
/// of your own or a domain clock, then hand it to [ClockFollower.processSpan]
/// or `Phasor.processSpan`. Mirrors the engine's `YSE::DSP::beatSpan`.
final class BeatSpan extends DspProcessor with _BeatSpanGenerated {
  /// A span without a reading.
  BeatSpan()
    : super.adopt(bindings.dsp_beat_span_create(), 'yse_dsp_beat_span_create');
}

/// A phase ramp that rises from 0 to 1 once per beat of an external clock:
/// taps ([tap]), a click track ([processClick]), MIDI clock bytes ([midi])
/// or a beat clock ([processSpan]); and a MIDI clock out of its own
/// ([clockBytes]).
///
/// The reports ([taps], [clicks], [ticks], [tempoChanged], [clockBytes])
/// cover the whole of the last process call, together with the calls made
/// between it and the call before. Mirrors the engine's
/// `YSE::DSP::clockFollower`.
final class ClockFollower extends DspProcessor with _ClockFollowerGenerated {
  /// A ramp at 120 BPM, running.
  ClockFollower()
    : super.adopt(
        bindings.dsp_clock_follower_create(),
        'yse_dsp_clock_follower_create',
      );

  /// The MIDI clock bytes a 128-sample block sends at most.
  static const _bytesPerBlock = 64;

  static final _bufferFinalizer = NativeFinalizer(calloc.nativeFree);

  Pointer<YseDspClockByte> _clock = nullptr;
  int _clockRoom = 0;

  List<({int offset, int status})> _clockBytes = const [];

  /// The MIDI clock bytes the last process call sent, in order: 248 tick,
  /// 250 start, 251 continue or 252 stop, each with the first sample of the
  /// 128-sample block that sent it.
  List<({int offset, int status})> get clockBytes => _clockBytes;

  /// Produces [length] samples of the ramp (by default as many as [output]
  /// holds), with no click track. Returns the number of samples written.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    _reserve(n);
    final written = bindings.dsp_clock_follower_process(
      handle,
      output.pointer,
      _clock,
      _clockRoom,
      n,
    );
    _gather();
    return written;
  }

  /// Produces [length] samples of the ramp (by default as many as [output]
  /// holds), reading [click] as a click track: a click is the absolute
  /// value rising across a threshold, read like a tap. [click] must hold at
  /// least [length] samples. Returns the number of samples written.
  int processClick(DspBlock output, {required DspBlock click, int? length}) {
    final n = DspBlock.span(length, output);
    DspBlock.check(n, click, 'click');
    _reserve(n);
    final written = bindings.dsp_clock_follower_process_click(
      handle,
      click.pointer,
      output.pointer,
      _clock,
      _clockRoom,
      n,
    );
    _gather();
    return written;
  }

  /// Produces one block following [span], a [BeatSpan] read for this block:
  /// the ramp is the clock's beat, wrapped, and the follower keeps following
  /// a clock until [reset]. It writes the span's length (at most 128; 128
  /// for a span never read) into [output] and returns it, or writes nothing
  /// and returns 0 when [output] holds fewer samples.
  int processSpan(BeatSpan span, DspBlock output) {
    _reserve(128);
    final written = bindings.dsp_clock_follower_process_span(
      handle,
      span.handle,
      output.pointer,
      output.length,
      _clock,
      _clockRoom,
    );
    _gather();
    return written;
  }

  void _reserve(int samples) {
    final room = ((samples + 127) ~/ 128) * _bytesPerBlock;
    if (room <= _clockRoom) return;
    if (_clockRoom > 0) {
      _bufferFinalizer.detach(this);
      calloc.free(_clock);
    }
    _clock = calloc<YseDspClockByte>(room);
    _clockRoom = room;
    _bufferFinalizer.attach(this, _clock.cast(), detach: this);
  }

  void _gather() {
    final sent = bindings.dsp_clock_follower_get_clock_bytes(handle);
    final count = sent < _clockRoom ? sent : _clockRoom;
    _clockBytes = count == 0
        ? const []
        : [
            for (var i = 0; i < count; i++)
              (
                offset: (_clock + i).ref.offset,
                status: (_clock + i).ref.status,
              ),
          ];
  }

  @override
  void dispose() {
    if (!isDisposed && _clockRoom > 0) {
      _bufferFinalizer.detach(this);
      calloc.free(_clock);
      _clock = nullptr;
      _clockRoom = 0;
    }
    super.dispose();
  }
}
