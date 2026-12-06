// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_phasor_toolkit.h of the pinned engine.

part of 'dsp_phasor_toolkit.dart';

/// The generated accessors of [PhasorRate].
base mixin _PhasorRateGenerated on DspProcessor {
  /// The cycle-length multiplier; 0 or a value that is not finite is ignored. 1
  /// by default.
  double get multiplier => bindings.dsp_phasor_rate_get_multiplier(handle);
  set multiplier(double value) =>
      bindings.dsp_phasor_rate_set_multiplier(handle, value);

  /// How the output is kept in phase. [RateSync.off] by default.
  RateSync get sync =>
      RateSync.fromNative(bindings.dsp_phasor_rate_get_sync(handle));
  set sync(RateSync value) =>
      bindings.dsp_phasor_rate_set_sync(handle, value.native);

  /// Stop at the end of the current output ramp. Off by default.
  bool get oneshot => bindings.dsp_phasor_rate_get_oneshot(handle) != 0;
  set oneshot(bool value) =>
      bindings.dsp_phasor_rate_set_oneshot(handle, value ? 1 : 0);

  /// Whether a oneshot ramp has ended and holds.
  bool get isStopped => bindings.dsp_phasor_rate_is_stopped(handle) != 0;

  /// The next sample is `value` and the ramp continues from it.
  void jump(double value) => bindings.dsp_phasor_rate_jump(handle, value);

  /// The output is `value` on the sample where the input passes `at` (0..1).
  void jumpAt(double value, double at) =>
      bindings.dsp_phasor_rate_jump_at(handle, value, at);

  /// On the next input wrap, restart the wrap count and jump in phase.
  void reset() => bindings.dsp_phasor_rate_reset(handle);

  /// Runs one sample with the given [phase] and returns the output.
  double processSample(double phase) =>
      bindings.dsp_phasor_rate_process_sample(handle, phase);

  /// Runs one sample with the given [phase] and [multiplier] and returns the
  /// output. One sample at `multiplier` (0 or not finite: the last valid one).
  double processSampleSignal(double phase, double multiplier) =>
      bindings.dsp_phasor_rate_process_sample_signal(handle, phase, multiplier);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int process(DspBlock output, {required DspBlock phase, int? length}) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_rate_process(
      handle,
      phase.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] and [multiplier] per sample (one value per sample), into [output].
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. The
  /// multiplier read per sample.
  int processSignal(
    DspBlock output, {
    required DspBlock phase,
    required DspBlock multiplier,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, multiplier, 'multiplier');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_rate_process_signal(
      handle,
      phase.pointer,
      multiplier.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PhasorSubdiv].
base mixin _PhasorSubdivGenerated on DspProcessor {
  /// The number of subdivisions, 1 .. 16384; 1 by default. Reads the last one
  /// set, landed or not.
  int get div => bindings.dsp_phasor_subdiv_get_div(handle);
  set div(int value) => bindings.dsp_phasor_subdiv_set_div(handle, value);

  /// The steps in the duration pattern ([setPattern]).
  int get patternLength =>
      bindings.dsp_phasor_subdiv_get_pattern_length(handle);

  /// Sets the probability pattern: the chance, 0 .. 1, that each step plays. An
  /// empty list clears it.
  void setProb(List<double> chances) {
    withFloats(
      chances,
      (p) => bindings.dsp_phasor_subdiv_set_prob(handle, p, chances.length),
    );
  }

  /// The steps in the probability pattern ([setProb]).
  int get probLength => bindings.dsp_phasor_subdiv_get_prob_length(handle);

  /// Whether there is one probability per duration step rather than one per
  /// subdivision unit; off by default.
  bool get lockProb => bindings.dsp_phasor_subdiv_get_lock_prob(handle) != 0;
  set lockProb(bool value) =>
      bindings.dsp_phasor_subdiv_set_lock_prob(handle, value ? 1 : 0);

  /// The index a sub-ramp that does not play reports; [SubdivSilent.hold] by
  /// default.
  SubdivSilent get silentMode => SubdivSilent.fromNative(
    bindings.dsp_phasor_subdiv_get_silent_mode(handle),
  );
  set silentMode(SubdivSilent value) =>
      bindings.dsp_phasor_subdiv_set_silent_mode(handle, value.native);

  /// When a new subdivision or duration pattern lands; [SubdivUpdate.now] by
  /// default.
  SubdivUpdate get syncUpdate => SubdivUpdate.fromNative(
    bindings.dsp_phasor_subdiv_get_sync_update(handle),
  );
  set syncUpdate(SubdivUpdate value) =>
      bindings.dsp_phasor_subdiv_set_sync_update(handle, value.native);

  /// Restart the random source of the probability draws.
  void seed(int seed) =>
      bindings.dsp_phasor_subdiv_seed(handle, checkUnsigned(seed, 'seed'));

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output] and [indexOut].
  /// [indexOut] is optional: pass it only to read it. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. [indexOut] gets the number of the
  /// step playing (-1 for a silent step in [SubdivSilent.minusOne]).
  int process(
    DspBlock output, {
    required DspBlock phase,
    DspBlock? indexOut,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_phasor_subdiv_process(
      handle,
      phase.pointer,
      output.pointer,
      DspBlock.optional(n, indexOut, 'indexOut'),
      n,
    );
    keepAlive(indexOut);
    return written;
  }
}

/// The generated accessors of [PhasorStepDiv].
base mixin _PhasorStepDivGenerated on DspProcessor {
  /// Sets the step times as they are. An empty list clears them.
  void setPattern(List<double> times) {
    withFloats(
      times,
      (p) => bindings.dsp_phasor_step_div_set_pattern(handle, p, times.length),
    );
  }

  /// Sets the step times from the moments the steps end. An empty list clears
  /// them.
  void setOnsets(List<double> offsets) {
    withFloats(
      offsets,
      (p) => bindings.dsp_phasor_step_div_set_onsets(handle, p, offsets.length),
    );
  }

  /// The number of steps in the last pattern set, landed or not.
  int get patternLength =>
      bindings.dsp_phasor_step_div_get_pattern_length(handle);

  /// Time [index] of the last pattern set; 0 past the end.
  double time(int index) => bindings.dsp_phasor_step_div_get_time(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Free running: start again at the end of the sequence. Off by default.
  bool get loop => bindings.dsp_phasor_step_div_get_loop(handle) != 0;
  set loop(bool value) =>
      bindings.dsp_phasor_step_div_set_loop(handle, value ? 1 : 0);

  /// A new pattern waits for a wrap, or for a free-running sequence to end or
  /// restart. Off by default.
  bool get syncUpdate =>
      bindings.dsp_phasor_step_div_get_sync_update(handle) != 0;
  set syncUpdate(bool value) =>
      bindings.dsp_phasor_step_div_set_sync_update(handle, value ? 1 : 0);

  /// Free running: play from the first step, from the next sample on.
  void start() => bindings.dsp_phasor_step_div_start(handle);

  /// Free running: play from the start of step `n` (clamped).
  void step(int n) => bindings.dsp_phasor_step_div_step(handle, n);

  /// Free running: whether a sequence plays.
  bool get isRunning => bindings.dsp_phasor_step_div_is_running(handle) != 0;

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output] and [indexOut].
  /// [indexOut] is optional: pass it only to read it. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. Driven by the [phase] ramp.
  /// [indexOut] gets the number of the step playing.
  int process(
    DspBlock output, {
    required DspBlock phase,
    DspBlock? indexOut,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_phasor_step_div_process(
      handle,
      phase.pointer,
      output.pointer,
      DspBlock.optional(n, indexOut, 'indexOut'),
      n,
    );
    keepAlive(indexOut);
    return written;
  }

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [indexOut]. [indexOut] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. Free
  /// running, in milliseconds. A length that is not a multiple of 128 ends with
  /// per-sample steps, identical to a block's. [indexOut] gets the number of
  /// the step playing.
  int processFree(DspBlock output, {DspBlock? indexOut, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_phasor_step_div_process_free(
      handle,
      output.pointer,
      DspBlock.optional(n, indexOut, 'indexOut'),
      n,
    );
    keepAlive(indexOut);
    return written;
  }
}

/// The generated accessors of [PhasorSwing].
base mixin _PhasorSwingGenerated on DspProcessor {
  /// The share of the cycle the first ramp takes, clamped to 0.15 .. 0.85; 0.5
  /// by default. Reads the last one set, landed or not.
  double get swing => bindings.dsp_phasor_swing_get_swing(handle);
  set swing(double value) => bindings.dsp_phasor_swing_set_swing(handle, value);

  /// A new swing waits for the input to wrap. Off by default.
  bool get syncUpdate => bindings.dsp_phasor_swing_get_sync_update(handle) != 0;
  set syncUpdate(bool value) =>
      bindings.dsp_phasor_swing_set_sync_update(handle, value ? 1 : 0);

  /// Runs one sample with the given [phase] and returns the output.
  double processSample(double phase) =>
      bindings.dsp_phasor_swing_process_sample(handle, phase);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int process(DspBlock output, {required DspBlock phase, int? length}) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_swing_process(
      handle,
      phase.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PhasorTwist].
base mixin _PhasorTwistGenerated on DspProcessor {
  /// The curvature, -1 .. 1; 0 (linear) by default. Reads the last one set,
  /// landed or not.
  double get curve => bindings.dsp_phasor_twist_get_curve(handle);
  set curve(double value) => bindings.dsp_phasor_twist_set_curve(handle, value);

  /// Falling ramps are bent like rising ones. On by default.
  bool get shapeMode => bindings.dsp_phasor_twist_get_shape_mode(handle) != 0;
  set shapeMode(bool value) =>
      bindings.dsp_phasor_twist_set_shape_mode(handle, value ? 1 : 0);

  /// A new curve waits for the ramp to wrap or turn. Off by default.
  bool get syncUpdate => bindings.dsp_phasor_twist_get_sync_update(handle) != 0;
  set syncUpdate(bool value) =>
      bindings.dsp_phasor_twist_set_sync_update(handle, value ? 1 : 0);

  /// Runs one sample with the given [phase] and returns the output.
  double processSample(double phase) =>
      bindings.dsp_phasor_twist_process_sample(handle, phase);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int process(DspBlock output, {required DspBlock phase, int? length}) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_twist_process(
      handle,
      phase.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PhasorWhere].
base mixin _PhasorWhereGenerated on DspProcessor {
  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output] and
  /// [remainingOut]. [remainingOut] is optional: pass it only to read it. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written. The output is the
  /// time elapsed in the cycle in milliseconds; [remainingOut] gets the time
  /// left of it.
  int process(
    DspBlock output, {
    required DspBlock phase,
    DspBlock? remainingOut,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_phasor_where_process(
      handle,
      phase.pointer,
      output.pointer,
      DspBlock.optional(n, remainingOut, 'remainingOut'),
      n,
    );
    keepAlive(remainingOut);
    return written;
  }
}

/// The generated accessors of [PhasorWhat].
base mixin _PhasorWhatGenerated on DspProcessor {
  /// Sets the phase values, each wrapped into 0 .. 1, at most 64. An empty list
  /// clears them.
  void setMatches(List<double> values) {
    withFloats(
      values,
      (p) => bindings.dsp_phasor_what_set_matches(handle, p, values.length),
    );
  }

  /// Empty the list (with sync on, at the next wrap).
  void clear() => bindings.dsp_phasor_what_clear(handle);

  /// How values are matched. [PhasorWhatMode.both] by default.
  void setTriggerMode(PhasorWhatMode mode) =>
      bindings.dsp_phasor_what_set_trigger_mode(handle, mode.native);

  /// A new list waits for the input to wrap. Off by default.
  void setSyncUpdate(bool on) =>
      bindings.dsp_phasor_what_set_sync_update(handle, on ? 1 : 0);

  /// The number of values in the list in use (not a waiting one).
  int get count => bindings.dsp_phasor_what_get_count(handle);

  /// Runs one sample with the given [phase] and returns the output.
  double processSample(double phase) =>
      bindings.dsp_phasor_what_process_sample(handle, phase);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int process(DspBlock output, {required DspBlock phase, int? length}) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phasor_what_process(
      handle,
      phase.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [StepCounter].
base mixin _StepCounterGenerated on DspProcessor {
  /// Sets the counts, each rounded to a whole number of at least 1, at most 64.
  /// An empty list clears them.
  void setSequence(List<double> counts) {
    withFloats(
      counts,
      (p) => bindings.dsp_step_counter_set_sequence(handle, p, counts.length),
    );
  }

  /// Which jumps count. [StepCounterDirection.both] by default.
  void setDirection(StepCounterDirection direction) =>
      bindings.dsp_step_counter_set_direction(handle, direction.native);

  /// Whether the first jump after a start or a reset gives an impulse (the
  /// default) rather than being the first counted.
  void setStartMode(bool on) =>
      bindings.dsp_step_counter_set_start_mode(handle, on ? 1 : 0);

  /// When a new sequence takes effect. [StepCounterSync.immediate] by default.
  void setSyncUpdate(StepCounterSync mode) =>
      bindings.dsp_step_counter_set_sync_update(handle, mode.native);

  /// The smallest difference between two samples that is a jump. 0.75 by
  /// default.
  void setThreshold(double value) =>
      bindings.dsp_step_counter_set_threshold(handle, value);

  /// The count and the step back to 0, waiting for a first jump.
  void reset() => bindings.dsp_step_counter_reset(handle);

  /// The number of counts in the sequence in use (not a waiting one).
  int get length => bindings.dsp_step_counter_get_length(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output], [countsOut] and [stepsOut]. [countsOut] and
  /// [stepsOut] are optional: pass only the ones you read. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written. The output is 1 on an
  /// impulse, else 0. [countsOut] gets the count of the step playing and
  /// [stepsOut] its index in the sequence.
  int process(
    DspBlock input,
    DspBlock output, {
    DspBlock? countsOut,
    DspBlock? stepsOut,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_step_counter_process(
      handle,
      input.pointer,
      output.pointer,
      DspBlock.optional(n, countsOut, 'countsOut'),
      DspBlock.optional(n, stepsOut, 'stepsOut'),
      n,
    );
    keepAlive(countsOut);
    keepAlive(stepsOut);
    return written;
  }
}

/// The generated accessors of [StepFunction].
base mixin _StepFunctionGenerated on DspProcessor {
  /// Sets the breakpoint values, at most 64; the curves are kept. An empty list
  /// clears them.
  void setPattern(List<double> values) {
    withFloats(
      values,
      (p) => bindings.dsp_step_function_set_pattern(handle, p, values.length),
    );
  }

  /// Sets one curve per step, -1 .. 1 (0 linear); steps past the list are
  /// linear.
  void setCurvePattern(List<double> curves) {
    withFloats(
      curves,
      (p) => bindings.dsp_step_function_set_curve_pattern(
        handle,
        p,
        curves.length,
      ),
    );
  }

  /// When a new pattern takes effect. [StepFunctionSync.immediate] by default.
  void setSyncUpdate(StepFunctionSync mode) =>
      bindings.dsp_step_function_set_sync_update(handle, mode.native);

  /// Play step `n` (wrapped into the pattern) from the next sample on.
  void step(int n) => bindings.dsp_step_function_step(handle, n);

  /// Back to step 0; a waiting pattern takes effect.
  void reset() => bindings.dsp_step_function_reset(handle);

  /// The number of values in the pattern in use (not a waiting one).
  int get length => bindings.dsp_step_function_get_length(handle);

  /// The step of the last sample processed.
  int get lastStep => bindings.dsp_step_function_get_last_step(handle);

  /// Runs one sample with the given [phase] and returns the output.
  double processSample(double phase) =>
      bindings.dsp_step_function_process_sample(handle, phase);

  /// Runs one sample with the given [phase] and [step] and returns the output.
  /// Takes the step from [step] (rounded down, wrapped into the pattern)
  /// instead of counting the wraps of [phase].
  double processSampleSignal(double phase, double step) =>
      bindings.dsp_step_function_process_sample_signal(handle, phase, step);

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int process(DspBlock output, {required DspBlock phase, int? length}) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_step_function_process(
      handle,
      phase.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] and [step] per sample (one value per sample), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written. Takes the step
  /// from [step] (rounded down, wrapped into the pattern) instead of counting
  /// the wraps of [phase].
  int processSignal(
    DspBlock output, {
    required DspBlock phase,
    required DspBlock step,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, step, 'step');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_step_function_process_signal(
      handle,
      phase.pointer,
      step.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [SampleHoldMemory].
base mixin _SampleHoldMemoryGenerated on DspProcessor {
  /// The capacity: the most places [size] may use. Setting it (at least 1)
  /// clears the memory and allocates, so set it off a real-time loop; if the
  /// allocation fails nothing changes.
  int get maxSize => bindings.dsp_sample_hold_memory_get_max_size(handle);
  set maxSize(int value) => bindings.dsp_sample_hold_memory_set_max_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The number of places in use, 1 .. max size. 1 by default.
  int get size => bindings.dsp_sample_hold_memory_get_size(handle);
  set size(int value) => bindings.dsp_sample_hold_memory_set_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Sets the level of the sample trigger; 0.5 by default.
  void setSampleLevel(double level) =>
      bindings.dsp_sample_hold_memory_set_sample_level(handle, level);

  /// Sets the level of the advance trigger; 0.5 by default.
  void setAdvanceLevel(double level) =>
      bindings.dsp_sample_hold_memory_set_advance_level(handle, level);

  /// How the read position moves on an advance. [MemoryDirection.forward] by
  /// default.
  void setDirection(MemoryDirection direction) =>
      bindings.dsp_sample_hold_memory_set_direction(handle, direction.native);

  /// How the advance trigger is read. [SashMode.level] by default.
  void setMode(SashMode mode) =>
      bindings.dsp_sample_hold_memory_set_mode(handle, mode.native);

  /// Seeds the random source of [MemoryDirection.random] and
  /// [MemoryDirection.urn].
  void seed(int seed) =>
      bindings.dsp_sample_hold_memory_seed(handle, checkUnsigned(seed, 'seed'));

  /// Fills the memory with the finite [values] (up to the capacity) and sets
  /// the size to their number.
  void load(List<double> values) {
    withFloats(
      values,
      (p) => bindings.dsp_sample_hold_memory_load(handle, p, values.length),
    );
  }

  /// The stored value at `place` (0 past the capacity).
  double value(int place) => bindings.dsp_sample_hold_memory_get_value(
    handle,
    checkUnsigned(place, 'place'),
  );

  /// The place the next sample is written to.
  int get writePosition =>
      bindings.dsp_sample_hold_memory_get_write_position(handle);

  /// The place the output reads.
  int get readPosition =>
      bindings.dsp_sample_hold_memory_get_read_position(handle);

  /// Runs one sample with the given [input], [sampleTrigger] and
  /// [advanceTrigger] and returns the output.
  double processSample({
    required double input,
    required double sampleTrigger,
    required double advanceTrigger,
  }) => bindings.dsp_sample_hold_memory_process_sample(
    handle,
    input,
    sampleTrigger,
    advanceTrigger,
  );

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [sampleTrigger] and [advanceTrigger] per sample (one
  /// value per sample), into [output]. Every block must hold at least [length]
  /// samples, and an output may be an input block (in place). Returns the
  /// number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required DspBlock sampleTrigger,
    required DspBlock advanceTrigger,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, sampleTrigger, 'sampleTrigger');
    DspBlock.check(n, advanceTrigger, 'advanceTrigger');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_sample_hold_memory_process(
      handle,
      input.pointer,
      sampleTrigger.pointer,
      advanceTrigger.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [SignalStash].
base mixin _SignalStashGenerated on DspProcessor {
  /// The capacity: the most places [size] may use. Setting it (at least 1)
  /// clears the memory and allocates, so set it off a real-time loop; if the
  /// allocation fails nothing changes.
  int get maxSize => bindings.dsp_signal_stash_get_max_size(handle);
  set maxSize(int value) => bindings.dsp_signal_stash_set_max_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The number of places in use, 1 .. max size. 1 by default.
  int get size => bindings.dsp_signal_stash_get_size(handle);
  set size(int value) =>
      bindings.dsp_signal_stash_set_size(handle, checkUnsigned(value, 'value'));

  /// Sets the level of the sample trigger; 0.5 by default.
  void setSampleLevel(double level) =>
      bindings.dsp_signal_stash_set_sample_level(handle, level);

  /// Sets the level of the advance trigger; 0.5 by default.
  void setAdvanceLevel(double level) =>
      bindings.dsp_signal_stash_set_advance_level(handle, level);

  /// Sets when the sample trigger fires; [StashTrigger.ascending] by default.
  void setSampleTriggerMode(StashTrigger mode) =>
      bindings.dsp_signal_stash_set_sample_trigger_mode(handle, mode.native);

  /// Sets when the advance trigger fires; [StashTrigger.ascending] by default.
  void setAdvanceTriggerMode(StashTrigger mode) =>
      bindings.dsp_signal_stash_set_advance_trigger_mode(handle, mode.native);

  /// How the read position moves on an advance. [MemoryDirection.forward] by
  /// default.
  void setDirection(MemoryDirection direction) =>
      bindings.dsp_signal_stash_set_direction(handle, direction.native);

  /// Sets what the output reads; [StashMode.next] by default.
  void setMode(StashMode mode) =>
      bindings.dsp_signal_stash_set_mode(handle, mode.native);

  /// Sets where a recording goes; [StashMode.next] by default.
  void setWriteMode(StashMode mode) =>
      bindings.dsp_signal_stash_set_write_mode(handle, mode.native);

  /// How an index outside the memory is read. [StashRange.wrap] by default.
  void setRange(StashRange range) =>
      bindings.dsp_signal_stash_set_range(handle, range.native);

  /// How an index between places is read. [StashInterpolation.truncate] by
  /// default.
  void setInterpolation(StashInterpolation interpolation) =>
      bindings.dsp_signal_stash_set_interpolation(handle, interpolation.native);

  /// Samples a new output lasts; 0 (the default) holds it.
  void setDuration(int samples) => bindings.dsp_signal_stash_set_duration(
    handle,
    checkUnsigned(samples, 'samples'),
  );

  /// Seeds the random source of [MemoryDirection.random] and
  /// [MemoryDirection.urn].
  void seed(int seed) =>
      bindings.dsp_signal_stash_seed(handle, checkUnsigned(seed, 'seed'));

  /// Fills the memory with the finite [values] (up to the capacity) and sets
  /// the size to their number.
  void load(List<double> values) {
    withFloats(
      values,
      (p) => bindings.dsp_signal_stash_load(handle, p, values.length),
    );
  }

  /// Write a finite `value` at the write position, which stays.
  void write(double value) => bindings.dsp_signal_stash_write(handle, value);

  /// Set the write position to `index`, read as the write mode says.
  void setWritePosition(double index) =>
      bindings.dsp_signal_stash_set_write_position(handle, index);

  /// Move the write position one place on, wrapping.
  void advanceWrite() => bindings.dsp_signal_stash_advance_write(handle);

  /// Move the read position as the direction says and start a duration.
  void advance() => bindings.dsp_signal_stash_advance(handle);

  /// Record the next sample's input whatever the sample trigger does.
  void capture() => bindings.dsp_signal_stash_capture(handle);

  /// The stored value at `place` (0 past the capacity).
  double value(int place) => bindings.dsp_signal_stash_get_value(
    handle,
    checkUnsigned(place, 'place'),
  );

  /// The place the next recording is written to.
  int get writePosition => bindings.dsp_signal_stash_get_write_position(handle);

  /// The place the output reads.
  int get readPosition => bindings.dsp_signal_stash_get_read_position(handle);

  /// Runs one sample with the given [input], [sampleTrigger], [advanceTrigger]
  /// and [writeIndex] and returns the output.
  double processSample({
    required double input,
    required double sampleTrigger,
    required double advanceTrigger,
    required double writeIndex,
  }) => bindings.dsp_signal_stash_process_sample(
    handle,
    input,
    sampleTrigger,
    advanceTrigger,
    writeIndex,
  );

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [sampleTrigger], [advanceTrigger] and [writeIndex] per
  /// sample (one value per sample), into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required DspBlock sampleTrigger,
    required DspBlock advanceTrigger,
    required DspBlock writeIndex,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, sampleTrigger, 'sampleTrigger');
    DspBlock.check(n, advanceTrigger, 'advanceTrigger');
    DspBlock.check(n, writeIndex, 'writeIndex');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_signal_stash_process(
      handle,
      input.pointer,
      sampleTrigger.pointer,
      advanceTrigger.pointer,
      writeIndex.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Snowfall].
base mixin _SnowfallGenerated on DspProcessor {
  /// The number of values (dimensions) of the particle, and of outputs, 1 .. 4
  /// (clamped).
  int get dimensions => bindings.dsp_snowfall_get_dimensions(handle);
  set dimensions(int value) => bindings.dsp_snowfall_set_dimensions(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Sets the starting velocity of [dimension] in units per second.
  void setDirection(int dimension, double value) =>
      bindings.dsp_snowfall_set_direction(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the random deviation, either way, of the starting velocity of
  /// [dimension].
  void setDirectionDeviation(int dimension, double value) =>
      bindings.dsp_snowfall_set_direction_deviation(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets how much the input ramp speeds [dimension] up: 0 (the default) moves
  /// at a constant speed, 1 twice as fast at the end of the ramp as at its
  /// start.
  void setEnergyRamp(int dimension, double value) =>
      bindings.dsp_snowfall_set_energy_ramp(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the starting value of [dimension].
  void setInitial(int dimension, double value) =>
      bindings.dsp_snowfall_set_initial(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the random deviation, either way, of the starting value of
  /// [dimension].
  void setInitialDeviation(int dimension, double value) =>
      bindings.dsp_snowfall_set_initial_deviation(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the lower boundary of [dimension] (the bounds may be in either
  /// order).
  void setMinimum(int dimension, double value) =>
      bindings.dsp_snowfall_set_minimum(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the upper boundary of [dimension] (the bounds may be in either
  /// order).
  void setMaximum(int dimension, double value) =>
      bindings.dsp_snowfall_set_maximum(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the output the lower boundary of [dimension] maps to; 0 by default.
  void setScaleMinimum(int dimension, double value) =>
      bindings.dsp_snowfall_set_scale_minimum(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the output the upper boundary of [dimension] maps to; 1 by default.
  void setScaleMaximum(int dimension, double value) =>
      bindings.dsp_snowfall_set_scale_maximum(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the factor a bounce multiplies the velocity of [dimension] by; 1 by
  /// default.
  void setSquish(int dimension, double value) =>
      bindings.dsp_snowfall_set_squish(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the probability, 0 .. 1, that [dimension] reverses at an update.
  void setWanderProbability(int dimension, double value) =>
      bindings.dsp_snowfall_set_wander_probability(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the output of [dimension] once a particle ends, in
  /// [SnowfallEnd.endValue] mode; 0 by default.
  void setEndValue(int dimension, double value) =>
      bindings.dsp_snowfall_set_end_value(
        handle,
        checkUnsigned(dimension, 'dimension'),
        value,
      );

  /// Sets the time between trajectory updates in ms; 0 or less makes none.
  void setInterval(double ms) => bindings.dsp_snowfall_set_interval(handle, ms);

  /// Sets the random deviation, either way, of the time between updates, drawn
  /// for each update.
  void setIntervalDeviation(double ms) =>
      bindings.dsp_snowfall_set_interval_deviation(handle, ms);

  /// Sets what a dimension does at a boundary; [SnowfallBoundary.bounce] by
  /// default.
  void setBoundaryMode(SnowfallBoundary mode) =>
      bindings.dsp_snowfall_set_boundary_mode(handle, mode.native);

  /// Sets the output once a particle ends; [SnowfallEnd.endValue] by default.
  void setEndMode(SnowfallEnd mode) =>
      bindings.dsp_snowfall_set_end_mode(handle, mode.native);

  /// Sets where a particle starts; [SnowfallStart.initial] by default.
  void setStartMode(SnowfallStart mode) =>
      bindings.dsp_snowfall_set_start_mode(handle, mode.native);

  /// Seed the random source; a seed repeats a run exactly.
  void seed(int seed) =>
      bindings.dsp_snowfall_seed(handle, checkUnsigned(seed, 'seed'));

  /// Whether a particle moves.
  bool get isAlive => bindings.dsp_snowfall_is_alive(handle) != 0;

  /// The value of [dimension] before scaling; 0 past the dimensions.
  double value(int dimension) => bindings.dsp_snowfall_get_value(
    handle,
    checkUnsigned(dimension, 'dimension'),
  );

  /// The velocity of [dimension] in units per second; 0 past the dimensions.
  double velocity(int dimension) => bindings.dsp_snowfall_get_velocity(
    handle,
    checkUnsigned(dimension, 'dimension'),
  );
}

/// The generated accessors of [BeatSpan].
base mixin _BeatSpanGenerated on DspProcessor {
  /// Takes this block's reading: the clock stands at [beat] at the end of a
  /// block of [length] samples (1 .. 128, clamped), at [bpm]. A reading that is
  /// not finite is taken as [lose].
  void read({required double beat, required double bpm, required int length}) =>
      bindings.dsp_beat_span_read(
        handle,
        beat,
        bpm,
        checkUnsigned(length, 'length'),
      );

  /// No reading this block; the span is not valid until the next read.
  void lose() => bindings.dsp_beat_span_lose(handle);

  /// Whether the block has a reading.
  bool get isValid => bindings.dsp_beat_span_is_valid(handle) != 0;

  /// The beat at the block's first sample.
  double get start => bindings.dsp_beat_span_get_start(handle);

  /// The beat at the block's end (the first sample of the next block).
  double get end => bindings.dsp_beat_span_get_end(handle);

  /// The clock's tempo in BPM at the end of the block.
  double get tempo => bindings.dsp_beat_span_get_tempo(handle);

  /// The samples in the block; 0 before the first reading.
  int get length => bindings.dsp_beat_span_get_length(handle);

  /// The beats from one sample to the next.
  double get step => bindings.dsp_beat_span_get_step(handle);

  /// The beat at sample [index] of the block.
  double at(int index) =>
      bindings.dsp_beat_span_get_at(handle, checkUnsigned(index, 'index'));

  /// Whether the clock moved in this block.
  bool get isMoving => bindings.dsp_beat_span_is_moving(handle) != 0;
}

/// The generated accessors of [ClockFollower].
base mixin _ClockFollowerGenerated on DspProcessor {
  /// Starts over at [bpm] (NaN: the default 120): the ramp at 0 and running, no
  /// taps, clicks or ticks remembered, not following a clock, nothing to
  /// report. [offset], [clockOffset] and [ppq] are kept.
  void reset(double bpm) => bindings.dsp_clock_follower_reset(handle, bpm);

  /// The tempo in BPM, held to 1 .. 1000; 120 by default. Setting it is ignored
  /// while following a clock.
  double get tempo => bindings.dsp_clock_follower_get_tempo(handle);
  set tempo(double value) =>
      bindings.dsp_clock_follower_set_tempo(handle, value);

  /// The shift of the output, and of the MIDI clock out, as a part of a beat
  /// (wrapped into 0 .. 1); 0 by default.
  double get offset => bindings.dsp_clock_follower_get_offset(handle);
  set offset(double value) =>
      bindings.dsp_clock_follower_set_offset(handle, value);

  /// The shift of the MIDI clock out alone, as a part of a beat (wrapped into 0
  /// .. 1); 0 by default.
  double get clockOffset =>
      bindings.dsp_clock_follower_get_clock_offset(handle);
  set clockOffset(double value) =>
      bindings.dsp_clock_follower_set_clock_offset(handle, value);

  /// Ticks per beat, in and out, 1 .. 192; 24 by default. A change forgets the
  /// ticks received so far.
  int get ppq => bindings.dsp_clock_follower_get_ppq(handle);
  set ppq(int value) => bindings.dsp_clock_follower_set_ppq(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Restarts the ramp from 0 and runs it; ignored while following a clock.
  void start() => bindings.dsp_clock_follower_start(handle);

  /// Holds the ramp where it is; ignored while following a clock.
  void stop() => bindings.dsp_clock_follower_stop(handle);

  /// Whether the ramp runs.
  bool get isRunning => bindings.dsp_clock_follower_is_running(handle) != 0;

  /// One tap: a beat, at the first sample of the next process call.
  void tap() => bindings.dsp_clock_follower_tap(handle);

  /// One MIDI byte, at the first sample of the next process call: 248 tick, 250
  /// start, 251 continue, 252 stop; anything else is ignored.
  void midi(int status) => bindings.dsp_clock_follower_midi(handle, status);

  /// Whether a [processSpan] call has made it follow a beat clock; it does so
  /// until [reset].
  bool get isFollowing => bindings.dsp_clock_follower_is_following(handle) != 0;

  /// The phase of the next sample, before the offset.
  double get phase => bindings.dsp_clock_follower_get_phase(handle);

  /// The taps the last process call took, the [tap] calls made before it
  /// included.
  int get taps => bindings.dsp_clock_follower_get_taps(handle);

  /// The clicks the last process call found in its click track.
  int get clicks => bindings.dsp_clock_follower_get_clicks(handle);

  /// The MIDI ticks the last process call received.
  int get ticks => bindings.dsp_clock_follower_get_ticks(handle);

  /// Whether the tempo changed during the last process call.
  bool get tempoChanged =>
      bindings.dsp_clock_follower_get_tempo_changed(handle) != 0;
}
