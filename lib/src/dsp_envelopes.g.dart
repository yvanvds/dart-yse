// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_envelopes.h of the pinned engine.

part of 'dsp_envelopes.dart';

/// The generated accessors of [Adsr].
base mixin _AdsrGenerated on DspProcessor {
  /// Start (non-zero) or release (0) at the first sample of the next process
  /// call. Not a finite number: ignored.
  void trigger(double amplitude) =>
      bindings.dsp_adsr_trigger(handle, amplitude);

  /// The attack time in milliseconds; 0 by default.
  double get attack => bindings.dsp_adsr_get_attack(handle);
  set attack(double value) => bindings.dsp_adsr_set_attack(handle, value);

  /// The decay time in milliseconds; 0 by default.
  double get decay => bindings.dsp_adsr_get_decay(handle);
  set decay(double value) => bindings.dsp_adsr_set_decay(handle, value);

  /// The sustain level as a factor of the amplitude. 1 by default.
  double get sustain => bindings.dsp_adsr_get_sustain(handle);
  set sustain(double value) => bindings.dsp_adsr_set_sustain(handle, value);

  /// The release time in milliseconds; 0 by default.
  double get release => bindings.dsp_adsr_get_release(handle);
  set release(double value) => bindings.dsp_adsr_set_release(handle, value);

  /// The ramp down before a non-legato restart. 5 ms by default.
  double get retrigger => bindings.dsp_adsr_get_retrigger(handle);
  set retrigger(double value) => bindings.dsp_adsr_set_retrigger(handle, value);

  /// The longest sustain in milliseconds; negative (the default, read back as
  /// -1) holds until released.
  double get maxSustain => bindings.dsp_adsr_get_max_sustain(handle);
  set maxSustain(double value) =>
      bindings.dsp_adsr_set_max_sustain(handle, value);

  /// Restart from the current level without a ramp down. Off by default.
  bool get legato => bindings.dsp_adsr_get_legato(handle) != 0;
  set legato(bool value) => bindings.dsp_adsr_set_legato(handle, value ? 1 : 0);

  /// Run every start to the end, ignoring triggers until at rest. Off by
  /// default.
  bool get playToEnd => bindings.dsp_adsr_get_play_to_end(handle) != 0;
  set playToEnd(bool value) =>
      bindings.dsp_adsr_set_play_to_end(handle, value ? 1 : 0);

  /// Back to rest at once with no pending trigger; keeps the settings.
  void reset() => bindings.dsp_adsr_reset(handle);

  /// Whether the envelope started from rest during the last process call.
  bool get started => bindings.dsp_adsr_get_started(handle) != 0;

  /// Whether the envelope came to rest during the last process call.
  bool get finished => bindings.dsp_adsr_get_finished(handle) != 0;

  /// Whether the envelope is not at rest.
  bool get isActive => bindings.dsp_adsr_is_active(handle) != 0;

  /// The segment the envelope is in after the last sample.
  AdsrStage get stage =>
      AdsrStage.fromNative(bindings.dsp_adsr_get_stage(handle));

  /// The level of the last sample.
  double get level => bindings.dsp_adsr_get_level(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [gateOut]. [gateOut] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. Triggered
  /// by [trigger] only, at the set times. [gateOut] gets 1 during attack, decay
  /// and sustain, else 0.
  int process(DspBlock output, {DspBlock? gateOut, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_adsr_process(
      handle,
      output.pointer,
      DspBlock.optional(n, gateOut, 'gateOut'),
      n,
    );
    keepAlive(gateOut);
    return written;
  }

  /// Produces [length] samples (by default as many as [gate] holds), reading
  /// [gate] per sample (one value per sample), into [output] and [gateOut].
  /// [gateOut] is optional: pass it only to read it. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. Triggered by [gate] too, a 0 /
  /// non-zero signal. [gateOut] gets 1 during attack, decay and sustain, else
  /// 0.
  int processGate(
    DspBlock output, {
    required DspBlock gate,
    DspBlock? gateOut,
    int? length,
  }) {
    final n = DspBlock.span(length, gate);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_adsr_process_gate(
      handle,
      gate.pointer,
      output.pointer,
      DspBlock.optional(n, gateOut, 'gateOut'),
      n,
    );
    keepAlive(gateOut);
    return written;
  }

  /// Produces [length] samples (by default as many as [attack] holds), reading
  /// [attack], [decay], [sustain] and [release] per sample (one value per
  /// sample), into [output] and [gateOut]. [gateOut] is optional: pass it only
  /// to read it. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Per-sample attack, decay and release (ms) and sustain level. [gateOut]
  /// gets 1 during attack, decay and sustain, else 0.
  int processSignal(
    DspBlock output, {
    required DspBlock attack,
    required DspBlock decay,
    required DspBlock sustain,
    required DspBlock release,
    DspBlock? gateOut,
    int? length,
  }) {
    final n = DspBlock.span(length, attack);
    DspBlock.check(n, decay, 'decay');
    DspBlock.check(n, sustain, 'sustain');
    DspBlock.check(n, release, 'release');
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_adsr_process_signal(
      handle,
      attack.pointer,
      decay.pointer,
      sustain.pointer,
      release.pointer,
      output.pointer,
      DspBlock.optional(n, gateOut, 'gateOut'),
      n,
    );
    keepAlive(gateOut);
    return written;
  }

  /// Produces [length] samples (by default as many as [gate] holds), reading
  /// [gate], [attack], [decay], [sustain] and [release] per sample (one value
  /// per sample), into [output] and [gateOut]. [gateOut] is optional: pass it
  /// only to read it. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written. A [gate] signal and per-sample times and sustain. [gateOut] gets
  /// 1 during attack, decay and sustain, else 0.
  int processGateSignal(
    DspBlock output, {
    required DspBlock gate,
    required DspBlock attack,
    required DspBlock decay,
    required DspBlock sustain,
    required DspBlock release,
    DspBlock? gateOut,
    int? length,
  }) {
    final n = DspBlock.span(length, gate);
    DspBlock.check(n, attack, 'attack');
    DspBlock.check(n, decay, 'decay');
    DspBlock.check(n, sustain, 'sustain');
    DspBlock.check(n, release, 'release');
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_adsr_process_gate_signal(
      handle,
      gate.pointer,
      attack.pointer,
      decay.pointer,
      sustain.pointer,
      release.pointer,
      output.pointer,
      DspBlock.optional(n, gateOut, 'gateOut'),
      n,
    );
    keepAlive(gateOut);
    return written;
  }
}

/// The generated accessors of [CurveSegments].
base mixin _CurveSegmentsGenerated on DspProcessor {
  /// The most segments a list holds, fixed at construction.
  int get capacity => bindings.dsp_curve_segments_get_capacity(handle);

  /// Set the value at once and drop the list. Not finite: ignored.
  void jump(double value) => bindings.dsp_curve_segments_jump(handle, value);

  /// Hold the value and drop the list.
  void stop() => bindings.dsp_curve_segments_stop(handle);

  /// Hold the value, keeping the place in the list; resume carries on.
  void pause() => bindings.dsp_curve_segments_pause(handle);

  /// Carries on with a list [pause] held.
  void resume() => bindings.dsp_curve_segments_resume(handle);

  /// The curve formula. [CurveShape.power] by default.
  CurveShape get shape =>
      CurveShape.fromNative(bindings.dsp_curve_segments_get_shape(handle));
  set shape(CurveShape value) =>
      bindings.dsp_curve_segments_set_shape(handle, value.native);

  /// The value of the last sample.
  double get value => bindings.dsp_curve_segments_get_value(handle);

  /// Whether a list plays (not paused, not finished).
  bool get isActive => bindings.dsp_curve_segments_is_active(handle) != 0;

  /// Whether a list is paused.
  bool get isPaused => bindings.dsp_curve_segments_is_paused(handle) != 0;

  /// Segments not yet finished, the running one included.
  int get remaining => bindings.dsp_curve_segments_get_remaining(handle);

  /// Whether the list ran out during the last process call.
  bool get finished => bindings.dsp_curve_segments_get_finished(handle) != 0;

  /// Back to value 0 with no list; keeps the shape.
  void reset() => bindings.dsp_curve_segments_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_curve_segments_process(handle, output.pointer, n);
  }
}

/// The generated accessors of [LineSegments].
base mixin _LineSegmentsGenerated on DspProcessor {
  /// The most segments a list holds, fixed at construction.
  int get capacity => bindings.dsp_line_segments_get_capacity(handle);

  /// One segment to `target` over `ms`; a time of 0 jumps at once and counts as
  /// a finished list in the next process call.
  void setTarget(double target, double ms) =>
      bindings.dsp_line_segments_set_target(handle, target, ms);

  /// Set the value at once and drop the list, without counting as finished.
  void jump(double value) => bindings.dsp_line_segments_jump(handle, value);

  /// Holds the value and drops the list.
  void stop() => bindings.dsp_line_segments_stop(handle);

  /// Holds the value, keeping the place in the list; [resume] carries on.
  void pause() => bindings.dsp_line_segments_pause(handle);

  /// Carries on with a list [pause] held.
  void resume() => bindings.dsp_line_segments_resume(handle);

  /// The value of the last sample (or of the last jump).
  double get value => bindings.dsp_line_segments_get_value(handle);

  /// Whether a list plays (not paused, not finished).
  bool get isActive => bindings.dsp_line_segments_is_active(handle) != 0;

  /// Whether a list is paused.
  bool get isPaused => bindings.dsp_line_segments_is_paused(handle) != 0;

  /// Segments not yet finished, the running one included.
  int get remaining => bindings.dsp_line_segments_get_remaining(handle);

  /// Whether the list ran out (or a [setTarget] jumped) during the last process
  /// call.
  bool get finished => bindings.dsp_line_segments_get_finished(handle) != 0;

  /// Back to value 0 with no list.
  void reset() => bindings.dsp_line_segments_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [activity]. [activity] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. [activity]
  /// gets 1 while a list heads for a target, else 0.
  int process(DspBlock output, {DspBlock? activity, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_line_segments_process(
      handle,
      output.pointer,
      DspBlock.optional(n, activity, 'activity'),
      n,
    );
    keepAlive(activity);
    return written;
  }
}

/// The generated accessors of [Zigzag].
base mixin _ZigzagGenerated on DspProcessor {
  /// The most points the list holds, fixed at construction.
  int get capacity => bindings.dsp_zigzag_get_capacity(handle);

  /// How many points the list holds.
  int get size => bindings.dsp_zigzag_get_size(handle);

  /// The value of point [index]; 0 past the end.
  double pointValue(int index) => bindings.dsp_zigzag_get_point_value(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// The delta (ms) of point [index], the time to ramp to it; 0 past the end.
  double pointDelta(int index) => bindings.dsp_zigzag_get_point_delta(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Empty the list and stop.
  void clear() => bindings.dsp_zigzag_clear(handle);

  /// Inserts a point before [index] (at the end past it). False when the list
  /// is full or the value is not finite.
  bool insert(int index, double value, double ms) =>
      bindings.dsp_zigzag_insert(
        handle,
        checkUnsigned(index, 'index'),
        value,
        ms,
      ) !=
      0;

  /// Removes point [index]. False past the end.
  bool remove(int index) =>
      bindings.dsp_zigzag_remove(handle, checkUnsigned(index, 'index')) != 0;

  /// Sets the value and delta (ms) of point [index] without playing. False past
  /// the end or when the value is not finite.
  bool setPoint(int index, double value, double ms) =>
      bindings.dsp_zigzag_set_point(
        handle,
        checkUnsigned(index, 'index'),
        value,
        ms,
      ) !=
      0;

  /// Start the list from the start of the range (the end, playing backward).
  void play() => bindings.dsp_zigzag_play(handle);

  /// Jump or step as the mode says.
  void bang() => bindings.dsp_zigzag_bang(handle);

  /// Ramp to point `index` (clamped to the list) over `ms`, and play on.
  void jump(int index, double ms) =>
      bindings.dsp_zigzag_jump(handle, index, ms);

  /// Ramps to the start of the range over [ms], and plays on.
  void jumpStart(double ms) => bindings.dsp_zigzag_jump_start(handle, ms);

  /// Ramps to the end of the range over [ms], and plays on.
  void jumpEnd(double ms) => bindings.dsp_zigzag_jump_end(handle, ms);

  /// Jump `points` on from the current index (back when negative).
  void skip(int points, double ms) =>
      bindings.dsp_zigzag_skip(handle, points, ms);

  /// Ramps to the next point over [ms], and plays on.
  void next(double ms) => bindings.dsp_zigzag_next(handle, ms);

  /// Ramps to the previous point over [ms], and plays on.
  void prev(double ms) => bindings.dsp_zigzag_prev(handle, ms);

  /// Hold the output where it is.
  void stop() => bindings.dsp_zigzag_stop(handle);

  /// Set the output at once and stop. Not finite: ignored.
  void hold(double value) => bindings.dsp_zigzag_hold(handle, value);

  /// The time a bang takes to reach its point. 0 ms by default.
  double get bangDelta => bindings.dsp_zigzag_get_bang_delta(handle);
  set bangDelta(double value) =>
      bindings.dsp_zigzag_set_bang_delta(handle, value);

  /// The first point of the range. 0 by default.
  void setStart(int index) =>
      bindings.dsp_zigzag_set_start(handle, checkUnsigned(index, 'index'));

  /// The last point of the range; negative (the default) for the last point of
  /// the list.
  void setEnd(int index) => bindings.dsp_zigzag_set_end(handle, index);

  /// Sets the range: [first] as [setStart], [last] as [setEnd].
  void bound(int first, int last) =>
      bindings.dsp_zigzag_bound(handle, checkUnsigned(first, 'first'), last);

  /// The play rate: 1 as written, negative backward, 0 holds. Not finite:
  /// ignored.
  double get speed => bindings.dsp_zigzag_get_speed(handle);
  set speed(double value) => bindings.dsp_zigzag_set_speed(handle, value);

  /// What happens at the end of the range. [ZigzagLoop.off] by default.
  ZigzagLoop get loopMode =>
      ZigzagLoop.fromNative(bindings.dsp_zigzag_get_loop_mode(handle));
  set loopMode(ZigzagLoop value) =>
      bindings.dsp_zigzag_set_loop_mode(handle, value.native);

  /// What a bang and an input signal do. [ZigzagMode.start] by default.
  ZigzagMode get mode =>
      ZigzagMode.fromNative(bindings.dsp_zigzag_get_mode(handle));
  set mode(ZigzagMode value) =>
      bindings.dsp_zigzag_set_mode(handle, value.native);

  /// The value of the last sample.
  double get value => bindings.dsp_zigzag_get_value(handle);

  /// The point the running ramp heads for, else the point last reached.
  int get index => bindings.dsp_zigzag_get_index(handle);

  /// Whether a ramp runs.
  bool get isActive => bindings.dsp_zigzag_is_active(handle) != 0;

  /// How many times play reached the end of the range (and stopped, looped or
  /// turned) during the last process call.
  int get ends => bindings.dsp_zigzag_get_ends(handle);

  /// Whether play reached the end of the range during the last process call
  /// ([ends] is not 0).
  bool get finished => bindings.dsp_zigzag_get_finished(handle) != 0;

  /// Back to the state after construction, keeping the capacity.
  void reset() => bindings.dsp_zigzag_reset(handle);

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output] and [indexOut]. [indexOut] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. [indexOut]
  /// gets the point the running ramp heads for, or the point last reached once
  /// play stops.
  int process(DspBlock output, {DspBlock? indexOut, int? length}) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_zigzag_process(
      handle,
      output.pointer,
      DspBlock.optional(n, indexOut, 'indexOut'),
      n,
    );
    keepAlive(indexOut);
    return written;
  }

  /// Produces [length] samples (by default as many as [output] holds), reading
  /// [input] and [speed] per sample (one value per sample), into [output] and
  /// [indexOut]. [indexOut] is optional: pass it only to read it. [input] and
  /// [speed] are optional: leave them out for none. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. [input] is an index in
  /// [ZigzagMode.start] and a trigger in the other modes; [speed] is read at
  /// the first sample of every 128-sample block. [indexOut] gets the point the
  /// running ramp heads for, the point last reached once play stops, or the
  /// input index in [ZigzagMode.start].
  int processSignal(
    DspBlock output, {
    DspBlock? input,
    DspBlock? speed,
    DspBlock? indexOut,
    int? length,
  }) {
    final n = DspBlock.span(length, output);
    final written = bindings.dsp_zigzag_process_signal(
      handle,
      DspBlock.optional(n, input, 'input'),
      DspBlock.optional(n, speed, 'speed'),
      output.pointer,
      DspBlock.optional(n, indexOut, 'indexOut'),
      n,
    );
    keepAlive(input);
    keepAlive(speed);
    keepAlive(indexOut);
    return written;
  }
}

/// The generated accessors of [Techno].
base mixin _TechnoGenerated on DspProcessor {
  /// The most steps, fixed at construction. A step index at or past it is
  /// ignored by a setter and reads 0.
  int get capacity => bindings.dsp_techno_get_capacity(handle);

  /// The steps in use, the first [length] of them, evenly spaced; clamped to 1
  /// .. [capacity].
  int get length => bindings.dsp_techno_get_length(handle);
  set length(int value) =>
      bindings.dsp_techno_set_length(handle, checkUnsigned(value, 'value'));

  /// Step `step`'s pitch in Hz. 440 by default.
  double pitch(int step) =>
      bindings.dsp_techno_get_pitch(handle, checkUnsigned(step, 'step'));

  /// Sets what [pitch] reads for `step` to `hz`.
  void setPitch(int step, double hz) =>
      bindings.dsp_techno_set_pitch(handle, checkUnsigned(step, 'step'), hz);

  /// Step `step`'s amplitude. 1 by default.
  double amplitude(int step) =>
      bindings.dsp_techno_get_amplitude(handle, checkUnsigned(step, 'step'));

  /// Sets what [amplitude] reads for `step` to `value`.
  void setAmplitude(int step, double value) => bindings
      .dsp_techno_set_amplitude(handle, checkUnsigned(step, 'step'), value);

  /// The exponent of the pitch slide into step `step`. 0 (no slide).
  double curve(int step) =>
      bindings.dsp_techno_get_curve(handle, checkUnsigned(step, 'step'));

  /// Sets what [curve] reads for `step` to `exponent`.
  void setCurve(int step, double exponent) => bindings.dsp_techno_set_curve(
    handle,
    checkUnsigned(step, 'step'),
    exponent,
  );

  /// The exponent of the rise of step [step]; 1 by default.
  double attack(int step) =>
      bindings.dsp_techno_get_attack(handle, checkUnsigned(step, 'step'));

  /// Sets what [attack] reads for `step` to `exponent`.
  void setAttack(int step, double exponent) => bindings.dsp_techno_set_attack(
    handle,
    checkUnsigned(step, 'step'),
    exponent,
  );

  /// The exponent of the decay of step [step]; 1 by default.
  double decay(int step) =>
      bindings.dsp_techno_get_decay(handle, checkUnsigned(step, 'step'));

  /// Sets what [decay] reads for `step` to `exponent`.
  void setDecay(int step, double exponent) => bindings.dsp_techno_set_decay(
    handle,
    checkUnsigned(step, 'step'),
    exponent,
  );

  /// Where step `step` starts, as a fraction of the sequence; clamped between
  /// its neighbours. Ignored, and read as 0, at or past the length.
  double position(int step) =>
      bindings.dsp_techno_get_position(handle, checkUnsigned(step, 'step'));

  /// Sets what [position] reads for `step` to `start`.
  void setPosition(int step, double start) => bindings.dsp_techno_set_position(
    handle,
    checkUnsigned(step, 'step'),
    start,
  );

  /// Repeats a pattern of step starts over the sequence: [starts] holds n
  /// increasing values strictly between 0 and 1, where steps 1 .. n of each
  /// segment of n + 1 steps start, as fractions of the segment. With 8 steps,
  /// `[0.66]` swings every pair of steps two thirds to one third. False,
  /// changing nothing, when the length is not a multiple of n + 1 or the values
  /// are out of order or out of range. An empty list spaces the steps evenly.
  bool repeatPositions(List<double> starts) =>
      withFloats(
        starts,
        (p) => bindings.dsp_techno_repeat_positions(handle, p, starts.length),
      ) !=
      0;

  /// Produces [length] samples (by default as many as [phase] holds), reading
  /// [phase] per sample (one value per sample), into [output], [envelope] and
  /// [position]. [envelope] and [position] are optional: pass only the ones you
  /// read. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written. The
  /// pitch in Hz for a 0 .. 1 phase over the sequence. [envelope] gets the
  /// amplitude envelope and [position] the position in steps.
  int process(
    DspBlock output, {
    required DspBlock phase,
    DspBlock? envelope,
    DspBlock? position,
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_techno_process(
      handle,
      phase.pointer,
      output.pointer,
      DspBlock.optional(n, envelope, 'envelope'),
      DspBlock.optional(n, position, 'position'),
      n,
    );
    keepAlive(envelope);
    keepAlive(position);
    return written;
  }
}

/// The generated accessors of [EventSequencer].
base mixin _EventSequencerGenerated on DspProcessor {
  /// The most events stored over all sequences, fixed at construction.
  int get capacity => bindings.dsp_event_sequencer_get_capacity(handle);

  /// The most events one 128-sample block fires, fixed at construction; more
  /// are missed ([missed]).
  int get firedCapacity =>
      bindings.dsp_event_sequencer_get_fired_capacity(handle);

  /// How many events are stored, over all sequences.
  int get size => bindings.dsp_event_sequencer_get_size(handle);

  /// How many events sequence `sequence` holds.
  int count(int sequence) =>
      bindings.dsp_event_sequencer_get_count(handle, sequence);

  /// Delete every event of `sequence`; returns how many went.
  int clear(int sequence) =>
      bindings.dsp_event_sequencer_clear(handle, sequence);

  /// Delete every event of every sequence.
  void clearAll() => bindings.dsp_event_sequencer_clear_all(handle);

  /// The sequence played and recorded into. 0 by default.
  void select(int sequence) =>
      bindings.dsp_event_sequencer_select(handle, sequence);

  /// The sequence played and recorded into ([select]); 0 by default.
  int get selected => bindings.dsp_event_sequencer_get_selected(handle);

  /// The phase of the last sample; 0 before the first.
  double get phase => bindings.dsp_event_sequencer_get_phase(handle);

  /// The sequence of stored event [index] (0 .. [size] - 1, sorted by sequence,
  /// phase and the order they were stored); 0 past the end.
  int eventSequence(int index) =>
      bindings.dsp_event_sequencer_get_event_sequence(
        handle,
        checkUnsigned(index, 'index'),
      );

  /// The phase of stored event [index]; 0 past the end.
  double eventPhase(int index) => bindings.dsp_event_sequencer_get_event_phase(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// The length in bytes of the text of stored event [index]; 0 past the end.
  int eventLength(int index) => bindings.dsp_event_sequencer_get_event_length(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// How many events the last process call fired.
  int get fired => bindings.dsp_event_sequencer_get_fired(handle);

  /// Events the last process call crossed but could not fire because a
  /// 128-sample block fired more than the fired capacity.
  int get missed => bindings.dsp_event_sequencer_get_missed(handle);

  /// Back to the state after construction, keeping the capacities.
  void reset() => bindings.dsp_event_sequencer_reset(handle);
}

/// The generated accessors of [Updown].
base mixin _UpdownGenerated on DspProcessor {
  /// The rise time in milliseconds; 10 by default, below 0 is instant.
  double get up => bindings.dsp_updown_get_up(handle);
  set up(double value) => bindings.dsp_updown_set_up(handle, value);

  /// The fall time in milliseconds; 10 by default, below 0 is instant.
  double get down => bindings.dsp_updown_get_down(handle);
  set down(double value) => bindings.dsp_updown_set_down(handle, value);

  /// The output at the top of the trapezoid. 1 by default.
  double get level => bindings.dsp_updown_get_level(handle);
  set level(double value) => bindings.dsp_updown_set_level(handle, value);

  /// The jump between two samples that counts as the ramp resetting. 0.5 by
  /// default.
  double get resetThreshold => bindings.dsp_updown_get_reset_threshold(handle);
  set resetThreshold(double value) =>
      bindings.dsp_updown_set_reset_threshold(handle, value);

  /// Drop the envelope to 0: the next sample starts a new rise.
  void restart() => bindings.dsp_updown_restart(handle);

  /// The envelope's position, 0..1 (the output is this times the level).
  double get envelope => bindings.dsp_updown_get_envelope(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. The envelope for a ramp or gate input.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_updown_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [ShapeEnvelope].
base mixin _ShapeEnvelopeGenerated on DspProcessor {
  /// The most breakpoints, fixed at construction.
  int get capacity => bindings.dsp_shape_envelope_get_capacity(handle);

  /// The breakpoints of the playing envelope.
  int get count => bindings.dsp_shape_envelope_get_count(handle);

  /// The initial value of the playing envelope.
  double get initial => bindings.dsp_shape_envelope_get_initial(handle);

  /// The value of breakpoint [point]; 0 past the count.
  double value(int point) => bindings.dsp_shape_envelope_get_value(
    handle,
    checkUnsigned(point, 'point'),
  );

  /// The time (ms) of breakpoint [point]; 0 past the count.
  double time(int point) => bindings.dsp_shape_envelope_get_time(
    handle,
    checkUnsigned(point, 'point'),
  );

  /// The curve (-1 .. 1) of breakpoint [point]; 0 past the count.
  double curve(int point) => bindings.dsp_shape_envelope_get_curve(
    handle,
    checkUnsigned(point, 'point'),
  );

  /// Whether an envelope waits for the next start (sync update).
  bool get isPending => bindings.dsp_shape_envelope_is_pending(handle) != 0;

  /// How many leading segments play at their own times. 0 by default.
  int get constant => bindings.dsp_shape_envelope_get_constant(handle);
  set constant(int value) => bindings.dsp_shape_envelope_set_constant(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Play segments with their curvature. Off by default.
  bool get curved => bindings.dsp_shape_envelope_get_curved(handle) != 0;
  set curved(bool value) =>
      bindings.dsp_shape_envelope_set_curved(handle, value ? 1 : 0);

  /// Hold a new envelope until the next start of the ramp. Off by default.
  bool get syncUpdate =>
      bindings.dsp_shape_envelope_get_sync_update(handle) != 0;
  set syncUpdate(bool value) =>
      bindings.dsp_shape_envelope_set_sync_update(handle, value ? 1 : 0);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. The envelope for a ramp input.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_shape_envelope_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [TriggeredRamp].
base mixin _TriggeredRampGenerated on DspProcessor {
  /// The ramp's length in milliseconds. 100 by default.
  double get duration => bindings.dsp_triggered_ramp_get_duration(handle);
  set duration(double value) =>
      bindings.dsp_triggered_ramp_set_duration(handle, value);

  /// The value the ramp starts from; 0 by default.
  double get start => bindings.dsp_triggered_ramp_get_start(handle);
  set start(double value) =>
      bindings.dsp_triggered_ramp_set_start(handle, value);

  /// The value the ramp ends on; 1 by default.
  double get end => bindings.dsp_triggered_ramp_get_end(handle);
  set end(double value) => bindings.dsp_triggered_ramp_set_end(handle, value);

  /// Curvature, -1 to 1 (clamped); 0 is linear.
  double get curve => bindings.dsp_triggered_ramp_get_curve(handle);
  set curve(double value) =>
      bindings.dsp_triggered_ramp_set_curve(handle, value);

  /// When the duration is read. [RampDurationMode.atStart] by default.
  RampDurationMode get mode =>
      RampDurationMode.fromNative(bindings.dsp_triggered_ramp_get_mode(handle));
  set mode(RampDurationMode value) =>
      bindings.dsp_triggered_ramp_set_mode(handle, value.native);

  /// Output 0 once the ramp has ended and before the first trigger. Off by
  /// default.
  bool get resetToZero =>
      bindings.dsp_triggered_ramp_get_reset_to_zero(handle) != 0;
  set resetToZero(bool value) =>
      bindings.dsp_triggered_ramp_set_reset_to_zero(handle, value ? 1 : 0);

  /// A trigger restarts a running ramp. Off by default.
  bool get retrigger => bindings.dsp_triggered_ramp_get_retrigger(handle) != 0;
  set retrigger(bool value) =>
      bindings.dsp_triggered_ramp_set_retrigger(handle, value ? 1 : 0);

  /// Whether a ramp runs.
  bool get isRunning => bindings.dsp_triggered_ramp_is_running(handle) != 0;

  /// The phase of the current or last ramp, 0..1.
  double get phase => bindings.dsp_triggered_ramp_get_phase(handle);

  /// Produces [length] samples (by default as many as [trigger] holds), reading
  /// [trigger] per sample (one value per sample), into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written. The ramp for a trigger
  /// signal, at the set duration, start and end.
  int process(DspBlock output, {required DspBlock trigger, int? length}) {
    final n = DspBlock.span(length, trigger);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_triggered_ramp_process(
      handle,
      trigger.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [trigger] holds), reading
  /// [trigger], [duration], [start] and [end] per sample (one value per
  /// sample), into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. The ramp with a per-sample duration (ms), start and end.
  int processSignal(
    DspBlock output, {
    required DspBlock trigger,
    required DspBlock duration,
    required DspBlock start,
    required DspBlock end,
    int? length,
  }) {
    final n = DspBlock.span(length, trigger);
    DspBlock.check(n, duration, 'duration');
    DspBlock.check(n, start, 'start');
    DspBlock.check(n, end, 'end');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_triggered_ramp_process_signal(
      handle,
      trigger.pointer,
      duration.pointer,
      start.pointer,
      end.pointer,
      output.pointer,
      n,
    );
  }
}
