import 'dart:ffi';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'displays.dart';
import 'dsp_processor.dart';
import 'dsp_sample_buffer.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_analysis.g.dart';

// The signal analysers and meters (yse_dsp_analysis.h, #121). The plain
// accessors come from dsp_analysis.g.dart (tool/gen_dsp_processors.dart);
// this file holds the constructors, the process calls that report
// positions (DspReports), the readers of the four display classes and the
// members with a shape of their own.
//
// Threads. The engine lets one other thread read what levelMeter,
// scopeCapture, spectrumAnalyzer and plotData publish while the analysing
// thread goes on. A Dart processor is used by the isolate that made it, so
// both sides run there: the reader calls (LevelMeter.read, acquire, held)
// copy a published frame into new Dart lists and never wait for, or
// disturb, the analysis.

/// Where in a process call an analyser found something, in native memory
/// an analyser writes to: the sample positions, and for a [SpikeDetector]
/// or a [PeakTracker] a value with each.
///
/// Allocate one once and pass it to every process call, like a
/// [DspBlock]. The call writes the positions it found, in order, up to
/// [capacity], and [count] says how many it found in all, so [truncated]
/// tells you when the capacity was too small; [positions] and [values]
/// hold the first [length] of them. A position is a sample index into the
/// last call's input, which may span many 128-sample blocks.
///
/// The memory is freed when the reports and every view of them are
/// unreachable. There is no `dispose`.
final class DspReports implements Finalizable {
  DspReports._(
    this.capacity,
    this._positionsPointer,
    this._allPositions,
    this._valuesPointer,
    this._allValues,
  );

  /// Room for [capacity] reports, at least 1.
  factory DspReports(int capacity) {
    RangeError.checkValueInInterval(capacity, 1, 0x7FFFFFFF, 'capacity');
    final positions = calloc<Uint32>(capacity);
    final values = calloc<Float>(capacity);
    // The views own the memory, as a DspBlock's does.
    return DspReports._(
      capacity,
      positions.cast(),
      positions.asTypedList(capacity, finalizer: calloc.nativeFree),
      values,
      values.asTypedList(capacity, finalizer: calloc.nativeFree),
    );
  }

  /// The most reports the memory holds.
  final int capacity;

  final Pointer<UnsignedInt> _positionsPointer;
  final Uint32List _allPositions;
  final Pointer<Float> _valuesPointer;
  final Float32List _allValues;
  int _count = 0;

  /// How many reports the last call that was given these found, written
  /// or not; 0 before any.
  int get count => _count;

  /// Whether the last call found more than [capacity] reports, so only the
  /// first [capacity] are in [positions].
  bool get truncated => _count > capacity;

  /// How many reports [positions] and [values] hold: [count], at most
  /// [capacity].
  int get length => math.min(_count, capacity);

  /// The sample positions, in order: a view of the native memory, valid
  /// until the next call that is given these reports.
  Uint32List get positions => Uint32List.sublistView(_allPositions, 0, length);

  /// The value with each position: the interval in ms of a
  /// [SpikeDetector], the peak of a [PeakTracker]; 0 for the other
  /// analysers. A view of the native memory, like [positions].
  Float32List get values => Float32List.sublistView(_allValues, 0, length);

  void _taken(int count) => _count = count;

  @override
  String toString() =>
      'DspReports(count: $count, capacity: $capacity'
      '${truncated ? ', truncated' : ''})';
}

/// What a [LevelMeter] shows, as one consistent reading ([LevelMeter.read]).
final class LevelReading {
  /// A reading.
  const LevelReading({
    required this.level,
    required this.levelDb,
    required this.peakHold,
    required this.peakHoldDb,
    required this.clipped,
  });

  /// The level after the ballistics, as an amplitude.
  final double level;

  /// The level in dB, the offset included; -200 for silence.
  final double levelDb;

  /// The held peak, as an amplitude.
  final double peakHold;

  /// The held peak in dB, the offset included; -200 for silence.
  final double peakHoldDb;

  /// Whether a sample above 1 in magnitude came by since the last
  /// [LevelMeter.clear].
  final bool clipped;

  @override
  bool operator ==(Object other) =>
      other is LevelReading &&
      other.level == level &&
      other.levelDb == levelDb &&
      other.peakHold == peakHold &&
      other.peakHoldDb == peakHoldDb &&
      other.clipped == clipped;

