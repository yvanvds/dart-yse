// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_filters.h of the pinned engine.

part of 'dsp_filters.dart';

/// The generated accessors of [OnePole].
base mixin _OnePoleGenerated on DspProcessor {
  /// The cutoff, read as [mode] says (in Hz by default). Non-finite: ignored.
  double get frequency => bindings.dsp_one_pole_get_frequency(handle);
  set frequency(double value) =>
      bindings.dsp_one_pole_set_frequency(handle, value);

  /// How [frequency] is read; [FrequencyMode.hz] by default.
  FrequencyMode get mode =>
      FrequencyMode.fromNative(bindings.dsp_one_pole_get_mode(handle));
  set mode(FrequencyMode value) =>
      bindings.dsp_one_pole_set_mode(handle, value.native);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_one_pole_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_one_pole_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [frequency] per sample (one value per sample, which
  /// also updates the matching setting), into [output]. Every block must hold
  /// at least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. The frequency is taken from the
  /// first sample of each 128-sample block of `frequency`, as the engine reads
  /// a signal frequency.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock frequency,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, frequency, 'frequency');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_one_pole_process_signal(
      handle,
      input.pointer,
      frequency.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_one_pole_process_sample(handle, input);
}

/// The generated accessors of [Lores].
base mixin _LoresGenerated on DspProcessor {
  /// The cutoff in Hz, as set; the filter reads it clamped to 0 .. half the
  /// sample rate. A cutoff of 0 passes nothing. Non-finite: ignored.
  double get cutoff => bindings.dsp_lores_get_cutoff(handle);
  set cutoff(double value) => bindings.dsp_lores_set_cutoff(handle, value);

  /// The resonance, as set: 0 (no peak, the flat Butterworth response) .. 1 (a
  /// sharp, ringing peak at the cutoff). The filter reads it clamped to 0 ..
  /// 0.999.
  double get resonance => bindings.dsp_lores_get_resonance(handle);
  set resonance(double value) =>
      bindings.dsp_lores_set_resonance(handle, value);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_lores_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_lores_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [cutoff] and [resonance] per sample (one value per
  /// sample, which also updates the matching settings), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock cutoff,
    required DspBlock resonance,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, cutoff, 'cutoff');
    DspBlock.check(n, resonance, 'resonance');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_lores_process_signal(
      handle,
      input.pointer,
      cutoff.pointer,
      resonance.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_lores_process_sample(handle, input);
}

/// The generated accessors of [Reson].
base mixin _ResonGenerated on DspProcessor {
  /// The gain at the center frequency, exactly, whatever the frequency and the
  /// Q. Any finite number, negative included.
  double get gain => bindings.dsp_reson_get_gain(handle);
  set gain(double value) => bindings.dsp_reson_set_gain(handle, value);

  /// The center frequency in Hz, as set; the filter reads it clamped to 0 ..
  /// half the sample rate. Non-finite: ignored.
  double get frequency => bindings.dsp_reson_get_frequency(handle);
  set frequency(double value) =>
      bindings.dsp_reson_set_frequency(handle, value);

  /// The Q (the center frequency over the bandwidth), as set; the filter reads
  /// it clamped to 0.01 .. 10000.
  double get q => bindings.dsp_reson_get_q(handle);
  set q(double value) => bindings.dsp_reson_set_q(handle, value);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_reson_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reson_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [gain], [frequency] and [q] per sample (one value per
  /// sample, which also updates the matching settings), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock gain,
    required DspBlock frequency,
    required DspBlock q,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, gain, 'gain');
    DspBlock.check(n, frequency, 'frequency');
    DspBlock.check(n, q, 'q');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reson_process_signal(
      handle,
      input.pointer,
      gain.pointer,
      frequency.pointer,
      q.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_reson_process_sample(handle, input);
}

/// The generated accessors of [StateVariableFilter].
base mixin _StateVariableFilterGenerated on DspProcessor {
  /// The center frequency, read as [mode] says, within 0 .. a quarter of the
  /// sample rate.
  double get frequency => bindings.dsp_svf_get_frequency(handle);
  set frequency(double value) => bindings.dsp_svf_set_frequency(handle, value);

  /// The resonance: 0 (no peak) .. 1 (the sharpest), clamped.
  double get resonance => bindings.dsp_svf_get_resonance(handle);
  set resonance(double value) => bindings.dsp_svf_set_resonance(handle, value);

  /// How [frequency] is read; [FrequencyMode.hz] by default.
  FrequencyMode get mode =>
      FrequencyMode.fromNative(bindings.dsp_svf_get_mode(handle));
  set mode(FrequencyMode value) =>
      bindings.dsp_svf_set_mode(handle, value.native);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_svf_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [lowpass], [highpass], [bandpass] and [notch]. Every
  /// output is optional: pass only the ones you read. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int process(
    DspBlock input, {
    DspBlock? lowpass,
    DspBlock? highpass,
    DspBlock? bandpass,
    DspBlock? notch,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final written = bindings.dsp_svf_process(
      handle,
      input.pointer,
      DspBlock.optional(n, lowpass, 'lowpass'),
      DspBlock.optional(n, highpass, 'highpass'),
      DspBlock.optional(n, bandpass, 'bandpass'),
      DspBlock.optional(n, notch, 'notch'),
      n,
    );
    keepAlive(lowpass);
    keepAlive(highpass);
    keepAlive(bandpass);
    keepAlive(notch);
    return written;
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [frequency] and [resonance] per sample (one value per
  /// sample, which also updates the matching settings), into [lowpass],
  /// [highpass], [bandpass] and [notch]. Every output is optional: pass only
  /// the ones you read. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written.
  int processSignal(
    DspBlock input, {
    required DspBlock frequency,
    required DspBlock resonance,
    DspBlock? lowpass,
    DspBlock? highpass,
    DspBlock? bandpass,
    DspBlock? notch,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, frequency, 'frequency');
    DspBlock.check(n, resonance, 'resonance');
    final written = bindings.dsp_svf_process_signal(
      handle,
      input.pointer,
      frequency.pointer,
      resonance.pointer,
      DspBlock.optional(n, lowpass, 'lowpass'),
      DspBlock.optional(n, highpass, 'highpass'),
      DspBlock.optional(n, bandpass, 'bandpass'),
      DspBlock.optional(n, notch, 'notch'),
      n,
    );
    keepAlive(lowpass);
    keepAlive(highpass);
    keepAlive(bandpass);
    keepAlive(notch);
    return written;
  }
}

/// The generated accessors of [Allpass].
base mixin _AllpassGenerated on DspProcessor {
  /// The delay in milliseconds, clamped to one sample .. the maximum delay. A
  /// fractional delay is interpolated.
  double get delay => bindings.dsp_allpass_get_delay(handle);
  set delay(double value) => bindings.dsp_allpass_set_delay(handle, value);

  /// The gain of the feedforward and feedback paths, clamped to -1 .. 1. A gain
  /// of 0 is a plain delay.
  double get gain => bindings.dsp_allpass_get_gain(handle);
  set gain(double value) => bindings.dsp_allpass_set_gain(handle, value);

  /// The maximum delay in milliseconds, fixed at construction.
  double get maximumDelay => bindings.dsp_allpass_get_maximum_delay(handle);

  /// The longest delay in ms at the live sample rate.
  double get capacity => bindings.dsp_allpass_get_capacity(handle);

  /// The delay in samples the filter reads at the live sample rate.
  double get delaySamples => bindings.dsp_allpass_get_delay_samples(handle);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_allpass_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_allpass_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [delay] and [gain] per sample (one value per sample,
  /// which also updates the matching settings), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written. `delay` in ms.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock delay,
    required DspBlock gain,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, delay, 'delay');
    DspBlock.check(n, gain, 'gain');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_allpass_process_signal(
      handle,
      input.pointer,
      delay.pointer,
      gain.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_allpass_process_sample(handle, input);
}

/// The generated accessors of [PhaseShift].
base mixin _PhaseShiftGenerated on DspProcessor {
  /// The center frequency in Hz, where the phase has turned by 180 degrees;
  /// 1000 by default.
  double get frequency => bindings.dsp_phase_shift_get_frequency(handle);
  set frequency(double value) =>
      bindings.dsp_phase_shift_set_frequency(handle, value);

  /// The Q: the higher, the narrower the band over which the phase turns; 1 by
  /// default.
  double get q => bindings.dsp_phase_shift_get_q(handle);
  set q(double value) => bindings.dsp_phase_shift_set_q(handle, value);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_phase_shift_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phase_shift_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [frequency] and [q] per sample (one value per sample,
  /// which also updates the matching settings), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock frequency,
    required DspBlock q,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, frequency, 'frequency');
    DspBlock.check(n, q, 'q');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phase_shift_process_signal(
      handle,
      input.pointer,
      frequency.pointer,
      q.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_phase_shift_process_sample(handle, input);
}

/// The generated accessors of [BiquadCascade].
base mixin _BiquadCascadeGenerated on DspProcessor {
  /// The sections in use: the last [setCoefficients] list's length over five,
  /// at most [capacity].
  int get sections => bindings.dsp_biquad_cascade_get_sections(handle);

  /// The most sections the cascade holds, fixed at construction.
  int get capacity => bindings.dsp_biquad_cascade_get_capacity(handle);

  /// Smooth coefficient changes (on by default).
  bool get smooth => bindings.dsp_biquad_cascade_get_smooth(handle) != 0;
  set smooth(bool value) =>
      bindings.dsp_biquad_cascade_set_smooth(handle, value ? 1 : 0);

  /// Pass the input unchanged while on.
  bool get bypass => bindings.dsp_biquad_cascade_get_bypass(handle) != 0;
  set bypass(bool value) =>
      bindings.dsp_biquad_cascade_set_bypass(handle, value ? 1 : 0);

  /// Output silence while on (unless bypassed).
  bool get zero => bindings.dsp_biquad_cascade_get_zero(handle) != 0;
  set zero(bool value) =>
      bindings.dsp_biquad_cascade_set_zero(handle, value ? 1 : 0);

  /// Sets the coefficients and state of every section to 0.
  void clear() => bindings.dsp_biquad_cascade_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_biquad_cascade_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_biquad_cascade_process_sample(handle, input);
}

/// The generated accessors of [Crossover].
base mixin _CrossoverGenerated on DspProcessor {
  /// The crossover frequency in Hz, clamped to 0 .. 0.49 times the sample rate.
  /// At the cutoff each band is 3 dB down.
  double get cutoff => bindings.dsp_crossover_get_cutoff(handle);
  set cutoff(double value) => bindings.dsp_crossover_set_cutoff(handle, value);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_crossover_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [lowpass] and [highpass]. Every output is optional: pass
  /// only the ones you read. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(
    DspBlock input, {
    DspBlock? lowpass,
    DspBlock? highpass,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final written = bindings.dsp_crossover_process(
      handle,
      input.pointer,
      DspBlock.optional(n, lowpass, 'lowpass'),
      DspBlock.optional(n, highpass, 'highpass'),
      n,
    );
    keepAlive(lowpass);
    keepAlive(highpass);
    return written;
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [cutoff] per sample (one value per sample, which also
  /// updates the matching setting), into [lowpass] and [highpass]. Every output
  /// is optional: pass only the ones you read. Every block must hold at least
  /// [length] samples, and an output may be an input block (in place). Returns
  /// the number of samples written.
  int processSignal(
    DspBlock input, {
    required DspBlock cutoff,
    DspBlock? lowpass,
    DspBlock? highpass,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, cutoff, 'cutoff');
    final written = bindings.dsp_crossover_process_signal(
      handle,
      input.pointer,
      cutoff.pointer,
      DspBlock.optional(n, lowpass, 'lowpass'),
      DspBlock.optional(n, highpass, 'highpass'),
      n,
    );
    keepAlive(lowpass);
    keepAlive(highpass);
    return written;
  }
}

/// The generated accessors of [FilterBank].
base mixin _FilterBankGenerated on DspProcessor {
  /// The number of filters, fixed at construction.
  int get size => bindings.dsp_filter_bank_get_size(handle);

  /// The center frequency in Hz of filter [index]. An index past the bank is
  /// ignored when setting and reads the last filter.
  double frequency(int index) => bindings.dsp_filter_bank_get_frequency(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// Sets what [frequency] reads for `index` to `hz`.
  void setFrequency(int index, double hz) => bindings
      .dsp_filter_bank_set_frequency(handle, checkUnsigned(index, 'index'), hz);

  /// The Q of filter [index]: its center frequency over its -3 dB bandwidth.
  double q(int index) =>
      bindings.dsp_filter_bank_get_q(handle, checkUnsigned(index, 'index'));

  /// Sets what [q] reads for `index` to `value`.
  void setQ(int index, double value) => bindings.dsp_filter_bank_set_q(
    handle,
    checkUnsigned(index, 'index'),
    value,
  );

  /// The gain of filter [index] at its center frequency.
  double gain(int index) =>
      bindings.dsp_filter_bank_get_gain(handle, checkUnsigned(index, 'index'));

  /// Sets what [gain] reads for `index` to `value`.
  void setGain(int index, double value) => bindings.dsp_filter_bank_set_gain(
    handle,
    checkUnsigned(index, 'index'),
    value,
  );

  /// Sets the center frequency of every filter to [hz].
  void setFrequencyAll(double hz) =>
      bindings.dsp_filter_bank_set_frequency_all(handle, hz);

  /// Sets the Q of every filter to [value].
  void setQAll(double value) =>
      bindings.dsp_filter_bank_set_q_all(handle, value);

  /// Sets the gain of every filter to [value].
  void setGainAll(double value) =>
      bindings.dsp_filter_bank_set_gain_all(handle, value);

  /// Filter i at first * ratio^i Hz. A ratio not above 0 is ignored.
  void setFrequencyRatio(double first, double ratio) =>
      bindings.dsp_filter_bank_set_frequency_ratio(handle, first, ratio);

  /// Filter i at first * (i + 1) Hz: a harmonic series.
  void setHarmonic(double first) =>
      bindings.dsp_filter_bank_set_harmonic(handle, first);

  /// Clears the state (the memory of past samples) to silence; the settings
  /// stay.
  void clear() => bindings.dsp_filter_bank_clear(handle);
}

/// The generated accessors of [FilterCoefficients].
base mixin _FilterCoefficientsGenerated on DspProcessor {
  /// The design; [FilterType.lowpass] by default.
  FilterType get type =>
      FilterType.fromNative(bindings.dsp_filter_coefficients_get_type(handle));
  set type(FilterType value) =>
      bindings.dsp_filter_coefficients_set_type(handle, value.native);

  /// The frequency in Hz of the design; 1000 by default.
  double get frequency =>
      bindings.dsp_filter_coefficients_get_frequency(handle);
  set frequency(double value) =>
      bindings.dsp_filter_coefficients_set_frequency(handle, value);

  /// The linear gain of the design; 1 by default.
  double get gain => bindings.dsp_filter_coefficients_get_gain(handle);
  set gain(double value) =>
      bindings.dsp_filter_coefficients_set_gain(handle, value);

  /// The Q, or the slope of a shelf.
  double get q => bindings.dsp_filter_coefficients_get_q(handle);
  set q(double value) => bindings.dsp_filter_coefficients_set_q(handle, value);

  /// Compute on one sample in `factor` and hold between (clamped to 1 .. 4096).
  int get resampling => bindings.dsp_filter_coefficients_get_resampling(handle);
  set resampling(int value) => bindings.dsp_filter_coefficients_set_resampling(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Produces [length] samples, into [a0], [a1], [a2], [b1] and [b2]. Every
  /// output is optional: pass only the ones you read. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. `length` samples of each
  /// coefficient at the current settings.
  int process({
    DspBlock? a0,
    DspBlock? a1,
    DspBlock? a2,
    DspBlock? b1,
    DspBlock? b2,
    required int length,
  }) {
    final n = checkUnsigned(length, 'length');
    final written = bindings.dsp_filter_coefficients_process(
      handle,
      DspBlock.optional(n, a0, 'a0'),
      DspBlock.optional(n, a1, 'a1'),
      DspBlock.optional(n, a2, 'a2'),
      DspBlock.optional(n, b1, 'b1'),
      DspBlock.optional(n, b2, 'b2'),
      n,
    );
    keepAlive(a0);
    keepAlive(a1);
    keepAlive(a2);
    keepAlive(b1);
    keepAlive(b2);
    return written;
  }

  /// Produces [length] samples (by default as many as [frequency] holds),
  /// reading [frequency], [gain] and [q] per sample (one value per sample,
  /// which also updates the matching settings), into [a0], [a1], [a2], [b1] and
  /// [b2]. Every output is optional: pass only the ones you read. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written. The frequency, gain and
  /// Q read per sample from three arrays of `length` samples; all three are
  /// required.
  int processSignal({
    required DspBlock frequency,
    required DspBlock gain,
    required DspBlock q,
    DspBlock? a0,
    DspBlock? a1,
    DspBlock? a2,
    DspBlock? b1,
    DspBlock? b2,
    int? length,
  }) {
    final n = DspBlock.span(length, frequency);
    DspBlock.check(n, gain, 'gain');
    DspBlock.check(n, q, 'q');
    final written = bindings.dsp_filter_coefficients_process_signal(
      handle,
      frequency.pointer,
      gain.pointer,
      q.pointer,
      DspBlock.optional(n, a0, 'a0'),
      DspBlock.optional(n, a1, 'a1'),
      DspBlock.optional(n, a2, 'a2'),
      DspBlock.optional(n, b1, 'b1'),
      DspBlock.optional(n, b2, 'b2'),
      n,
    );
    keepAlive(a0);
    keepAlive(a1);
    keepAlive(a2);
    keepAlive(b1);
    keepAlive(b2);
    return written;
  }
}

/// The generated accessors of [Slide].
base mixin _SlideGenerated on DspProcessor {
  /// The slide-up amount in samples (used while the input is above the output).
  double get up => bindings.dsp_slide_get_up(handle);
  set up(double value) => bindings.dsp_slide_set_up(handle, value);

  /// The slide-down amount in samples.
  double get down => bindings.dsp_slide_get_down(handle);
  set down(double value) => bindings.dsp_slide_set_down(handle, value);

  /// The current output.
  double get value => bindings.dsp_slide_get_value(handle);

  /// Sets the output to 0.
  void reset() => bindings.dsp_slide_reset(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_slide_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [up] and [down] per sample (one value per sample, which
  /// also updates the matching settings), into [output]. Every block must hold
  /// at least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock up,
    required DspBlock down,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, up, 'up');
    DspBlock.check(n, down, 'down');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_slide_process_signal(
      handle,
      input.pointer,
      up.pointer,
      down.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_slide_process_sample(handle, input);
}

/// The generated accessors of [RampSmooth].
base mixin _RampSmoothGenerated on DspProcessor {
  /// The ramp-up length in samples.
  double get up => bindings.dsp_ramp_smooth_get_up(handle);
  set up(double value) => bindings.dsp_ramp_smooth_set_up(handle, value);

  /// The ramp-down length in samples.
  double get down => bindings.dsp_ramp_smooth_get_down(handle);
  set down(double value) => bindings.dsp_ramp_smooth_set_down(handle, value);

  /// Both lengths at once.
  void setRamp(double samples) =>
      bindings.dsp_ramp_smooth_set_ramp(handle, samples);

  /// The current output.
  double get value => bindings.dsp_ramp_smooth_get_value(handle);

  /// Sets the output, and the value it heads for, to 0.
  void reset() => bindings.dsp_ramp_smooth_reset(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_ramp_smooth_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [up] and [down] per sample (one value per sample, which
  /// also updates the matching settings), into [output]. Every block must hold
  /// at least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock up,
    required DspBlock down,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, up, 'up');
    DspBlock.check(n, down, 'down');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_ramp_smooth_process_signal(
      handle,
      input.pointer,
      up.pointer,
      down.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_ramp_smooth_process_sample(handle, input);
}

/// The generated accessors of [SlewLimiter].
base mixin _SlewLimiterGenerated on DspProcessor {
  /// The smallest change per sample (the steepest fall when negative).
  double get minimum => bindings.dsp_slew_limiter_get_minimum(handle);
  set minimum(double value) =>
      bindings.dsp_slew_limiter_set_minimum(handle, value);

  /// The largest change per sample (the steepest rise when positive).
  double get maximum => bindings.dsp_slew_limiter_get_maximum(handle);
  set maximum(double value) =>
      bindings.dsp_slew_limiter_set_maximum(handle, value);

  /// The current output. Setting it sets the output the next change starts
  /// from; non-finite: ignored.
  double get value => bindings.dsp_slew_limiter_get_value(handle);
  set value(double value) => bindings.dsp_slew_limiter_set_value(handle, value);

  /// Sets the output to 0.
  void reset() => bindings.dsp_slew_limiter_reset(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_slew_limiter_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [minimum] and [maximum] per sample (one value per
  /// sample, which also updates the matching settings), into [output]. Every
  /// block must hold at least [length] samples, and an output may be an input
  /// block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock minimum,
    required DspBlock maximum,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, minimum, 'minimum');
    DspBlock.check(n, maximum, 'maximum');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_slew_limiter_process_signal(
      handle,
      input.pointer,
      minimum.pointer,
      maximum.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_slew_limiter_process_sample(handle, input);
}
