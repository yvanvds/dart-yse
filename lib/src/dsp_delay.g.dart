// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_delay.h of the pinned engine.

part of 'dsp_delay.dart';

/// The generated accessors of [Comb].
base mixin _CombGenerated on DspProcessor {
  /// Sets [feedforwardDelay] and [feedbackDelay] to [ms], as Max's `comb~` has
  /// one delay for both.
  void setDelay(double ms) => bindings.dsp_comb_set_delay(handle, ms);

  /// The delay of the feedforward path in ms, clamped to one sample ..
  /// [capacity] when used; 0 by default. Not finite: ignored.
  double get feedforwardDelay =>
      bindings.dsp_comb_get_feedforward_delay(handle);
  set feedforwardDelay(double value) =>
      bindings.dsp_comb_set_feedforward_delay(handle, value);

  /// The delay of the feedback path in ms, clamped to one sample .. [capacity]
  /// when used; 0 by default. Not finite: ignored.
  double get feedbackDelay => bindings.dsp_comb_get_feedback_delay(handle);
  set feedbackDelay(double value) =>
      bindings.dsp_comb_set_feedback_delay(handle, value);

  /// The gain `a` of the direct input; 0 by default. Not finite: ignored.
  double get gain => bindings.dsp_comb_get_gain(handle);
  set gain(double value) => bindings.dsp_comb_set_gain(handle, value);

  /// The gain `b` of the delayed input; 0 by default. Not finite: ignored.
  double get feedforward => bindings.dsp_comb_get_feedforward(handle);
  set feedforward(double value) =>
      bindings.dsp_comb_set_feedforward(handle, value);

  /// The gain `c` of the delayed output, clamped to -1 .. 1; 0 by default. At 1
  /// or -1 the comb rings until [clear]. Not finite: ignored.
  double get feedback => bindings.dsp_comb_get_feedback(handle);
  set feedback(double value) => bindings.dsp_comb_set_feedback(handle, value);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_comb_clear(handle);

  /// The maximum delay in ms, fixed at construction.
  double get maximumDelay => bindings.dsp_comb_get_maximum_delay(handle);

  /// The longest delay in ms at the live sample rate: [maximumDelay], or less
  /// above the sample rate the memory was sized for.
  double get capacity => bindings.dsp_comb_get_capacity(handle);

  /// The feedforward delay in samples at the live sample rate, after clamping.
  double get feedforwardSamples =>
      bindings.dsp_comb_get_feedforward_samples(handle);

  /// The feedback delay in samples at the live sample rate, after clamping.
  double get feedbackSamples => bindings.dsp_comb_get_feedback_samples(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_comb_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_comb_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [delay], [gain], [feedforward] and [feedback] per
  /// sample (one value per sample), into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. Both delays come from [delay] (ms),
  /// as Max's `comb~` reads them. The signals also set the settings: the last
  /// values read stay.
  int processSignals(
    DspBlock input,
    DspBlock output, {
    required DspBlock delay,
    required DspBlock gain,
    required DspBlock feedforward,
    required DspBlock feedback,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, delay, 'delay');
    DspBlock.check(n, gain, 'gain');
    DspBlock.check(n, feedforward, 'feedforward');
    DspBlock.check(n, feedback, 'feedback');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_comb_process_signals(
      handle,
      input.pointer,
      delay.pointer,
      gain.pointer,
      feedforward.pointer,
      feedback.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [feedforwardDelay], [feedbackDelay], [gain],
  /// [feedforward] and [feedback] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The two delays (ms) read apart, as Max's `teeth~` reads them. The signals
  /// also set the settings: the last values read stay.
  int processTeeth(
    DspBlock input,
    DspBlock output, {
    required DspBlock feedforwardDelay,
    required DspBlock feedbackDelay,
    required DspBlock gain,
    required DspBlock feedforward,
    required DspBlock feedback,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, feedforwardDelay, 'feedforwardDelay');
    DspBlock.check(n, feedbackDelay, 'feedbackDelay');
    DspBlock.check(n, gain, 'gain');
    DspBlock.check(n, feedforward, 'feedforward');
    DspBlock.check(n, feedback, 'feedback');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_comb_process_teeth(
      handle,
      input.pointer,
      feedforwardDelay.pointer,
      feedbackDelay.pointer,
      gain.pointer,
      feedforward.pointer,
      feedback.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [DelayLine].
base mixin _DelayLineGenerated on DspProcessor {
  /// The longest delay in ms, clamped to 0 .. [capacity]. Setting it clears the
  /// line.
  double get maximumDelay => bindings.dsp_delay_line_get_maximum_delay(handle);
  set maximumDelay(double value) =>
      bindings.dsp_delay_line_set_maximum_delay(handle, value);

  /// The longest [maximumDelay] the memory allows, in ms.
  double get capacity => bindings.dsp_delay_line_get_capacity(handle);

  /// Starts a block: the taps read relative to where the line is now. Call it
  /// once per block, before [write] and the tap reads.
  void beginBlock() => bindings.dsp_delay_line_begin_block(handle);

  /// Silences the whole line.
  void clear() => bindings.dsp_delay_line_clear(handle);

  /// Whether the line is frozen: it records nothing new and loops the last
  /// [maximumDelay] ms it holds, so the taps replay them. Off by default.
  bool get isFrozen => bindings.dsp_delay_line_is_frozen(handle) != 0;
  set isFrozen(bool value) =>
      bindings.dsp_delay_line_set_frozen(handle, value ? 1 : 0);
}

/// The generated accessors of [DelayTap].
base mixin _DelayTapGenerated on DspProcessor {}

/// The generated accessors of [SampleDelay].
base mixin _SampleDelayGenerated on DspProcessor {
  /// The memory in samples, fixed at construction: the longest [maximumDelay].
  int get memory => bindings.dsp_sample_delay_get_memory(handle);

  /// The longest delay in samples, clamped to 0 .. [memory]; the memory by
  /// default. Setting it clears the line.
  int get maximumDelay => bindings.dsp_sample_delay_get_maximum_delay(handle);
  set maximumDelay(int value) => bindings.dsp_sample_delay_set_maximum_delay(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The delay as last set: in samples, or in ms after [setDelayMs]
  /// ([isDelayMs]). Setting it sets the delay in whole samples (a fraction is
  /// dropped), clamped to 0 .. [maximumDelay] when used; 0 by default. Not
  /// finite: ignored.
  double get delay => bindings.dsp_sample_delay_get_delay(handle);
  set delay(double value) => bindings.dsp_sample_delay_set_delay(handle, value);

  /// Sets the delay in ms, converted at the live sample rate at the start of
  /// every block and rounded to the nearest sample. Not finite: ignored.
  void setDelayMs(double ms) =>
      bindings.dsp_sample_delay_set_delay_ms(handle, ms);

  /// Whether the delay was last set in ms ([setDelayMs]).
  bool get isDelayMs => bindings.dsp_sample_delay_is_delay_ms(handle) != 0;

  /// The delay in whole samples the next block heads for, at the live sample
  /// rate and after clamping.
  int get delaySamples => bindings.dsp_sample_delay_get_delay_samples(handle);

  /// The crossfade time in ms for a change of delay; 0 (the default) jumps.
  /// Below 0 or not finite: ignored.
  double get ramp => bindings.dsp_sample_delay_get_ramp(handle);
  set ramp(double value) => bindings.dsp_sample_delay_set_ramp(handle, value);

  /// Whether a crossfade is under way.
  bool get isRamping => bindings.dsp_sample_delay_is_ramping(handle) != 0;

  /// Silences the line.
  void clear() => bindings.dsp_sample_delay_clear(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_sample_delay_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_sample_delay_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [delay] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The delay in samples comes from [delay], interpolated between whole
  /// samples and clamped to 0 .. [maximumDelay]. It bypasses the ramp and
  /// leaves [delay] alone.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock delay,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, delay, 'delay');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_sample_delay_process_signal(
      handle,
      input.pointer,
      delay.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [PitchShifter].
base mixin _PitchShifterGenerated on DspProcessor {
  /// The pitch ratio: 2 an octave up, 0.5 an octave down, 1 (the default)
  /// unchanged. Held to 0.25 .. 4; not finite: ignored.
  double get ratio => bindings.dsp_pitch_shifter_get_ratio(handle);
  set ratio(double value) =>
      bindings.dsp_pitch_shifter_set_ratio(handle, value);

  /// The shift in cents: 100 a semitone up, -1200 an octave down. Setting it
  /// sets [ratio] to [centsToRatio] of it.
  double get cents => bindings.dsp_pitch_shifter_get_cents(handle);
  set cents(double value) =>
      bindings.dsp_pitch_shifter_set_cents(handle, value);

  /// Whether [processShift] reads its shift in cents rather than as a ratio
  /// (the default).
  bool get usesCents => bindings.dsp_pitch_shifter_get_uses_cents(handle) != 0;
  set usesCents(bool value) =>
      bindings.dsp_pitch_shifter_set_uses_cents(handle, value ? 1 : 0);

  /// The algorithm; [PitchQuality.basic] by default. A change starts afresh:
  /// silence for [latency] samples.
  PitchQuality get quality =>
      PitchQuality.fromNative(bindings.dsp_pitch_shifter_get_quality(handle));
  set quality(PitchQuality value) =>
      bindings.dsp_pitch_shifter_set_quality(handle, value.native);

  /// Whether the granular qualities keep the latency of the farthest ratio for
  /// every ratio, rather than the least the ratio needs (the default). The
  /// phase vocoder's latency is constant either way.
  bool get constantLatency =>
      bindings.dsp_pitch_shifter_get_constant_latency(handle) != 0;
  set constantLatency(bool value) =>
      bindings.dsp_pitch_shifter_set_constant_latency(handle, value ? 1 : 0);

  /// Whether the shifter shifts (the default) rather than pass the input
  /// straight through, with no delay. Turning it on starts afresh.
  bool get isEnabled => bindings.dsp_pitch_shifter_is_enabled(handle) != 0;
  set isEnabled(bool value) =>
      bindings.dsp_pitch_shifter_set_enabled(handle, value ? 1 : 0);

  /// Samples from the input to the output: in the granular qualities the delay
  /// at the centre of a grain that starts now, in the phase vocoder the frame
  /// size, 0 when not [isEnabled].
  int get latency => bindings.dsp_pitch_shifter_get_latency(handle);

  /// Silences the delay line and the phase vocoder, and starts the grains and
  /// frames afresh.
  void reset() => bindings.dsp_pitch_shifter_reset(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_pitch_shifter_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [shift] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The shift comes from [shift], a ratio or, with [usesCents], cents: a grain
  /// takes the value at the sample it starts, a frame at the sample it
  /// completes. [ratio] is the last finite value read.
  int processShift(
    DspBlock input,
    DspBlock output, {
    required DspBlock shift,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, shift, 'shift');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_pitch_shifter_process_shift(
      handle,
      input.pointer,
      shift.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Tuning].
base mixin _TuningGenerated on DspProcessor {
  /// The A the base note is reckoned from, in Hz; 440 by default. At or below
  /// 0, or not finite: ignored.
  double get standardPitch => bindings.dsp_tuning_get_standard_pitch(handle);
  set standardPitch(double value) =>
      bindings.dsp_tuning_set_standard_pitch(handle, value);

  /// Sets the chromatic scale, every note enabled; the base and the standard
  /// pitch stay.
  void chromatic() => bindings.dsp_tuning_chromatic(handle);

  /// Sets the degrees above the base, in cents, as a Scala note list does
  /// (`[200, 400, 500, 700, 900, 1100]` the major scale); values not strictly
  /// between 0 and 1200 are skipped. The enabled notes stay.
  void setNotes(List<double> cents) {
    withFloats(
      cents,
      (p) => bindings.dsp_tuning_set_notes(handle, p, cents.length),
    );
  }

  /// How many degrees the scale has, degree 0 (the base) included.
  int get size => bindings.dsp_tuning_get_size(handle);

  /// Degree [index] in cents above the base; 0 for degree 0 and past the last.
  double note(int index) =>
      bindings.dsp_tuning_get_note(handle, checkUnsigned(index, 'index'));

  /// The base note in semitones above C, taken mod 12 (0 C, 9 A, 11 B); 0 by
  /// default.
  int get base => bindings.dsp_tuning_get_base(handle);
  set base(int value) => bindings.dsp_tuning_set_base(handle, value);

  /// The enabled degrees as a mask, bit i for degree i; every bit by default.
  /// Only an enabled degree is a target.
  int get enabledMask => bindings.dsp_tuning_get_enabled(handle);
  set enabledMask(int value) => bindings.dsp_tuning_set_enabled(handle, value);

  /// Enables degree [index] or not; an index of 64 or more is ignored.
  void enable(int index, bool on) => bindings.dsp_tuning_enable(
    handle,
    checkUnsigned(index, 'index'),
    on ? 1 : 0,
  );

  /// Whether degree [index] is a degree and enabled.
  bool isEnabled(int index) =>
      bindings.dsp_tuning_is_enabled(handle, checkUnsigned(index, 'index')) !=
      0;

  /// Enables every degree.
  void enableAll() => bindings.dsp_tuning_enable_all(handle);

  /// Enables (a [velocity] above 0) or disables the degree the note number
  /// [note] falls on: `(note - base) mod size`.
  void midiNote(int note, int velocity) =>
      bindings.dsp_tuning_midi_note(handle, note, velocity);
}

/// The generated accessors of [Retune].
base mixin _RetuneGenerated on DspProcessor {
  /// How much of the deviation is corrected, in percent: 0 none, 100 (the
  /// default) onto the note. Held to 0 .. 100; not finite: ignored.
  double get amount => bindings.dsp_retune_get_amount(handle);
  set amount(double value) => bindings.dsp_retune_set_amount(handle, value);

  /// The deviation in cents, either way, left uncorrected; 0 by default. Below
  /// 0 is 0; not finite: ignored.
  double get threshold => bindings.dsp_retune_get_threshold(handle);
  set threshold(double value) =>
      bindings.dsp_retune_set_threshold(handle, value);

  /// How periodic a sound must be to count as pitched, the pitch tracker's
  /// tolerance, 0 .. 1; 0.3 by default. Higher passes noisier sound as pitched.
  double get ambience => bindings.dsp_retune_get_ambience(handle);
  set ambience(double value) => bindings.dsp_retune_set_ambience(handle, value);

  /// The time constant in ms of the glide the applied correction follows
  /// [correction] with; 0 (the default) applies it at once. Below 0 is 0; not
  /// finite: ignored.
  double get slur => bindings.dsp_retune_get_slur(handle);
  set slur(double value) => bindings.dsp_retune_set_slur(handle, value);

  /// The [sibilance] in percent above which the input passes uncorrected; 100
  /// (never) by default. Not finite: ignored.
  double get bypass => bindings.dsp_retune_get_bypass(handle);
  set bypass(double value) => bindings.dsp_retune_set_bypass(handle, value);

  /// The time between analyses in samples, held to 16 .. 4096; 256 by default,
  /// and setting 0 restores it.
  int get period => bindings.dsp_retune_get_period(handle);
  set period(int value) =>
      bindings.dsp_retune_set_period(handle, checkUnsigned(value, 'value'));

  /// The shifter's algorithm; [PitchQuality.basic] by default. A change starts
  /// the shifter afresh.
  PitchQuality get quality =>
      PitchQuality.fromNative(bindings.dsp_retune_get_quality(handle));
  set quality(PitchQuality value) =>
      bindings.dsp_retune_set_quality(handle, value.native);

  /// Whether the input is retuned (the default) rather than passed straight
  /// through, with no delay.
  bool get isEnabled => bindings.dsp_retune_is_enabled(handle) != 0;
  set isEnabled(bool value) =>
      bindings.dsp_retune_set_enabled(handle, value ? 1 : 0);

  /// Whether the process calls' `pitch` output carries the detected pitch
  /// rather than zeros (the default), also while not retuning.
  bool get pitchDetection =>
      bindings.dsp_retune_get_pitch_detection(handle) != 0;
  set pitchDetection(bool value) =>
      bindings.dsp_retune_set_pitch_detection(handle, value ? 1 : 0);

  /// The lowest pitch the tracker reports, in Hz.
  double get trackerMinFrequency =>
      bindings.dsp_retune_get_tracker_min_frequency(handle);
  set trackerMinFrequency(double value) =>
      bindings.dsp_retune_set_tracker_min_frequency(handle, value);

  /// The highest pitch the tracker reports, in Hz.
  double get trackerMaxFrequency =>
      bindings.dsp_retune_get_tracker_max_frequency(handle);
  set trackerMaxFrequency(double value) =>
      bindings.dsp_retune_set_tracker_max_frequency(handle, value);

  /// The tracker's analysis buffer in samples, as [PitchTracker.size]; 2048 by
  /// default.
  int get trackerSize => bindings.dsp_retune_get_tracker_size(handle);
  set trackerSize(int value) => bindings.dsp_retune_set_tracker_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The tracker's gate: an analysis whose peak amplitude is below it finds no
  /// pitch.
  double get trackerThreshold =>
      bindings.dsp_retune_get_tracker_threshold(handle);
  set trackerThreshold(double value) =>
      bindings.dsp_retune_set_tracker_threshold(handle, value);

  /// The tracker's latency: half its size, in samples. A new pitch is heard
  /// about this late.
  int get trackerLatency => bindings.dsp_retune_get_tracker_latency(handle);

  /// Samples from the input to the output: the shifter's latency, which moves
  /// with the correction in the granular qualities.
  int get latency => bindings.dsp_retune_get_latency(handle);

  /// Starts over: the tracker's history and the shifter silent, no pitch, no
  /// correction. The settings stay.
  void reset() => bindings.dsp_retune_reset(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output] and [pitch]. [pitch] is optional: pass it only to
  /// read it. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Corrects toward the tuning. [pitch] gets the detected pitch in Hz per
  /// sample, with [pitchDetection] on.
  int process(DspBlock input, DspBlock output, {DspBlock? pitch, int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_retune_process(
      handle,
      input.pointer,
      output.pointer,
      DspBlock.optional(n, pitch, 'pitch'),
      n,
    );
    keepAlive(pitch);
    return written;
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [lock] and [detune] per sample (one value per sample),
  /// into [output] and [pitch]. [pitch] is optional: pass it only to read it.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written. Where
  /// [lock] holds a frequency above 0 (Hz), that frequency is the target
  /// instead of the tuning; [detune] (cents) is added to the correction. A
  /// value that is not finite counts as 0. [pitch] gets the detected pitch in
  /// Hz per sample, with [pitchDetection] on.
  int processLock(
    DspBlock input,
    DspBlock output, {
    required DspBlock lock,
    required DspBlock detune,
    DspBlock? pitch,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, lock, 'lock');
    DspBlock.check(n, detune, 'detune');
    DspBlock.check(n, output, 'output');
    final written = bindings.dsp_retune_process_lock(
      handle,
      input.pointer,
      lock.pointer,
      detune.pointer,
      output.pointer,
      DspBlock.optional(n, pitch, 'pitch'),
      n,
    );
    keepAlive(pitch);
    return written;
  }

  /// The pitch of the last analysis in Hz; 0 when it found none.
  double get frequency => bindings.dsp_retune_get_frequency(handle);

  /// The zero crossings, in percent of the samples.
  double get sibilance => bindings.dsp_retune_get_sibilance(handle);

  /// The correction of the last 16-sample chunk in cents, before the detune.
  double get correction => bindings.dsp_retune_get_correction(handle);

  /// The correction the shifter got at the last sample, in cents, after the
  /// [slur] glide and before the detune.
  double get applied => bindings.dsp_retune_get_applied(handle);
}

/// The generated accessors of [FrequencyShifter].
base mixin _FrequencyShifterGenerated on DspProcessor {
  /// The shift in Hz, 0 by default; a negative shift swaps the outputs. The
  /// last one set or read by [processShift]. Not finite: ignored.
  double get shift => bindings.dsp_frequency_shifter_get_shift(handle);
  set shift(double value) =>
      bindings.dsp_frequency_shifter_set_shift(handle, value);

  /// Sets the filter state to 0; the phase runs on.
  void clear() => bindings.dsp_frequency_shifter_clear(handle);

  /// Sets the oscillator phase, in cycles, wrapped into 0 .. 1; at 0 the next
  /// output sample of both outputs is the input through the allpasses.
  void resetPhase(double phase) =>
      bindings.dsp_frequency_shifter_reset_phase(handle, phase);

  /// The oscillator phase the next sample uses, in 0 .. 1.
  double get phase => bindings.dsp_frequency_shifter_get_phase(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [up] and [down]. Every output is optional: pass only the
  /// ones you read. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written. [up] gets the input shifted up by [shift], [down] shifted down.
  int process(DspBlock input, {DspBlock? up, DspBlock? down, int? length}) {
    final n = DspBlock.span(length, input);
    final written = bindings.dsp_frequency_shifter_process(
      handle,
      input.pointer,
      DspBlock.optional(n, up, 'up'),
      DspBlock.optional(n, down, 'down'),
      n,
    );
    keepAlive(up);
    keepAlive(down);
    return written;
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [shift] per sample (one value per sample), into [up]
  /// and [down]. Every output is optional: pass only the ones you read. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written. The shift in Hz
  /// comes from [shift]; the last finite value read stays as the setting. [up]
  /// gets the input shifted up, [down] shifted down.
  int processShift(
    DspBlock input, {
    required DspBlock shift,
    DspBlock? up,
    DspBlock? down,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, shift, 'shift');
    final written = bindings.dsp_frequency_shifter_process_shift(
      handle,
      input.pointer,
      shift.pointer,
      DspBlock.optional(n, up, 'up'),
      DspBlock.optional(n, down, 'down'),
      n,
    );
    keepAlive(up);
    keepAlive(down);
    return written;
  }
}