  @override
  int get hashCode =>
      Object.hash(level, levelDb, peakHold, peakHoldDb, clipped);

  @override
  String toString() =>
      'LevelReading(level: $level, levelDb: $levelDb, peakHold: $peakHold, '
      'peakHoldDb: $peakHoldDb, clipped: $clipped)';
}

/// The sign of the first difference: 1 where a sample is above the one
/// before it, -1 where it is below, 0 where they are equal. Tells a rising
/// signal from a falling one.
///
/// Mirrors the engine's `YSE::DSP::direction`.
final class Direction extends DspProcessor with _DirectionGenerated {
  /// A direction detector; the sample before the first is 0.
  Direction()
    : super.adopt(bindings.dsp_direction_create(), 'yse_dsp_direction_create');

  /// The remembered sample the next input is compared with: the last
  /// input, or the value set since.
  double get previous => bindings.dsp_direction_get_previous(handle);
  set previous(double value) => bindings.dsp_direction_set(handle, value);
}

/// Finds the transitions of a signal between zero and non-zero: a rise
/// (non-zero after zero) and a fall (zero after non-zero). Turns a gate or
/// a trigger signal into events.
///
/// Mirrors the engine's `YSE::DSP::edgeDetector`.
final class EdgeDetector extends DspProcessor with _EdgeDetectorGenerated {
  /// An edge detector; the sample before the first is 0.
  EdgeDetector()
    : super.adopt(
        bindings.dsp_edge_detector_create(),
        'yse_dsp_edge_detector_create',
      );

  /// Finds the rises and falls in [length] samples of [input] (by default
  /// all of it); writes no samples.
  ///
  /// [rises] and [falls], when given, get the positions of the rises and of
  /// the falls; the getters [EdgeDetector.rises] and [EdgeDetector.falls]
  /// count them whether or not they are given. Returns the number of
  /// samples taken.
  int process(
    DspBlock input, {
    DspReports? rises,
    DspReports? falls,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final taken = bindings.dsp_edge_detector_process(
      handle,
      input.pointer,
      rises?._positionsPointer ?? nullptr,
      rises?.capacity ?? 0,
      falls?._positionsPointer ?? nullptr,
      falls?.capacity ?? 0,
      n,
    );
    rises?._taken(bindings.dsp_edge_detector_get_rises(handle));
    falls?._taken(bindings.dsp_edge_detector_get_falls(handle));
    keepAlive(rises);
    keepAlive(falls);
    return taken;
  }
}

/// A threshold with hysteresis: the output goes to 1 when the input rises
/// above [high] and back to 0 when it falls below [low], so a noisy signal
/// near one threshold does not chatter.
///
/// Mirrors the engine's `YSE::DSP::schmittTrigger`.
final class SchmittTrigger extends DspProcessor with _SchmittTriggerGenerated {
  /// A Schmitt trigger with both thresholds at 0, its output 0.
  SchmittTrigger()
    : super.adopt(
        bindings.dsp_schmitt_trigger_create(),
        'yse_dsp_schmitt_trigger_create',
      );
}

/// Measures the time between the rises of a signal (zero to non-zero), in
/// milliseconds: tempo from taps, rate from pulses. A rise within
/// [refractory] of the last reported one is not reported.
///
/// Mirrors the engine's `YSE::DSP::spikeDetector`.
final class SpikeDetector extends DspProcessor with _SpikeDetectorGenerated {
  /// A spike detector without a refractory period.
  SpikeDetector()
    : super.adopt(
        bindings.dsp_spike_detector_create(),
        'yse_dsp_spike_detector_create',
      );

  /// Finds the reported rises in [length] samples of [input] (by default
  /// all of it); writes no samples.
  ///
  /// [spikes], when given, gets their positions, and as the values their
  /// intervals in ms. [SpikeDetector.spikes] counts them either way.
  /// Returns the number of samples taken.
  int process(DspBlock input, {DspReports? spikes, int? length}) {
    final n = DspBlock.span(length, input);
    final taken = bindings.dsp_spike_detector_process(
      handle,
      input.pointer,
      spikes?._positionsPointer ?? nullptr,
      spikes?._valuesPointer ?? nullptr,
      spikes?.capacity ?? 0,
      n,
    );
    spikes?._taken(bindings.dsp_spike_detector_get_spikes(handle));
    keepAlive(spikes);
    return taken;
  }
}

/// Finds the zero crossings of a signal: counts them per 128-sample block
/// (a rough measure of brightness or pitch), clicks on each, and reports
/// where they are.
///
/// Mirrors the engine's `YSE::DSP::zeroCrossing`.
final class ZeroCrossing extends DspProcessor with _ZeroCrossingGenerated {
  /// A zero-crossing detector with a click volume of 1.
  ZeroCrossing()
    : super.adopt(
        bindings.dsp_zero_crossing_create(),
        'yse_dsp_zero_crossing_create',
      );

