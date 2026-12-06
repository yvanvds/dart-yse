// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_analysis.h of the pinned engine.

part of 'dsp_analysis.dart';

/// The generated accessors of [Direction].
base mixin _DirectionGenerated on DspProcessor {
  /// Runs one sample, [input], through the processor and returns the output.
  /// Returns 1 when [input] is above the previous input, -1 when below it and 0
  /// otherwise.
  double processSample(double input) =>
      bindings.dsp_direction_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_direction_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Sets the remembered sample to 0.
  void reset() => bindings.dsp_direction_reset(handle);
}

/// The generated accessors of [EdgeDetector].
base mixin _EdgeDetectorGenerated on DspProcessor {
  /// Takes one sample, [input]. Returns 1 when [input] is a rise (non-zero
  /// after zero), -1 when it is a fall and 0 otherwise.
  int processSample(double input) =>
      bindings.dsp_edge_detector_process_sample(handle, input);

  /// Rises in the last process call.
  int get rises => bindings.dsp_edge_detector_get_rises(handle);

  /// Falls in the last process call.
  int get falls => bindings.dsp_edge_detector_get_falls(handle);

  /// Whether the remembered sample is not 0.
  bool get isHigh => bindings.dsp_edge_detector_is_high(handle) != 0;

  /// Sets the remembered state, high (non-zero) or not, and clears the reports.
  void setHigh(bool nonZero) =>
      bindings.dsp_edge_detector_set(handle, nonZero ? 1 : 0);

  /// Sets the remembered sample to 0 and clears the reports.
  void reset() => bindings.dsp_edge_detector_reset(handle);
}

