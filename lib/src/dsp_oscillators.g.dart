// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_oscillators.h of the pinned engine.

part of 'dsp_oscillators.dart';

/// The generated accessors of [Phasor].
base mixin _PhasorGenerated on DspProcessor {
  /// Hold a new frequency until the ramp wraps. Off by default.
  bool get syncUpdate => bindings.dsp_phasor_get_sync_update(handle) != 0;
  set syncUpdate(bool value) =>
      bindings.dsp_phasor_set_sync_update(handle, value ? 1 : 0);

  /// Take the frequency of the next block at once, even with sync update on.
  void update() => bindings.dsp_phasor_update(handle);

  /// The phase the next sample will have, in 0 .. 1. Setting it jumps there
  /// now, wrapped into 0 .. 1.
  double get phase => bindings.dsp_phasor_get_phase(handle);
  set phase(double value) => bindings.dsp_phasor_set_phase(handle, value);

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] fixed for the call, into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(DspBlock output, {required double frequency, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_phasor_process(handle, frequency, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_process_signal(
      handle,
      frequency.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Cycle].
base mixin _CycleGenerated on DspProcessor {
  /// Go back to the built-in cosine table.
  void cosine() => bindings.dsp_cycle_cosine(handle);

  /// The number of points in the table in use.
  int get tableSize => bindings.dsp_cycle_get_table_size(handle);

  /// Set the running phase now, wrapped into 0..1.
  void reset(double phase) => bindings.dsp_cycle_reset(handle, phase);

  /// The running phase the next sample starts from, without the phase input.
  double get phase => bindings.dsp_cycle_get_phase(handle);

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] and [phase] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written. A frequency in Hz and a
  /// phase offset in cycles, both constant.
  int process(
    DspBlock output, {
    required double frequency,
    required double phase,
    int? length,
  }) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_cycle_process(
      handle,
      frequency,
      phase,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), with [phase] fixed
  /// for the call, into [output]. Every block must hold at least [length]
  /// samples, and an output may be an input block (in place). Returns the
  /// number of samples written.
  int processFrequency(
    DspBlock output, {
    required DspBlock frequency,
    required double phase,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_cycle_process_frequency(
      handle,
      frequency.pointer,
      phase,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), with [frequency] fixed for the
  /// call, into [output]. Every block must hold at least [length] samples, and
  /// an output may be an input block (in place). Returns the number of samples
  /// written.
  int processPhase(
    DspBlock output, {
    required double frequency,
    required DspBlock phase,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_cycle_process_phase(
      handle,
      frequency,
      phase.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] and [phase] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock phase,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, phase, 'phase');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_cycle_process_signal(
      handle,
      frequency.pointer,
      phase.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [BlSaw].
base mixin _BlSawGenerated on DspProcessor {
  /// The phase the next sample will have, in 0 .. 1. Setting it jumps there
  /// now, wrapped into 0 .. 1.
  double get phase => bindings.dsp_bl_saw_get_phase(handle);
  set phase(double value) => bindings.dsp_bl_saw_set_phase(handle, value);

  /// The level a sync signal must rise across to reset the phase. 0.5 by
  /// default.
  double get syncThreshold => bindings.dsp_bl_saw_get_sync_threshold(handle);
  set syncThreshold(double value) =>
      bindings.dsp_bl_saw_set_sync_threshold(handle, value);

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] fixed for the call, into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(DspBlock output, {required double frequency, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_bl_saw_process(handle, frequency, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_saw_process_signal(
      handle,
      frequency.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] and [sync] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSync(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock sync,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, sync, 'sync');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_saw_process_sync(
      handle,
      frequency.pointer,
      sync.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [BlRect].
base mixin _BlRectGenerated on DspProcessor {
  /// The pulse width used while none is passed per sample. 0.5 by default.
  double get width => bindings.dsp_bl_rect_get_width(handle);
  set width(double value) => bindings.dsp_bl_rect_set_width(handle, value);

  /// The phase the next sample will have, in 0 .. 1. Setting it jumps there
  /// now, wrapped into 0 .. 1.
  double get phase => bindings.dsp_bl_rect_get_phase(handle);
  set phase(double value) => bindings.dsp_bl_rect_set_phase(handle, value);

  /// The level a sync signal must rise across to reset the phase; 0.5 by
  /// default.
  double get syncThreshold => bindings.dsp_bl_rect_get_sync_threshold(handle);
  set syncThreshold(double value) =>
      bindings.dsp_bl_rect_set_sync_threshold(handle, value);

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] fixed for the call, into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(DspBlock output, {required double frequency, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_bl_rect_process(handle, frequency, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. A
  /// per-sample frequency at the set width.
  int processFrequency(
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_rect_process_frequency(
      handle,
      frequency.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] and [width] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written. A
  /// per-sample frequency and width.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock width,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, width, 'width');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_rect_process_signal(
      handle,
      frequency.pointer,
      width.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency], [width] and [sync] per sample (one value per sample),
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written.
  int processSync(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock width,
    required DspBlock sync,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, width, 'width');
    DspBlock.check(n, sync, 'sync');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_rect_process_sync(
      handle,
      frequency.pointer,
      width.pointer,
      sync.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [BlTri].
base mixin _BlTriGenerated on DspProcessor {
  /// The duty cycle used while none is passed per sample. 0.5 by default.
  double get duty => bindings.dsp_bl_tri_get_duty(handle);
  set duty(double value) => bindings.dsp_bl_tri_set_duty(handle, value);

  /// The phase the next sample will have, in 0 .. 1. Setting it jumps there
  /// now, wrapped into 0 .. 1.
  double get phase => bindings.dsp_bl_tri_get_phase(handle);
  set phase(double value) => bindings.dsp_bl_tri_set_phase(handle, value);

  /// The level a sync signal must rise across to reset the phase; 0.5 by
  /// default.
  double get syncThreshold => bindings.dsp_bl_tri_get_sync_threshold(handle);
  set syncThreshold(double value) =>
      bindings.dsp_bl_tri_set_sync_threshold(handle, value);

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] fixed for the call, into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(DspBlock output, {required double frequency, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_bl_tri_process(handle, frequency, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. A
  /// per-sample frequency at the set duty.
  int processFrequency(
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_tri_process_frequency(
      handle,
      frequency.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] and [duty] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written. A
  /// per-sample frequency and duty.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock duty,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, duty, 'duty');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_tri_process_signal(
      handle,
      frequency.pointer,
      duty.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency], [duty] and [sync] per sample (one value per sample),
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written.
  int processSync(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock duty,
    required DspBlock sync,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, duty, 'duty');
    DspBlock.check(n, sync, 'sync');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bl_tri_process_sync(
      handle,
      frequency.pointer,
      duty.pointer,
      sync.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PinkNoise].
base mixin _PinkNoiseGenerated on DspProcessor {
  /// Restart the sequence from `seed` and clear the filter: the next samples
  /// are those of a new generator with this seed.
  void seed(int seed) =>
      bindings.dsp_pink_noise_seed(handle, checkUnsigned(seed, 'seed'));

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_pink_noise_process(handle, output.pointer, n);
  }
}

/// The generated accessors of [BandLimitedRandom].
base mixin _BandLimitedRandomGenerated on DspProcessor {
  /// Restart the sequence from `seed`; the output goes back to 0.
  void seed(int seed) => bindings.dsp_band_limited_random_seed(
    handle,
    checkUnsigned(seed, 'seed'),
  );

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [frequency] fixed for the call, into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. A new random value every 1 /
  /// frequency seconds, with lines in between.
  int process(DspBlock output, {required double frequency, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_band_limited_random_process(
      handle,
      frequency,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_band_limited_random_process_signal(
      handle,
      frequency.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Click].
base mixin _ClickGenerated on DspProcessor {
  /// Copies [values] as the waveform, at most 256 of them (the rest is
  /// dropped). An empty list goes back to the unit impulse.
  void setWaveform(List<double> values) {
    withFloats(values, (p) => bindings.dsp_click_set(handle, p, values.length));
  }

  /// How many samples the waveform has: 1 .. 256.
  int get length => bindings.dsp_click_get_length(handle);

  /// Sample `index` of the waveform, or 0 past its end.
  double value(int index) =>
      bindings.dsp_click_get_value(handle, checkUnsigned(index, 'index'));

  /// Play the waveform, times `scale`, from the start of the next process call.
  void trigger(double scale) => bindings.dsp_click_trigger(handle, scale);

  /// Stop playing and forget a pending trigger. The waveform stays.
  void reset() => bindings.dsp_click_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Plays only what [trigger] starts.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_click_process(handle, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [triggers] holds),
  /// reading [triggers] per sample (one value per sample), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written. A block also
  /// triggered at every 0 to non-zero step of `triggers`.
  int processSignal(
    DspBlock output, {
    required DspBlock triggers,
    int? length,
  }) {
    final n = DspBlock.span(length, triggers);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_click_process_signal(
      handle,
      triggers.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PulseTrain].
base mixin _PulseTrainGenerated on DspProcessor {
  /// The period in ms; 0 or less stops the train. 1000 by default.
  double get interval => bindings.dsp_pulse_train_get_interval(handle);
  set interval(double value) =>
      bindings.dsp_pulse_train_set_interval(handle, value);

  /// The part of the period at 1, 0..1. 0.5 by default.
  double get width => bindings.dsp_pulse_train_get_width(handle);
  set width(double value) => bindings.dsp_pulse_train_set_width(handle, value);

  /// The onset delay as a fraction of the period, wrapped into 0..1. 0 by
  /// default.
  double get phase => bindings.dsp_pulse_train_get_phase(handle);
  set phase(double value) => bindings.dsp_pulse_train_set_phase(handle, value);

  /// Whether an interval change waits for the start of the next cycle; off by
  /// default.
  bool get deferInterval =>
      bindings.dsp_pulse_train_get_defer_interval(handle) != 0;
  set deferInterval(bool value) =>
      bindings.dsp_pulse_train_set_defer_interval(handle, value ? 1 : 0);

  /// Start the on part at the first sample of the next process call.
  void trigger() => bindings.dsp_pulse_train_trigger(handle);

  /// Back to the state after construction; keeps the settings.
  void reset() => bindings.dsp_pulse_train_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [onsets]. [onsets] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. [onsets]
  /// gets 1 at every onset sample and 0 elsewhere: a sample at 1 after one at
  /// 0, or the first sample after [trigger].
  int process(DspBlock output, {DspBlock? onsets, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_pulse_train_process(
      handle,
      output.pointer,
      DspBlock.optional(n, onsets, 'onsets'),
      n,
    );
    keepAlive(onsets);
    return written;
  }

  /// Produces [length] samples (by default as many as [interval] holds),
  /// reading [interval] per sample (one value per sample), into [output] and
  /// [onsets]. [onsets] is optional: pass it only to read it. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written. A per-sample interval in
  /// ms, at the set width and phase.
  int processInterval(
    DspBlock output, {
    required DspBlock interval,
    DspBlock? onsets,
    int? length,
  }) {
    final n = DspBlock.span(length, interval);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_pulse_train_process_interval(
      handle,
      interval.pointer,
      output.pointer,
      DspBlock.optional(n, onsets, 'onsets'),
      n,
    );
    keepAlive(onsets);
    return written;
  }

  /// Produces [length] samples (by default as many as [interval] holds),
  /// reading [interval], [width] and [phase] per sample (one value per sample),
  /// into [output] and [onsets]. [onsets] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. A
  /// per-sample interval, width and phase.
  int processSignal(
    DspBlock output, {
    required DspBlock interval,
    required DspBlock width,
    required DspBlock phase,
    DspBlock? onsets,
    int? length,
  }) {
    final n = DspBlock.span(length, interval);
    DspBlock.check(n, width, 'width');
    DspBlock.check(n, phase, 'phase');
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_pulse_train_process_signal(
      handle,
      interval.pointer,
      width.pointer,
      phase.pointer,
      output.pointer,
      DspBlock.optional(n, onsets, 'onsets'),
      n,
    );
    keepAlive(onsets);
    return written;
  }
}

/// The generated accessors of [Kink].
base mixin _KinkGenerated on DspProcessor {
  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), with [slope] fixed for the
  /// call, into [output]. Every block must hold at least [length] samples, and
  /// an output may be an input block (in place). Returns the number of samples
  /// written.
  int process(
    DspBlock output, {
    required DspBlock phase,
    required double slope,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_kink_process(
      handle,
      phase.pointer,
      slope,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] and [slope] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock phase,
    required DspBlock slope,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, slope, 'slope');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_kink_process_signal(
      handle,
      phase.pointer,
      slope.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [OscillatorBank].
base mixin _OscillatorBankGenerated on DspProcessor {
  /// The most oscillators the bank runs, fixed at construction.
  int get capacity => bindings.dsp_oscillator_bank_get_capacity(handle);

  /// The oscillators that run, 0 .. size - 1; clamped to 1 .. [capacity], which
  /// it starts at.
  int get size => bindings.dsp_oscillator_bank_get_size(handle);
  set size(int value) => bindings.dsp_oscillator_bank_set_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The samples a new frequency ramps over; 0 or 1 jumps.
  int get frequencySmoothing =>
      bindings.dsp_oscillator_bank_get_frequency_smoothing(handle);
  set frequencySmoothing(int value) =>
      bindings.dsp_oscillator_bank_set_frequency_smoothing(
        handle,
        checkUnsigned(value, 'value'),
      );

  /// The samples a new magnitude ramps over; 0 or 1 jumps.
  int get magnitudeSmoothing =>
      bindings.dsp_oscillator_bank_get_magnitude_smoothing(handle);
  set magnitudeSmoothing(int value) =>
      bindings.dsp_oscillator_bank_set_magnitude_smoothing(
        handle,
        checkUnsigned(value, 'value'),
      );

  /// Hold values sent per sample until the next index 0.
  bool get frameSync =>
      bindings.dsp_oscillator_bank_get_frame_sync(handle) != 0;
  set frameSync(bool value) =>
      bindings.dsp_oscillator_bank_set_frame_sync(handle, value ? 1 : 0);

  /// Whether the bank reads its table between points, fixed at construction.
  bool get interpolating =>
      bindings.dsp_oscillator_bank_get_interpolating(handle) != 0;

  /// The points in the table, a power of two in 2 .. 65536 (a size set is
  /// rounded to one). Setting it goes back to the sine.
  int get tableSize => bindings.dsp_oscillator_bank_get_table_size(handle);
  set tableSize(int value) => bindings.dsp_oscillator_bank_set_table_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Copies [samples] as the table in place of the sine: the first [tableSize]
  /// samples are used, missing ones are 0. An empty list goes back to the sine.
  /// Allocates when the table is larger than any this bank had before, so call
  /// it at a new size off a real-time loop.
  void setTable(List<double> samples) {
    withFloats(
      samples,
      (p) => bindings.dsp_oscillator_bank_set_table(handle, p, samples.length),
    );
  }

  /// Whether the table is one from [setTable] rather than the sine.
  bool get customTable =>
      bindings.dsp_oscillator_bank_get_custom_table(handle) != 0;

  /// Oscillator [index] ramps to [frequency] (Hz) and [magnitude]. An index at
  /// or past the capacity is ignored, here and in the other per-oscillator
  /// calls.
  void setOscillator(int index, double frequency, double magnitude) =>
      bindings.dsp_oscillator_bank_set(
        handle,
        checkUnsigned(index, 'index'),
        frequency,
        magnitude,
      );

  /// The frequency in Hz of oscillator [index] as it is now, mid-ramp included;
  /// 0 past the capacity. Setting it ramps there over [frequencySmoothing]
  /// samples; an index past the capacity is ignored.
  double frequency(int index) => bindings.dsp_oscillator_bank_get_frequency(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Sets what [frequency] reads for `index` to `frequency`.
  void setFrequency(int index, double frequency) =>
      bindings.dsp_oscillator_bank_set_frequency(
        handle,
        checkUnsigned(index, 'index'),
        frequency,
      );

  /// The magnitude (amplitude) of oscillator [index] as it is now, mid-ramp
  /// included; 0 past the capacity. Setting it ramps there over
  /// [magnitudeSmoothing] samples; an index past the capacity is ignored.
  double magnitude(int index) => bindings.dsp_oscillator_bank_get_magnitude(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Sets what [magnitude] reads for `index` to `magnitude`.
  void setMagnitude(int index, double magnitude) =>
      bindings.dsp_oscillator_bank_set_magnitude(
        handle,
        checkUnsigned(index, 'index'),
        magnitude,
      );

  /// The running phase of oscillator [index], in cycles; 0 past the capacity.
  /// Setting it jumps there, wrapped into 0 .. 1.
  double phase(int index) => bindings.dsp_oscillator_bank_get_phase(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Sets what [phase] reads for `index` to `phase`.
  void setPhase(int index, double phase) =>
      bindings.dsp_oscillator_bank_set_phase(
        handle,
        checkUnsigned(index, 'index'),
        phase,
      );

  /// Every oscillator from `first` on ramps to magnitude 0.
  void fadeFrom(int first) => bindings.dsp_oscillator_bank_fade_from(
    handle,
    checkUnsigned(first, 'first'),
  );

  /// Every frequency and magnitude to 0 at once. Phases stay.
  void clear() => bindings.dsp_oscillator_bank_clear(handle);

  /// Every magnitude to 0 at once. Frequencies stay.
  void silence() => bindings.dsp_oscillator_bank_silence(handle);

  /// Clear, and every phase back to 0.
  void reset() => bindings.dsp_oscillator_bank_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written. A
  /// block with the oscillators as they are set.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_oscillator_bank_process(handle, output.pointer, n);
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency], [magnitude], [phase] and [index] per sample (one
  /// value per sample), into [output]. [phase] is optional: leave it out for
  /// none. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written. At
  /// sample i oscillator `index[i]` gets `frequency[i]` and `magnitude[i]`, and
  /// with [frameSync] `phase[i]`; without [phase] the phases run on through a
  /// frame.
  int processSignal(
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock magnitude,
    DspBlock? phase,
    required DspBlock index,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, magnitude, 'magnitude');
    DspBlock.check(n, index, 'index');
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_oscillator_bank_process_signal(
      handle,
      frequency.pointer,
      magnitude.pointer,
      DspBlock.optional(n, phase, 'phase'),
      index.pointer,
      output.pointer,
      n,
    );
    keepAlive(phase);
    return written;
  }
}

/// The generated accessors of [TriangleShape].
base mixin _TriangleShapeGenerated on DspProcessor {
  /// The output range, -1 .. 1 by default. A non-finite value keeps the old
  /// one.
  void setRange(double lo, double hi) =>
      bindings.dsp_triangle_shape_set_range(handle, lo, hi);

  /// The low end of the output range; -1 by default (see [setRange]).
  double get lo => bindings.dsp_triangle_shape_get_lo(handle);

  /// The high end of the output range; 1 by default (see [setRange]).
  double get hi => bindings.dsp_triangle_shape_get_hi(handle);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), with [peak] fixed for the call,
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written.
  int process(
    DspBlock output, {
    required DspBlock phase,
    required double peak,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_triangle_shape_process(
      handle,
      phase.pointer,
      peak,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] and [peak] per sample (one value per sample), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock phase,
    required DspBlock peak,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, peak, 'peak');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_triangle_shape_process_signal(
      handle,
      phase.pointer,
      peak.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [TrapezoidShape].
base mixin _TrapezoidShapeGenerated on DspProcessor {
  /// The output range, 0 .. 1 by default. A non-finite value keeps the old one.
  void setRange(double lo, double hi) =>
      bindings.dsp_trapezoid_shape_set_range(handle, lo, hi);

  /// The low end of the output range; 0 by default (see [setRange]).
  double get lo => bindings.dsp_trapezoid_shape_get_lo(handle);

  /// The high end of the output range; 1 by default (see [setRange]).
  double get hi => bindings.dsp_trapezoid_shape_get_hi(handle);

  /// Whether the phase is wrapped into 0 .. 1 (the default) rather than
  /// clipped.
  bool get wrap => bindings.dsp_trapezoid_shape_get_wrap(handle) != 0;
  set wrap(bool value) =>
      bindings.dsp_trapezoid_shape_set_wrap(handle, value ? 1 : 0);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), with [up] and [down] fixed for
  /// the call, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(
    DspBlock output, {
    required DspBlock phase,
    required double up,
    required double down,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_trapezoid_shape_process(
      handle,
      phase.pointer,
      up,
      down,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase], [up] and [down] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock phase,
    required DspBlock up,
    required DspBlock down,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, up, 'up');
    DspBlock.check(n, down, 'down');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_trapezoid_shape_process_signal(
      handle,
      phase.pointer,
      up.pointer,
      down.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [SampleCounter].
base mixin _SampleCounterGenerated on DspProcessor {
  /// The value counting starts from and wraps back to. Does not restart.
  int get minimum => bindings.dsp_sample_counter_get_minimum(handle);
  set minimum(int value) =>
      bindings.dsp_sample_counter_set_minimum(handle, value);

  /// The count limit, never output; 0 means no limit. Does not restart.
  int get limit => bindings.dsp_sample_counter_get_limit(handle);
  set limit(int value) => bindings.dsp_sample_counter_set_limit(handle, value);

  /// Go to the minimum and count from there.
  void start() => bindings.dsp_sample_counter_start(handle);

  /// Set the minimum to `value`, go to it and count from there.
  void startAt(int value) =>
      bindings.dsp_sample_counter_start_at(handle, value);

  /// Stop counting and go back to the minimum.
  void stop() => bindings.dsp_sample_counter_stop(handle);

  /// Whether the counter is counting.
  bool get isCounting => bindings.dsp_sample_counter_is_counting(handle) != 0;

  /// The value the next sample will have.
  int get count => bindings.dsp_sample_counter_get_count(handle);

  /// How many times the counter has wrapped since it started.
  int get carries => bindings.dsp_sample_counter_get_carries(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [carry]. [carry] is optional: pass it only to read it. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written. Counts while
  /// started ([start], [startAt]) and until stopped. [carry] gets how many
  /// times the counter has wrapped, as of each sample.
  int process(DspBlock output, {DspBlock? carry, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_sample_counter_process(
      handle,
      output.pointer,
      DspBlock.optional(n, carry, 'carry'),
      n,
    );
    keepAlive(carry);
    return written;
  }

  /// Produces [length] samples (by default as many as [enable] holds), reading
  /// [enable] per sample (one value per sample), into [output] and [carry].
  /// [carry] is optional: pass it only to read it. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. Counts while [enable] is not 0.
  /// [carry] gets how many times the counter has wrapped, as of each sample.
  int processSignal(
    DspBlock output, {
    required DspBlock enable,
    DspBlock? carry,
    int? length,
  }) {
    final n = DspBlock.span(length, enable);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_sample_counter_process_signal(
      handle,
      enable.pointer,
      output.pointer,
      DspBlock.optional(n, carry, 'carry'),
      n,
    );
    keepAlive(carry);
    return written;
  }
}