  /// Finds the crossings in [length] samples of [input] (by default all of
  /// it).
  ///
  /// Every output is optional: [counts] gets on every sample the number of
  /// crossings in its 128-sample block, [clicks] the click [volume] on each
  /// crossing and 0 elsewhere, and [crossings] their positions.
  /// [ZeroCrossing.crossings] counts them either way. Every block must hold
  /// at least [length] samples. Returns the number of samples taken.
  int process(
    DspBlock input, {
    DspBlock? counts,
    DspBlock? clicks,
    DspReports? crossings,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final taken = bindings.dsp_zero_crossing_process(
      handle,
      input.pointer,
      DspBlock.optional(n, counts, 'counts'),
      DspBlock.optional(n, clicks, 'clicks'),
      crossings?._positionsPointer ?? nullptr,
      crossings?.capacity ?? 0,
      n,
    );
    crossings?._taken(bindings.dsp_zero_crossing_get_crossings(handle));
    keepAlive(counts);
    keepAlive(clicks);
    keepAlive(crossings);
    return taken;
  }
}

/// Tracks the peak of a signal since the last report: at every [interval]
/// (or on [take]) it reports the peak of the window and starts a new one.
///
/// The peak is a magnitude, or with [isSigned] the sample with the largest
/// magnitude, sign kept.
///
/// Mirrors the engine's `YSE::DSP::peakTracker`.
final class PeakTracker extends DspProcessor with _PeakTrackerGenerated {
  /// A peak tracker that reports only on [take].
  PeakTracker()
    : super.adopt(
        bindings.dsp_peak_tracker_create(),
        'yse_dsp_peak_tracker_create',
      );

  /// Tracks the peak of [length] samples of [input] (by default all of it);
  /// writes no samples.
  ///
  /// [reports], when given, gets the positions of the interval reports and
  /// as the values their peaks. [PeakTracker.reports] counts them either
  /// way. Returns the number of samples taken.
  int process(DspBlock input, {DspReports? reports, int? length}) {
    final n = DspBlock.span(length, input);
    final taken = bindings.dsp_peak_tracker_process(
      handle,
      input.pointer,
      reports?._positionsPointer ?? nullptr,
      reports?._valuesPointer ?? nullptr,
      reports?.capacity ?? 0,
      n,
    );
    reports?._taken(bindings.dsp_peak_tracker_get_reports(handle));
    keepAlive(reports);
    return taken;
  }
}

/// The average of a signal over its last [length] samples, as a signal:
/// envelope following and level detection. [mode] averages the samples,
/// their magnitudes or their squares (RMS).
///
/// Besides the window it keeps an accumulation of every sample since the
/// last [take], for a reading over a longer, irregular span.
///
/// Mirrors the engine's `YSE::DSP::movingAverage`.
final class MovingAverage extends DspProcessor with _MovingAverageGenerated {
  /// A silent average whose window can reach [capacity] samples (clamped to
  /// 1 .. 1048576), starting at the full capacity in
  /// [AverageMode.bipolar].
  MovingAverage({int capacity = 100})
    : super.adopt(
        bindings.dsp_moving_average_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_moving_average_create',
      );
}

/// The running minimum and maximum of a signal since the last reset.
///
/// Mirrors the engine's `YSE::DSP::minMax`.
final class MinMax extends DspProcessor with _MinMaxGenerated {
  /// A tracker that has seen no sample.
  MinMax()
    : super.adopt(bindings.dsp_min_max_create(), 'yse_dsp_min_max_create');
}

/// A loudness meter after ITU-R BS.1770-4 and EBU R 128: the momentary,
/// short-term and integrated loudness of one or more channels in LUFS,
/// their loudness range in LU, and their sample and true peaks.
///
/// Every channel is K-weighted (a high shelf and a high-pass) and weighted
/// ([weight]); the integrated loudness is gated. [interval] makes it count
/// reporting periods ([reports]).
///
/// Mirrors the engine's `YSE::DSP::loudnessMeter`.
final class LoudnessMeter extends DspProcessor with _LoudnessMeterGenerated {
  /// A meter of [channels] channels (clamped to 1 .. 64), every weight 1.
  LoudnessMeter({int channels = 1})
    : super.adopt(
        bindings.dsp_loudness_meter_create(checkUnsigned(channels, 'channels')),
        'yse_dsp_loudness_meter_create',
      );