/// The generated accessors of [SchmittTrigger].
base mixin _SchmittTriggerGenerated on DspProcessor {
  /// The low (reset) threshold: the output goes to 0 when the input falls below
  /// it; 0 by default. NaN is ignored.
  double get low => bindings.dsp_schmitt_trigger_get_low(handle);
  set low(double value) => bindings.dsp_schmitt_trigger_set_low(handle, value);

  /// The high (set) threshold: the output goes to 1 when the input rises above
  /// it; 0 by default. NaN is ignored.
  double get high => bindings.dsp_schmitt_trigger_get_high(handle);
  set high(double value) =>
      bindings.dsp_schmitt_trigger_set_high(handle, value);

  /// Sets the output state.
  void setOn(bool on) => bindings.dsp_schmitt_trigger_set(handle, on ? 1 : 0);

  /// Sets the output to 0.
  void reset() => bindings.dsp_schmitt_trigger_reset(handle);

  /// Whether the output is 1.
  bool get isOn => bindings.dsp_schmitt_trigger_is_on(handle) != 0;

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_schmitt_trigger_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_schmitt_trigger_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [low] and [high] per sample (one value per sample),
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written. The last thresholds read stay as [low] and [high].
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock low,
    required DspBlock high,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, low, 'low');
    DspBlock.check(n, high, 'high');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_schmitt_trigger_process_signal(
      handle,
      input.pointer,
      low.pointer,
      high.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [SpikeDetector].
base mixin _SpikeDetectorGenerated on DspProcessor {
  /// Takes one sample, [input]. Returns whether [input] is a reported rise; its
  /// interval is then [lastInterval].
  bool processSample(double input) =>
      bindings.dsp_spike_detector_process_sample(handle, input) != 0;

  /// The reported rises in the last process call.
  int get spikes => bindings.dsp_spike_detector_get_spikes(handle);

  /// The interval of the most recent reported rise in ms, from any call.
  double get lastInterval =>
      bindings.dsp_spike_detector_get_last_interval(handle);

  /// The refractory period in ms: a rise sooner than this after the last
  /// reported one is not reported; 0 by default. Negative or NaN is 0.
  double get refractory => bindings.dsp_spike_detector_get_refractory(handle);
  set refractory(double value) =>
      bindings.dsp_spike_detector_set_refractory(handle, value);

  /// Starts the refractory period again from the next sample.
  void restart() => bindings.dsp_spike_detector_restart(handle);

  /// Forgets the past rises and clears the reports.
  void reset() => bindings.dsp_spike_detector_reset(handle);
}

/// The generated accessors of [ZeroCrossing].
base mixin _ZeroCrossingGenerated on DspProcessor {
  /// Takes one sample, [input]. Returns whether [input] is a zero crossing.
  bool processSample(double input) =>
      bindings.dsp_zero_crossing_process_sample(handle, input) != 0;

  /// Crossings in the last process call.
  int get crossings => bindings.dsp_zero_crossing_get_crossings(handle);

  /// The level of the click on each crossing; 1 by default. NaN is 0.
  double get volume => bindings.dsp_zero_crossing_get_volume(handle);
  set volume(double value) =>
      bindings.dsp_zero_crossing_set_volume(handle, value);

  /// Forgets the previous sample and clears the reports.
  void reset() => bindings.dsp_zero_crossing_reset(handle);
}

/// The generated accessors of [PeakTracker].
base mixin _PeakTrackerGenerated on DspProcessor {
  /// Takes one sample, [input]. Returns whether an interval report falls on
  /// [input]; its peak is then [lastReport].
  bool processSample(double input) =>
      bindings.dsp_peak_tracker_process_sample(handle, input) != 0;

  /// Interval reports in the last process call.
  int get reports => bindings.dsp_peak_tracker_get_reports(handle);

  /// The most recent report, from [take] or an interval; 0 before the first.
  double get lastReport => bindings.dsp_peak_tracker_get_last_report(handle);

  /// The peak of the running window, without ending it.
  double get peak => bindings.dsp_peak_tracker_get_peak(handle);

  /// Reports now: the running window's peak, starting a new window.
  double take() => bindings.dsp_peak_tracker_take(handle);

  /// The reporting interval in ms; 0 (the default) reports only on take.
  double get interval => bindings.dsp_peak_tracker_get_interval(handle);
  set interval(double value) =>
      bindings.dsp_peak_tracker_set_interval(handle, value);

  /// Whether the peak keeps its sample's sign rather than being a magnitude;
  /// off by default.
  bool get isSigned => bindings.dsp_peak_tracker_is_signed(handle) != 0;
  set isSigned(bool value) =>
      bindings.dsp_peak_tracker_set_signed(handle, value ? 1 : 0);

  /// Starts a new window and forgets the last report and the reports.
  void reset() => bindings.dsp_peak_tracker_reset(handle);
}

/// The generated accessors of [MovingAverage].
base mixin _MovingAverageGenerated on DspProcessor {
  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_moving_average_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_moving_average_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// The average of the window that ends on the last sample taken.
  double get value => bindings.dsp_moving_average_get_value(handle);

  /// The window in samples, clamped to 1 .. the capacity.
  int get length => bindings.dsp_moving_average_get_length(handle);
  set length(int value) => bindings.dsp_moving_average_set_length(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The longest window in samples, fixed at construction.
  int get capacity => bindings.dsp_moving_average_get_capacity(handle);

  /// What is averaged; [AverageMode.bipolar] by default.
  AverageMode get mode =>
      AverageMode.fromNative(bindings.dsp_moving_average_get_mode(handle));
  set mode(AverageMode value) =>
      bindings.dsp_moving_average_set_mode(handle, value.native);

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken. Feeds
  /// the samples to the accumulation only: they count toward the next [take],
  /// but the window and [value] do not see them.
  int accumulate(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_moving_average_accumulate(handle, input.pointer, n);
  }

  /// The average, in the current mode, of every sample since the last [take],
  /// without starting over; 0 when there is none.
  double get accumulated => bindings.dsp_moving_average_get_accumulated(handle);

  /// The number of samples since the last [take].
  double get accumulatedSamples =>
      bindings.dsp_moving_average_get_accumulated_samples(handle);

  /// Returns [accumulated] and starts a new accumulation.
  double take() => bindings.dsp_moving_average_take(handle);

  /// Back to silence: forgets every sample, the accumulation too. The length,
  /// the mode and the capacity stay.
  void reset() => bindings.dsp_moving_average_reset(handle);
}

/// The generated accessors of [MinMax].
base mixin _MinMaxGenerated on DspProcessor {
  /// Takes one sample, [input]. Updates [minimum] and [maximum].
  void processSample(double input) =>
      bindings.dsp_min_max_process_sample(handle, input);

  /// Takes one sample with the given [input] and [reset]. Updates [minimum] and
  /// [maximum]; a [reset] that is not 0 (and not NaN) starts over at [input].
  void processSampleReset(double input, double reset) =>
      bindings.dsp_min_max_process_sample_reset(handle, input, reset);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [minimum] and [maximum]. Every output is optional: pass
  /// only the ones you read. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. [minimum] and [maximum] get the minimum and maximum after
  /// each sample.
  int process(
    DspBlock input, {
    DspBlock? minimum,
    DspBlock? maximum,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final written = bindings.dsp_min_max_process(
      handle,
      input.pointer,
      DspBlock.optional(n, minimum, 'minimum'),
      DspBlock.optional(n, maximum, 'maximum'),
      n,
    );
    keepAlive(minimum);
    keepAlive(maximum);
    return written;
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [reset] per sample (one value per sample), into
  /// [minimum] and [maximum]. Every output is optional: pass only the ones you
  /// read. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written.
  /// Starts over at every sample where [reset] is not 0. [minimum] and
  /// [maximum] get the minimum and maximum after each sample.
  int processReset(
    DspBlock input, {
    required DspBlock reset,
    DspBlock? minimum,
    DspBlock? maximum,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, reset, 'reset');
    final written = bindings.dsp_min_max_process_reset(
      handle,
      input.pointer,
      reset.pointer,
      DspBlock.optional(n, minimum, 'minimum'),
      DspBlock.optional(n, maximum, 'maximum'),
      n,
    );
    keepAlive(minimum);
    keepAlive(maximum);
    return written;
  }

  /// The smallest sample since the last reset.
  double get minimum => bindings.dsp_min_max_get_minimum(handle);

  /// The largest sample since the last reset.
  double get maximum => bindings.dsp_min_max_get_maximum(handle);

  /// Whether no sample has been tracked since the last reset.
  bool get isEmpty => bindings.dsp_min_max_is_empty(handle) != 0;

  /// Starts over, with no sample tracked.
  void reset() => bindings.dsp_min_max_reset(handle);
}

/// The generated accessors of [LoudnessMeter].
base mixin _LoudnessMeterGenerated on DspProcessor {
  /// The channels measured, fixed at construction.
  int get channels => bindings.dsp_loudness_meter_get_channels(handle);

  /// The weight of [channel] (from 0); 1 by default. A weight below 0 or not
  /// finite, or a channel out of range, is ignored when setting; out of range
  /// reads 0.
  double weight(int channel) => bindings.dsp_loudness_meter_get_weight(
    handle,
    checkUnsigned(channel, 'channel'),
  );

  /// Sets what [weight] reads for `channel` to `value`.
  void setWeight(int channel, double value) =>
      bindings.dsp_loudness_meter_set_weight(
        handle,
        checkUnsigned(channel, 'channel'),
        value,
      );

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken.
  /// Measures [input] as channel 0; every other channel reads as silence.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_loudness_meter_process(handle, input.pointer, n);
  }

  /// The interval periods ([interval]) that ended in the last process call.
  int get reports => bindings.dsp_loudness_meter_get_reports(handle);

  /// The momentary loudness (the last 400 ms) in LUFS.
  double get momentary => bindings.dsp_loudness_meter_get_momentary(handle);

  /// The short-term loudness (the last 3 s) in LUFS.
  double get shortTerm => bindings.dsp_loudness_meter_get_short_term(handle);

  /// The highest momentary loudness since the last reset, in LUFS.
  double get maxMomentary =>
      bindings.dsp_loudness_meter_get_max_momentary(handle);

  /// The highest short-term loudness since the last reset, in LUFS.
  double get maxShortTerm =>
      bindings.dsp_loudness_meter_get_max_short_term(handle);

  /// The gated integrated loudness since the last reset, in LUFS; -200 while no
  /// block has passed the gates.
  double get integrated => bindings.dsp_loudness_meter_get_integrated(handle);

  /// The loudness range in LU since the last reset.
  double get loudnessRange =>
      bindings.dsp_loudness_meter_get_loudness_range(handle);

  /// The sample peak in dBFS of [channel] counted from 1, or with 0 (or a
  /// channel out of range) the highest of all channels.
  double peak(int channel) => bindings.dsp_loudness_meter_get_peak(
    handle,
    checkUnsigned(channel, 'channel'),
  );

  /// The true peak in dBTP of [channel] counted from 1, or with 0 (or a channel
  /// out of range) the highest of all channels.
  double truePeak(int channel) => bindings.dsp_loudness_meter_get_true_peak(
    handle,
    checkUnsigned(channel, 'channel'),
  );

  /// The 400 ms blocks above the absolute gate since the last reset.
  int get gatedBlocks => bindings.dsp_loudness_meter_get_gated_blocks(handle);

  /// The reporting interval in ms ([reports]); 0 (the default), a negative
  /// value or NaN turns it off.
  double get interval => bindings.dsp_loudness_meter_get_interval(handle);
  set interval(double value) =>
      bindings.dsp_loudness_meter_set_interval(handle, value);

  /// Starts over: clears the windows, the integrated loudness, the loudness
  /// range, the maxima and the peaks. The weights, the interval and the filter
  /// memory stay.
  void reset() => bindings.dsp_loudness_meter_reset(handle);
}

/// The generated accessors of [PitchTracker].
base mixin _PitchTrackerGenerated on DspProcessor {
  /// The analysis buffer in samples, rounded down to a power of two within 128
  /// .. 4096; 2048 by default. The lowest pitch a size finds is the sample rate
  /// over `size / 2 - 1`.
  int get size => bindings.dsp_pitch_tracker_get_size(handle);
  set size(int value) => bindings.dsp_pitch_tracker_set_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The time between analyses in samples, within 16 .. 4096; 512 by default.
  int get period => bindings.dsp_pitch_tracker_get_period(handle);
  set period(int value) => bindings.dsp_pitch_tracker_set_period(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The lowest pitch reported, in Hz; 40 by default. A value at or below 0, or
  /// not finite, is ignored.
  double get minFrequency =>
      bindings.dsp_pitch_tracker_get_min_frequency(handle);
  set minFrequency(double value) =>
      bindings.dsp_pitch_tracker_set_min_frequency(handle, value);

  /// The highest pitch reported, in Hz; 4000 by default. A value at or below 0,
  /// or not finite, is ignored.
  double get maxFrequency =>
      bindings.dsp_pitch_tracker_get_max_frequency(handle);
  set maxFrequency(double value) =>
      bindings.dsp_pitch_tracker_set_max_frequency(handle, value);

  /// The gate: an analysis whose peak amplitude is below this reports nothing;
  /// 0.01 by default. Below 0 is 0.
  double get threshold => bindings.dsp_pitch_tracker_get_threshold(handle);
  set threshold(double value) =>
      bindings.dsp_pitch_tracker_set_threshold(handle, value);

  /// How strict the analysis is about what counts as periodic, 0 .. 1 (lower is
  /// stricter); 0.15 by default.
  double get tolerance => bindings.dsp_pitch_tracker_get_tolerance(handle);
  set tolerance(double value) =>
      bindings.dsp_pitch_tracker_set_tolerance(handle, value);

  /// The peak amplitude whose crossing from below is an onset; 0.1 by default,
  /// 0 turns amplitude onsets off.
  double get onsetAmplitude =>
      bindings.dsp_pitch_tracker_get_onset_amplitude(handle);
  set onsetAmplitude(double value) =>
      bindings.dsp_pitch_tracker_set_onset_amplitude(handle, value);

  /// The distance in semitones from the current note's pitch that is an onset;
  /// 1 by default, 0 turns pitch onsets off.
  double get onsetPitch => bindings.dsp_pitch_tracker_get_onset_pitch(handle);
  set onsetPitch(double value) =>
      bindings.dsp_pitch_tracker_set_onset_pitch(handle, value);

  /// The shortest time between two onsets in samples; 2048 by default.
  int get onsetPeriod => bindings.dsp_pitch_tracker_get_onset_period(handle);
  set onsetPeriod(int value) => bindings.dsp_pitch_tracker_set_onset_period(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken. An
  /// analysis runs every [period] samples; [analyses] then says how many ran in
  /// this call.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_pitch_tracker_process(handle, input.pointer, n);
  }

  /// The analyses the last process call ran.
  int get analyses => bindings.dsp_pitch_tracker_get_analyses(handle);

  /// The analyses of the last process call that passed the gate ([threshold]).
  int get reports => bindings.dsp_pitch_tracker_get_reports(handle);

  /// The analyses of the last process call that found a pitch.
  int get pitches => bindings.dsp_pitch_tracker_get_pitches(handle);

  /// The onsets the last process call found.
  int get onsets => bindings.dsp_pitch_tracker_get_onsets(handle);

  /// The pitch of the last analysis that found one, in Hz; 0 before any.
  double get frequency => bindings.dsp_pitch_tracker_get_frequency(handle);

  /// How periodic the last pitch found was: 0 .. 1, 1 the clearest.
  double get clarity => bindings.dsp_pitch_tracker_get_clarity(handle);

  /// The peak amplitude of the last analysis that passed the gate; 0 before
  /// any.
  double get amplitude => bindings.dsp_pitch_tracker_get_amplitude(handle);

  /// Whether the last analysis found a pitch.
  bool get isVoiced => bindings.dsp_pitch_tracker_is_voiced(handle) != 0;

  /// The pitch at the last onset in Hz; 0 when it had none.
  double get onsetFrequency =>
      bindings.dsp_pitch_tracker_get_onset_frequency(handle);

  /// The peak amplitude at the last onset.
  double get onsetPeak => bindings.dsp_pitch_tracker_get_onset_peak(handle);

  /// How far the centre of the analysis buffer lies behind the sample that
  /// completes it: [size] / 2 samples.
  int get latency => bindings.dsp_pitch_tracker_get_latency(handle);

  /// Starts over: silence in the history, the next analysis a whole period
  /// away, no values, no current note. The settings stay.
  void reset() => bindings.dsp_pitch_tracker_reset(handle);
}

/// The generated accessors of [SampleCapture].
base mixin _SampleCaptureGenerated on DspProcessor {
  /// Which samples a full store keeps; [CaptureMode.last] by default. Setting
  /// it keeps what is stored.
  CaptureMode get mode =>
      CaptureMode.fromNative(bindings.dsp_sample_capture_get_mode(handle));
  set mode(CaptureMode value) =>
      bindings.dsp_sample_capture_set_mode(handle, value.native);

  /// Takes one sample, [input]. Stores it.
  void processSample(double input) =>
      bindings.dsp_sample_capture_process_sample(handle, input);

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken.
  /// Stores every sample, or those at [indices] of each 128-sample block.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_sample_capture_process(handle, input.pointer, n);
  }

  /// How many samples are held, at most [capacity].
  int get size => bindings.dsp_sample_capture_get_size(handle);

  /// How many samples the store holds when full, fixed at construction.
  int get capacity => bindings.dsp_sample_capture_get_capacity(handle);

  /// Whether [size] has reached [capacity]. In [CaptureMode.first] the store
  /// then ignores new samples.
  bool get isFull => bindings.dsp_sample_capture_is_full(handle) != 0;

  /// Held sample [index], 0 the oldest; 0 past [size].
  double sample(int index) => bindings.dsp_sample_capture_get_sample(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// The held samples, oldest first.
  Float32List samples() => readFloatList(
    (out, capacity) =>
        bindings.dsp_sample_capture_get_samples(handle, out, capacity),
  );

  /// Empties the store; the capacity, the mode and the indices stay.
  void clear() => bindings.dsp_sample_capture_clear(handle);
}

/// The generated accessors of [LevelMeter].
base mixin _LevelMeterGenerated on DspProcessor {
  /// Takes one sample, [input]. Returns whether a window ends on [input].
  bool processSample(double input) =>
      bindings.dsp_level_meter_process_sample(handle, input) != 0;

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken.
  /// [reports] then says how many windows ended in it.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_level_meter_process(handle, input.pointer, n);
  }

  /// Windows that ended in the last process call.
  int get reports => bindings.dsp_level_meter_get_reports(handle);

  /// Shows [amplitude] now, as if a window with that value had just ended: it
  /// goes through the ballistics and the hold, and turns the clip indicator on
  /// above 1. NaN is ignored.
  void setLevel(double amplitude) =>
      bindings.dsp_level_meter_set(handle, amplitude);

  /// As [setLevel], from a reading in dB, the offset included.
  void setLevelDb(double db) => bindings.dsp_level_meter_set_db(handle, db);

  /// The level after the ballistics, as an amplitude.
  double get level => bindings.dsp_level_meter_get_level(handle);

  /// The level in dB, the offset included; -200 for silence.
  double get levelDb => bindings.dsp_level_meter_get_level_db(handle);

  /// The held peak, as an amplitude.
  double get peakHold => bindings.dsp_level_meter_get_peak_hold(handle);

  /// The held peak in dB, the offset included; -200 for silence.
  double get peakHoldDb => bindings.dsp_level_meter_get_peak_hold_db(handle);

  /// Whether a sample above 1 in magnitude came by since the last [clear].
  bool get isClipped => bindings.dsp_level_meter_is_clipped(handle) != 0;

  /// Turns the clip indicator off and drops the held peak to the level.
  void clear() => bindings.dsp_level_meter_clear(handle);

  /// Back to silence: the level, the hold, the clip indicator and the window
  /// being measured. The settings stay.
  void reset() => bindings.dsp_level_meter_reset(handle);

  /// What one window is worth; [LevelDetector.peak] by default. Applies from
  /// the next window end.
  LevelDetector get detector =>
      LevelDetector.fromNative(bindings.dsp_level_meter_get_detector(handle));
  set detector(LevelDetector value) =>
      bindings.dsp_level_meter_set_detector(handle, value.native);

  /// The update interval, the length of a window, in ms; 20 by default. Below
  /// one sample is one sample; NaN is ignored.
  double get interval => bindings.dsp_level_meter_get_interval(handle);
  set interval(double value) =>
      bindings.dsp_level_meter_set_interval(handle, value);

  /// The attack time in ms, the time constant of a rising level; 0 (jump) by
  /// default. Negative or NaN is 0.
  double get attack => bindings.dsp_level_meter_get_attack(handle);
  set attack(double value) =>
      bindings.dsp_level_meter_set_attack(handle, value);

  /// The release time in ms, the time constant of a falling level; 0 (jump) by
  /// default. Negative or NaN is 0.
  double get release => bindings.dsp_level_meter_get_release(handle);
  set release(double value) =>
      bindings.dsp_level_meter_set_release(handle, value);

  /// How long the held peak stays, in ms; 0 (the held peak is the level) by
  /// default. Negative or NaN is 0.
  double get hold => bindings.dsp_level_meter_get_hold(handle);
  set hold(double value) => bindings.dsp_level_meter_set_hold(handle, value);

  /// The reference level in dBFS that reads 0 dB; 0 by default.
  double get offset => bindings.dsp_level_meter_get_offset(handle);
  set offset(double value) =>
      bindings.dsp_level_meter_set_offset(handle, value);

  /// Sets the attack, release and offset of a standard meter.
  void setBallistics(LevelBallistics standard) =>
      bindings.dsp_level_meter_set_ballistics(handle, standard.native);
}

/// The generated accessors of [ScopeCapture].
base mixin _ScopeCaptureGenerated on DspProcessor {
  /// The points a trace has, clamped to 2 .. [capacity]; 128 (or the capacity
  /// when that is smaller) by default. A change drops the trace being captured.
  int get size => bindings.dsp_scope_capture_get_size(handle);
  set size(int value) => bindings.dsp_scope_capture_set_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The samples a point stands for, clamped to 2 .. 8192; 256 by default. A
  /// change drops the trace being captured.
  int get period => bindings.dsp_scope_capture_get_period(handle);
  set period(int value) => bindings.dsp_scope_capture_set_period(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The wait between the end of a trace and the trigger, in ms; 0 by default.
  /// Below 0 is 0; NaN is ignored.
  double get delay => bindings.dsp_scope_capture_get_delay(handle);
  set delay(double value) =>
      bindings.dsp_scope_capture_set_delay(handle, value);

  /// When a new trace starts after the delay; [ScopeTrigger.none] by default.
  ScopeTrigger get trigger =>
      ScopeTrigger.fromNative(bindings.dsp_scope_capture_get_trigger(handle));
  set trigger(ScopeTrigger value) =>
      bindings.dsp_scope_capture_set_trigger(handle, value.native);

  /// The level [ScopeTrigger.up] and [ScopeTrigger.down] watch for. NaN is
  /// ignored.
  double get level => bindings.dsp_scope_capture_get_level(handle);
  set level(double value) =>
      bindings.dsp_scope_capture_set_level(handle, value);

  /// The most points a trace has, fixed at construction.
  int get capacity => bindings.dsp_scope_capture_get_capacity(handle);

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken.
  /// Captures the samples as waveform points.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_scope_capture_process(handle, input.pointer, n);
  }

  /// Takes [length] samples of [x] and [y] (by default as many as [x] holds).
  /// Every block must hold at least [length] samples. Returns the number of
  /// samples taken. Captures [x] and [y] as X/Y points.
  int processXy({required DspBlock x, required DspBlock y, int? length}) {
    final n = DspBlock.span(length, x);
    DspBlock.check(n, y, 'y');
    return bindings.dsp_scope_capture_process_xy(
      handle,
      x.pointer,
      y.pointer,
      n,
    );
  }

  /// Drops the trace being captured; the next one starts from the trigger,
  /// without the delay. Finished traces stay.
  void restart() => bindings.dsp_scope_capture_restart(handle);

  /// How many traces have finished.
  int get traces => bindings.dsp_scope_capture_get_traces(handle);
}

/// The generated accessors of [SpectrumAnalyzer].
base mixin _SpectrumAnalyzerGenerated on DspProcessor {
  /// The FFT size: the power of two at or above the value set, 16 ..
  /// [capacity]; 4096 (or the capacity when that is smaller) by default.
  /// Applies from the next frame.
  int get size => bindings.dsp_spectrum_analyzer_get_size(handle);
  set size(int value) => bindings.dsp_spectrum_analyzer_set_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The update interval in ms, held to 10 .. 2000; 20 by default. NaN is
  /// ignored.
  double get interval => bindings.dsp_spectrum_analyzer_get_interval(handle);
  set interval(double value) =>
      bindings.dsp_spectrum_analyzer_set_interval(handle, value);

  /// What the bins hold; [SpectrumMode.amplitude] by default. Applies from the
  /// next frame.
  SpectrumMode get mode =>
      SpectrumMode.fromNative(bindings.dsp_spectrum_analyzer_get_mode(handle));
  set mode(SpectrumMode value) =>
      bindings.dsp_spectrum_analyzer_set_mode(handle, value.native);

  /// The largest FFT size, fixed at construction.
  int get capacity => bindings.dsp_spectrum_analyzer_get_capacity(handle);

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken.
  /// Finishes a frame at every [interval].
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_spectrum_analyzer_process(handle, input.pointer, n);
  }

  /// Forgets the samples taken in and starts the interval again. Finished
  /// frames stay.
  void reset() => bindings.dsp_spectrum_analyzer_reset(handle);

  /// How many frames have finished.
  int get frames => bindings.dsp_spectrum_analyzer_get_frames(handle);
}

/// The generated accessors of [PlotData].
base mixin _PlotDataGenerated on DspProcessor {
  /// The subplots, fixed at construction.
  int get plots => bindings.dsp_plot_data_get_plots(handle);

  /// The most values a subplot stores, fixed at construction.thread.
  int get capacity => bindings.dsp_plot_data_get_capacity(handle);

  /// The values each subplot shows, clamped to 1 .. [capacity]; 4 (or the
  /// capacity when that is smaller) by default.
  int get points => bindings.dsp_plot_data_get_points(handle);
  set points(int value) =>
      bindings.dsp_plot_data_set_points(handle, checkUnsigned(value, 'value'));

  /// The samples a signal frame ([process]) takes in; 0 (the default) is
  /// [points].
  int get frameSize => bindings.dsp_plot_data_get_frame_size(handle);
  set frameSize(int value) => bindings.dsp_plot_data_set_frame_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The signal frames a second, 0.1 .. 1000; 15 by default. NaN is ignored.
  double get frameRate => bindings.dsp_plot_data_get_frame_rate(handle);
  set frameRate(double value) =>
      bindings.dsp_plot_data_set_frame_rate(handle, value);

  /// Stored value [index] of subplot [plot], unfiltered; 0 outside the plot.
  double value(int plot, int index) => bindings.dsp_plot_data_get_value(
    handle,
    checkUnsigned(plot, 'plot'),
    checkUnsigned(index, 'index'),
  );

  /// Sets the horizontal axis of subplot [plot]; NaN leaves an end as it is.
  void setDomain(
    int plot, {
    required double start,
    required double end,
    required PlotScale scale,
  }) => bindings.dsp_plot_data_set_domain(
    handle,
    checkUnsigned(plot, 'plot'),
    start,
    end,
    scale.native,
  );

  /// Sets the vertical axis of subplot [plot]; NaN leaves an end as it is.
  void setRange(
    int plot, {
    required double start,
    required double end,
    required PlotScale scale,
  }) => bindings.dsp_plot_data_set_range(
    handle,
    checkUnsigned(plot, 'plot'),
    start,
    end,
    scale.native,
  );

  /// Where the vertical axis of subplot [plot] crosses the horizontal one.
  double xOrigin(int plot) =>
      bindings.dsp_plot_data_get_x_origin(handle, checkUnsigned(plot, 'plot'));

  /// Sets what [xOrigin] reads for `plot` to `value`.
  void setXOrigin(int plot, double value) => bindings
      .dsp_plot_data_set_x_origin(handle, checkUnsigned(plot, 'plot'), value);

  /// Where the horizontal axis of subplot [plot] crosses the vertical one.
  double yOrigin(int plot) =>
      bindings.dsp_plot_data_get_y_origin(handle, checkUnsigned(plot, 'plot'));

  /// Sets what [yOrigin] reads for `plot` to `value`.
  void setYOrigin(int plot, double value) => bindings
      .dsp_plot_data_set_y_origin(handle, checkUnsigned(plot, 'plot'), value);

  /// Whether subplot [plot] shows its values as they are or in decibels;
  /// [PlotFilter.none] by default.
  PlotFilter filter(int plot) => PlotFilter.fromNative(
    bindings.dsp_plot_data_get_filter(handle, checkUnsigned(plot, 'plot')),
  );

  /// Sets what [filter] reads for `plot` to `filter`.
  void setFilter(int plot, PlotFilter filter) =>
      bindings.dsp_plot_data_set_filter(
        handle,
        checkUnsigned(plot, 'plot'),
        filter.native,
      );

  /// Sets the part of a sample buffer subplot [plot] shows: [channel] from
  /// [startMs], up to [endMs] when that is past the start, else to the end of
  /// the buffer, at the buffer's own rate.
  void setRegion(int plot, int channel, double startMs, double endMs) =>
      bindings.dsp_plot_data_set_region(
        handle,
        checkUnsigned(plot, 'plot'),
        checkUnsigned(channel, 'channel'),
        startMs,
        endMs,
      );

  /// The buffer channel subplot [plot] shows ([setRegion]).
  int regionChannel(int plot) => bindings.dsp_plot_data_get_region_channel(
    handle,
    checkUnsigned(plot, 'plot'),
  );

  /// Where in the buffer subplot [plot] starts, in ms ([setRegion]).
  double regionStart(int plot) => bindings.dsp_plot_data_get_region_start(
    handle,
    checkUnsigned(plot, 'plot'),
  );

  /// Where in the buffer subplot [plot] ends, in ms ([setRegion]).
  double regionEnd(int plot) => bindings.dsp_plot_data_get_region_end(
    handle,
    checkUnsigned(plot, 'plot'),
  );

  /// Drops the signal frame of subplot [plot] being collected.
  void restart(int plot) =>
      bindings.dsp_plot_data_restart(handle, checkUnsigned(plot, 'plot'));

  /// Publishes the subplots for [acquire] when anything changed since the last
  /// publish; returns whether it did.
  bool publish() => bindings.dsp_plot_data_publish(handle) != 0;

  /// How many frames have been published.
  int get frames => bindings.dsp_plot_data_get_frames(handle);
}