  /// The reading of silence in LUFS and dBFS, and of an integrated loudness
  /// with no block past the gates: -200.
  static const double silence = -200;

  /// Measures [length] samples of every channel at once: `channels[c]`
  /// holds channel c. A null entry, or a channel past the list, reads as
  /// silence; entries past [LoudnessMeter.channels] are ignored.
  ///
  /// [length] is by default the shortest block given. Every block must hold
  /// at least [length] samples. Returns the number of samples taken.
  int processChannels(List<DspBlock?> channels, {int? length}) {
    final n = checkUnsigned(
      length ?? DspBlockTable.shortest(channels, 0),
      'length',
    );
    final table = _channels;
    final taken = bindings.dsp_loudness_meter_process_channels(
      handle,
      table.fill(channels, n, 'channels'),
      channels.length,
      n,
    );
    keepAlive(channels);
    return taken;
  }

  /// The native array of channel addresses [processChannels] passes,
  /// allocated once.
  final _channels = DspBlockTable();

  /// The K-weighting high shelf at [sampleRate], as the biquad coefficients
  /// b0 b1 b2 a1 a2.
  static Float64List shelf(double sampleRate) =>
      _five((out) => bindings.dsp_loudness_meter_shelf(sampleRate, out));

  /// The K-weighting high-pass at [sampleRate], as [shelf].
  static Float64List highPass(double sampleRate) =>
      _five((out) => bindings.dsp_loudness_meter_high_pass(sampleRate, out));

  static Float64List _five(void Function(Pointer<Double> out) get) =>
      using((arena) {
        final out = arena<Double>(5);
        get(out);
        return Float64List.fromList(out.asTypedList(5));
      });
}

/// Estimates the pitch of a monophonic signal (YIN), with its peak
/// amplitude and its note onsets.
///
/// Every [period] samples the last [size] samples are analysed. An
/// analysis whose peak is below [threshold] reports nothing; one that finds
/// a pitch between [minFrequency] and [maxFrequency] sets [frequency]. An
/// analysis describes a buffer, so it lags the input by [latency] samples.
///
/// Mirrors the engine's `YSE::DSP::pitchTracker`.
final class PitchTracker extends DspProcessor with _PitchTrackerGenerated {
  /// A tracker of 40 .. 4000 Hz, with a buffer of 2048 samples analysed
  /// every 512.
  PitchTracker()
    : super.adopt(
        bindings.dsp_pitch_tracker_create(),
        'yse_dsp_pitch_tracker_create',
      );
}

/// Stores up to [capacity] samples of a signal to read back and inspect:
/// the most recent ones, or the first since [clear] ([mode]).
///
/// Mirrors the engine's `YSE::DSP::sampleCapture`.
final class SampleCapture extends DspProcessor with _SampleCaptureGenerated {
  /// A store of [capacity] samples, clamped to 1 .. 1048576.
  SampleCapture({int capacity = 4096})
    : super.adopt(
        bindings.dsp_sample_capture_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_sample_capture_create',
      );

  /// The most block positions [indices] takes.
  static const int maxIndices = 10;

  /// The positions in each 128-sample block whose samples are stored,
  /// ascending; empty (the default) stores every sample.
  ///
  /// Setting it takes the first [maxIndices] positions, sorted, duplicates
  /// dropped; an empty list stores every sample again.
  List<int> get indices {
    final h = handle;
    final size = bindings.dsp_sample_capture_get_indices(h, nullptr, 0);
    if (size == 0) return Uint32List(0);
    return using((arena) {
      final out = arena<UnsignedInt>(size);
      final n = bindings.dsp_sample_capture_get_indices(h, out, size);
      return Uint32List.fromList(
        out.cast<Uint32>().asTypedList(math.min(n, size)),
      );
    });
  }

  set indices(List<int> positions) {
    using((arena) {
      final list = arena<UnsignedInt>(positions.isEmpty ? 1 : positions.length);
      for (var i = 0; i < positions.length; i++) {
        list[i] = checkUnsigned(positions[i], 'positions');
      }
      bindings.dsp_sample_capture_set_indices(handle, list, positions.length);
    });
  }
}

/// Measures the level of a signal for a meter: the peak or the RMS of
/// every [interval], smoothed by [attack] and [release] ballistics, with a
/// peak hold and a clip indicator. The meter owns the numbers; whoever
/// shows them does the drawing.
///
/// [read] takes one consistent [LevelReading], the reader side: it copies
/// the reading published at the end of the last call that changed it, and
/// never waits for the analysis.
///
/// Mirrors the engine's `YSE::DSP::levelMeter`.
final class LevelMeter extends DspProcessor with _LevelMeterGenerated {
  /// A peak meter with 20 ms windows and no ballistics.
  LevelMeter()
    : super.adopt(
        bindings.dsp_level_meter_create(),
        'yse_dsp_level_meter_create',
      );

  /// The reading of silence in dB, and the lowest one given: -200.
  static const double silence = -200;

  /// Reader side: the newest published reading. The meter publishes one at
  /// the end of every call that can change it (the process calls,
  /// [setLevel], [setLevelDb], [clear], [reset], setting [offset] and
  /// [setBallistics]).
  LevelReading read() => using((arena) {
    final out = arena<YseDspLevelReading>();
    bindings.dsp_level_meter_read(handle, out);
    final r = out.ref;
    return LevelReading(
      level: r.level,
      levelDb: r.level_db,
      peakHold: r.peak_hold,
      peakHoldDb: r.peak_hold_db,
      clipped: r.clipped != 0,
    );
  });

  /// The attack and release in ms and the offset in dB of [standard].
  static ({double attack, double release, double offset}) ballisticsSettings(
    LevelBallistics standard,
  ) => using((arena) {
    final attack = arena<Float>();
    final release = arena<Float>();
    final offset = arena<Float>();
    bindings.dsp_level_meter_ballistics_settings(
      standard.native,
      attack,
      release,
      offset,
    );
    return (attack: attack.value, release: release.value, offset: offset.value);
  });

  /// Where [db] lies on a scale from [floorDb] (0) to [ceilingDb] (1): 0 at
  /// or below the floor, above 1 past the ceiling; 0 for an empty scale or
  /// NaN. For drawing a meter.
  static double position(double db, double floorDb, double ceilingDb) =>
      bindings.dsp_level_meter_position(db, floorDb, ceilingDb);
}

/// Captures the traces of an oscilloscope: of one signal ([process]),
/// each point the minimum and maximum of [period] samples, or of an X/Y
/// pair ([processXy]). The capture owns the numbers; the reader draws.
///
/// A trace is [size] points; it starts at once or on a [trigger], after a
/// [delay]. [acquire] and [held] are the reader side: they copy a finished
/// trace into a [ScopeTrace], the value class a patcher's `~scope` reads
/// into, and never wait for the capture.
///
/// Mirrors the engine's `YSE::DSP::scopeCapture`.
final class ScopeCapture extends DspProcessor with _ScopeCaptureGenerated {
  /// A capture of up to [capacity] points a trace, clamped to 2 .. 8192.
  ScopeCapture({int capacity = 8192})
    : super.adopt(
        bindings.dsp_scope_capture_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_scope_capture_create',
      );

  /// Reader side: takes the newest finished trace (or keeps the one held
  /// when none is newer) and returns it; an empty trace
  /// ([ScopeTrace.isEmpty]) before the first.
  ScopeTrace acquire() => _trace(bindings.dsp_scope_capture_acquire);

  /// Reader side: the trace the last [acquire] took, without taking a
  /// newer one.
  ScopeTrace held() => _trace(bindings.dsp_scope_capture_held);

  ScopeTrace _trace(
    int Function(
      Pointer<YseDspProcessor> p,
      Pointer<YseDspScopeTrace> trace,
      Pointer<Float> first,
      Pointer<Float> second,
      int capacity,
    )
    read,
  ) {
    final h = handle;
    final capacity = bindings.dsp_scope_capture_get_capacity(h);
    return using((arena) {
      final trace = arena<YseDspScopeTrace>();
      final first = arena<Float>(capacity);
      final second = arena<Float>(capacity);
      final size = math.min(read(h, trace, first, second, capacity), capacity);
      final t = trace.ref;
      return ScopeTrace(
        mode: t.serial == 0 ? ScopeMode.waveform : ScopeMode.fromNative(t.mode),
        traceNumber: t.serial,
        first: Float32List.fromList(first.asTypedList(size)),
        second: Float32List.fromList(second.asTypedList(size)),
      );
    });
  }
}

/// Measures the spectrum of a signal every [interval]: a spectrogram from
/// the newest frame, a sonogram from successive ones. The analyser owns
/// the numbers; the reader draws.
///
/// [acquire] and [held] are the reader side: they copy a finished frame
/// into a [SpectrumFrame], the value class a patcher's `~spectroscope`
/// reads into, and never wait for the analysis.
///
/// Mirrors the engine's `YSE::DSP::spectrumAnalyzer`.
final class SpectrumAnalyzer extends DspProcessor
    with _SpectrumAnalyzerGenerated {
  /// An analyser of FFT sizes up to [capacity], made a power of two in
  /// 16 .. 16384.
  SpectrumAnalyzer({int capacity = 16384})
    : super.adopt(
        bindings.dsp_spectrum_analyzer_create(
          checkUnsigned(capacity, 'capacity'),
        ),
        'yse_dsp_spectrum_analyzer_create',
      );

  /// Takes in a run of a spectral frame's bins, already transformed: the
  /// first [count] (by default all) values of [real] and [imaginary], from
  /// bin [firstBin] of a frame of [bins] bins, FFT size [size] and hop
  /// [hop]. A [firstBin] of 0 starts a frame. For a host that has its own
  /// FFT. Returns whether the run was taken.
  bool processBins(
    DspBlock real,
    DspBlock imaginary, {
    required int firstBin,
    required int bins,
    required int size,
    required int hop,
    int? count,
  }) {
    final n = DspBlock.span(count, real);
    DspBlock.check(n, imaginary, 'imaginary');
    return bindings.dsp_spectrum_analyzer_process_bins(
          handle,
          real.pointer,
          imaginary.pointer,
          checkUnsigned(firstBin, 'firstBin'),
          n,
          checkUnsigned(bins, 'bins'),
          checkUnsigned(size, 'size'),
          checkUnsigned(hop, 'hop'),
        ) !=
        0;
  }

  /// Reader side: takes the newest finished frame (or keeps the one held
  /// when none is newer) and returns it; an empty frame
  /// ([SpectrumFrame.isEmpty]) before the first.
  SpectrumFrame acquire() => _frame(bindings.dsp_spectrum_analyzer_acquire);

  /// Reader side: the frame the last [acquire] took, without taking a
  /// newer one.
  SpectrumFrame held() => _frame(bindings.dsp_spectrum_analyzer_held);

  SpectrumFrame _frame(
    int Function(
      Pointer<YseDspProcessor> p,
      Pointer<YseDspSpectrumFrame> frame,
      Pointer<Float> values,
      int capacity,
    )
    read,
  ) {
    final h = handle;
    final capacity = bindings.dsp_spectrum_analyzer_get_capacity(h) ~/ 2 + 1;
    return using((arena) {
      final frame = arena<YseDspSpectrumFrame>();
      final values = arena<Float>(capacity);
      final bins = math.min(read(h, frame, values, capacity), capacity);
      final f = frame.ref;
      return SpectrumFrame(
        mode: f.serial == 0
            ? SpectrumMode.amplitude
            : SpectrumMode.fromNative(f.mode),
        fftSize: f.size,
        frameNumber: f.serial,
        sampleRate: f.rate,
        bins: Float32List.fromList(values.asTypedList(bins)),
      );
    });
  }
}

/// The data and axes of a 2-D plot of [plots] subplots: values a host
/// sets ([setValues]) or signal frames it collects ([process]), and the
/// axes they are drawn on. Nothing reaches the reader until [publish].
///
/// [acquire] and [held] are the reader side: they copy a published frame
/// into a [PlotFrame], the value class a patcher's `~plot` reads into, and
/// never wait for the writer.
///
/// Mirrors the engine's `YSE::DSP::plotData`.
final class PlotData extends DspProcessor with _PlotDataGenerated {
  /// A plot of [plots] subplots (1 .. 16), each storing up to [capacity]
  /// values (1 .. 4096). Publishes the first frame.
  PlotData({int plots = 1, int capacity = 4096})
    : super.adopt(
        bindings.dsp_plot_data_create(
          checkUnsigned(plots, 'plots'),
          checkUnsigned(capacity, 'capacity'),
        ),
        'yse_dsp_plot_data_create',
      );

  /// Writes [values] into subplot [plot] from point [from] on. False,
  /// changing nothing, for a plot past [plots].
  bool setValues(int plot, List<double> values, {int from = 0}) =>
      withFloats(
        values,
        (p) => bindings.dsp_plot_data_set(
          handle,
          checkUnsigned(plot, 'plot'),
          p,
          values.length,
          checkUnsigned(from, 'from'),
        ),
      ) !=
      0;

  /// The horizontal axis of subplot [plot]; the default (0 .. 1, linear)
  /// outside the plot.
  PlotAxis domain(int plot) => _axis(plot, bindings.dsp_plot_data_get_domain);

  /// The vertical axis of subplot [plot]; the default (-1 .. 1, linear)
  /// outside the plot.
  PlotAxis range(int plot) => _axis(plot, bindings.dsp_plot_data_get_range);

  PlotAxis _axis(
    int plot,
    int Function(Pointer<YseDspProcessor>, int, Pointer<YseDspPlotAxis>) get,
  ) {
    final h = handle;
    return using((arena) {
      final out = arena<YseDspPlotAxis>();
      get(h, checkUnsigned(plot, 'plot'), out);
      return _plotAxis(out.ref);
    });
  }

  /// Collects [length] samples of [input] (by default all of it) into the
  /// signal frames of subplot [plot]: every [frameSize] samples, at
  /// [frameRate], become its values. Returns the number of samples taken,
  /// 0 for a plot past [plots].
  int process(int plot, DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_plot_data_process(
      handle,
      checkUnsigned(plot, 'plot'),
      input.pointer,
      n,
    );
  }

  /// Runs [samples] samples of subplot [plot]'s frame clock, reading its
  /// region ([setRegion]) of the buffer [reader] reads into its values
  /// when a frame is due. The buffer is read afresh every 128-sample block.
  /// An empty or unbound buffer, or a channel it lacks, reads 0. Returns
  /// [samples], or 0 for a plot past [plots].
  int processBuffer(int plot, SampleReader reader, int samples) =>
      bindings.dsp_plot_data_process_buffer(
        handle,
        checkUnsigned(plot, 'plot'),
        reader.handle,
        checkUnsigned(samples, 'samples'),
      );

  /// Reader side: takes the newest published frame (or keeps the one held
  /// when none is newer) and returns it.
  PlotFrame acquire() => _frame(bindings.dsp_plot_data_acquire);

  /// Reader side: the frame the last [acquire] took, without taking a
  /// newer one.
  PlotFrame held() => _frame(bindings.dsp_plot_data_held);

  PlotFrame _frame(
    int Function(Pointer<YseDspProcessor>, Pointer<YseDspPlotFrame>) take,
  ) {
    final h = handle;
    return using((arena) {
      final frame = arena<YseDspPlotFrame>();
      take(h, frame);
      final f = frame.ref;
      final points = f.points;
      final subplot = arena<YseDspPlotSubplot>();
      final values = arena<Float>(points == 0 ? 1 : points);
      final subplots = <PlotSubplot>[
        for (var p = 0; p < f.plots; p++)
          () {
            final n = math.min(
              bindings.dsp_plot_data_held_subplot(
                h,
                p,
                subplot,
                values,
                points,
              ),
              points,
            );
            final s = subplot.ref;
            return PlotSubplot(
              domain: _plotAxis(s.domain),
              range: _plotAxis(s.range),
              xOrigin: s.x_origin,
              yOrigin: s.y_origin,
              filter: PlotFilter.fromNative(s.filter),
              values: Float32List.fromList(values.asTypedList(n)),
            );
          }(),
      ];
      return PlotFrame(
        points: points,
        frameNumber: f.serial,
        subplots: subplots,
      );
    });
  }
}

PlotAxis _plotAxis(YseDspPlotAxis a) =>
    PlotAxis(start: a.start, end: a.end, scale: PlotScale.fromNative(a.scale));
