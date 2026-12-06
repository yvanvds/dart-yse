// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_dynamics.h of the pinned engine.

part of 'dsp_dynamics.dart';

/// The generated accessors of [Limiter].
base mixin _LimiterGenerated on DspProcessor {
  /// The channels limited together, fixed at construction.
  int get channels => bindings.dsp_limiter_get_channels(handle);

  /// The longest [lookahead] in samples, fixed at construction.
  int get maxLookahead => bindings.dsp_limiter_get_max_lookahead(handle);

  /// The lookahead in samples, at most [maxLookahead]; 100 (or the maximum when
  /// that is smaller) by default. A change clears the limiter.
  int get lookahead => bindings.dsp_limiter_get_lookahead(handle);
  set lookahead(int value) =>
      bindings.dsp_limiter_set_lookahead(handle, checkUnsigned(value, 'value'));

  /// How much later than its input the output is, in samples: the [lookahead].
  int get latency => bindings.dsp_limiter_get_latency(handle);

  /// The level no output sample exceeds before the [postamp], in dB; 0 (full
  /// scale) by default. Not finite: ignored.
  double get threshold => bindings.dsp_limiter_get_threshold(handle);
  set threshold(double value) =>
      bindings.dsp_limiter_set_threshold(handle, value);

  /// How long the gain takes to recover, in ms, 0 .. 60000; 100 by default. Not
  /// finite: ignored.
  double get release => bindings.dsp_limiter_get_release(handle);
  set release(double value) => bindings.dsp_limiter_set_release(handle, value);

  /// The gain before the limiter, in dB; 0 by default. Not finite: ignored.
  double get preamp => bindings.dsp_limiter_get_preamp(handle);
  set preamp(double value) => bindings.dsp_limiter_set_preamp(handle, value);

  /// The gain after the limiter, in dB; 0 by default. Not finite: ignored.
  double get postamp => bindings.dsp_limiter_get_postamp(handle);
  set postamp(double value) => bindings.dsp_limiter_set_postamp(handle, value);

  /// How the gain recovers after a peak; [LimiterMode.exponential] by default.
  LimiterMode get mode =>
      LimiterMode.fromNative(bindings.dsp_limiter_get_mode(handle));
  set mode(LimiterMode value) =>
      bindings.dsp_limiter_set_mode(handle, value.native);

  /// Whether each channel goes through a 5 Hz high-pass before the preamp; off
  /// by default.
  bool get dcBlock => bindings.dsp_limiter_get_dc_block(handle) != 0;
  set dcBlock(bool value) =>
      bindings.dsp_limiter_set_dc_block(handle, value ? 1 : 0);

  /// Whether the delayed input is sent through untouched; off by default. The
  /// delay stays and the gain keeps being computed, so switching does not jump.
  bool get bypass => bindings.dsp_limiter_get_bypass(handle) != 0;
  set bypass(bool value) =>
      bindings.dsp_limiter_set_bypass(handle, value ? 1 : 0);

  /// Empties the delay line and the DC block, returns the gain to 1 and the
  /// gain reduction to 0. The settings stay.
  void clear() => bindings.dsp_limiter_clear(handle);

  /// The gain applied to the last sample (1: no limiting).
  double get gain => bindings.dsp_limiter_get_gain(handle);

  /// The deepest gain reduction during the last process call, in dB (0 or
  /// less).
  double get gainReduction => bindings.dsp_limiter_get_gain_reduction(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  /// Limits channel 0; the other channels read 0.
  double processSample(double input) =>
      bindings.dsp_limiter_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. Limits channel 0; the other channels read silence.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_limiter_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [MultibandCompressor].
base mixin _MultibandCompressorGenerated on DspProcessor {
  /// The bands, fixed at construction.
  int get bands => bindings.dsp_multiband_compressor_get_bands(handle);

  /// The channels compressed together, fixed at construction.
  int get channels => bindings.dsp_multiband_compressor_get_channels(handle);

  /// The frequency in Hz of crossover [index] (0 .. [bands] - 2), between band
  /// [index] and the next; 0 out of range. The defaults are
  /// [defaultCrossover]'s.
  double crossover(int index) =>
      bindings.dsp_multiband_compressor_get_crossover(
        handle,
        checkUnsigned(index, 'index'),
      );

  /// Sets what [crossover] reads for `index` to `hz`.
  void setCrossover(int index, double hz) =>
      bindings.dsp_multiband_compressor_set_crossover(
        handle,
        checkUnsigned(index, 'index'),
        hz,
      );

  /// The gain into the compressor of band [band], in dB, -96 .. 24; 0 by
  /// default and out of range.
  double drive(int band) => bindings.dsp_multiband_compressor_get_drive(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [drive] reads for `band` to `db`.
  void setDrive(int band, double db) =>
      bindings.dsp_multiband_compressor_set_drive(
        handle,
        checkUnsigned(band, 'band'),
        db,
      );

  /// The level of band [band] after its compressor, in dB, -96 .. 24; 0 by
  /// default and out of range.
  double level(int band) => bindings.dsp_multiband_compressor_get_level(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [level] reads for `band` to `db`.
  void setLevel(int band, double db) =>
      bindings.dsp_multiband_compressor_set_level(
        handle,
        checkUnsigned(band, 'band'),
        db,
      );

  /// The gain on the sum of the bands, in dB, -96 .. 24; 0 by default.
  double get output => bindings.dsp_multiband_compressor_get_output(handle);
  set output(double value) =>
      bindings.dsp_multiband_compressor_set_output(handle, value);

  /// The threshold of band [band] in dBFS, clamped to -60 .. 0; -18 by default,
  /// 0 out of range.
  double threshold(int band) => bindings.dsp_multiband_compressor_get_threshold(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [threshold] reads for `band` to `db`.
  void setThreshold(int band, double db) =>
      bindings.dsp_multiband_compressor_set_threshold(
        handle,
        checkUnsigned(band, 'band'),
        db,
      );

  /// The ratio of band [band], clamped to 1 .. 20; 4 by default, 1 out of
  /// range.
  double ratio(int band) => bindings.dsp_multiband_compressor_get_ratio(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [ratio] reads for `band` to `ratio`.
  void setRatio(int band, double ratio) =>
      bindings.dsp_multiband_compressor_set_ratio(
        handle,
        checkUnsigned(band, 'band'),
        ratio,
      );

  /// The attack of band [band] in ms, clamped to 0.1 .. 2000; 10 by default, 0
  /// out of range.
  double attack(int band) => bindings.dsp_multiband_compressor_get_attack(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [attack] reads for `band` to `ms`.
  void setAttack(int band, double ms) =>
      bindings.dsp_multiband_compressor_set_attack(
        handle,
        checkUnsigned(band, 'band'),
        ms,
      );

  /// The release of band [band] in ms, clamped to 0.1 .. 2000; 100 by default,
  /// 0 out of range.
  double release(int band) => bindings.dsp_multiband_compressor_get_release(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [release] reads for `band` to `ms`.
  void setRelease(int band, double ms) =>
      bindings.dsp_multiband_compressor_set_release(
        handle,
        checkUnsigned(band, 'band'),
        ms,
      );

  /// The makeup gain of band [band] in dB, clamped to -24 .. 24; 0 by default
  /// and out of range.
  double makeup(int band) => bindings.dsp_multiband_compressor_get_makeup(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [makeup] reads for `band` to `db`.
  void setMakeup(int band, double db) =>
      bindings.dsp_multiband_compressor_set_makeup(
        handle,
        checkUnsigned(band, 'band'),
        db,
      );

  /// The level detector of every band; [CompressorDetector.peak] by default.
  CompressorDetector get detector => CompressorDetector.fromNative(
    bindings.dsp_multiband_compressor_get_detector(handle),
  );
  set detector(CompressorDetector value) =>
      bindings.dsp_multiband_compressor_set_detector(handle, value.native);

  /// Whether the input is sent through unchanged; off by default. The bands
  /// keep running, so switching does not jump.
  bool get bypass => bindings.dsp_multiband_compressor_get_bypass(handle) != 0;
  set bypass(bool value) =>
      bindings.dsp_multiband_compressor_set_bypass(handle, value ? 1 : 0);

  /// The deepest gain reduction of band [band] during the last process call, in
  /// dB (0 or less, before the makeup); 0 out of range.
  double gainReduction(int band) =>
      bindings.dsp_multiband_compressor_get_gain_reduction(
        handle,
        checkUnsigned(band, 'band'),
      );

  /// Band [band] of channel [channel] after its compressor and before its
  /// level: the last 128 samples or fewer of the last process call. Empty for a
  /// band or channel out of range.
  Float32List bandSignal(int band, int channel) => readFloatList(
    (out, capacity) => bindings.dsp_multiband_compressor_get_band(
      handle,
      checkUnsigned(band, 'band'),
      checkUnsigned(channel, 'channel'),
      out,
      capacity,
    ),
  );
}

/// The generated accessors of [GainFader].
base mixin _GainFaderGenerated on DspProcessor {
  /// The gain one step below the top of the slider times [increment]; 7.94321
  /// by default, which makes position 128 of 158 unity gain. A negative scale
  /// inverts the signal. Not finite: ignored.
  double get scale => bindings.dsp_gain_fader_get_scale(handle);
  set scale(double value) => bindings.dsp_gain_fader_set_scale(handle, value);

  /// The factor between neighbouring positions; 1.071519 (0.6 dB) by default.
  /// Not a finite number above 0: ignored.
  double get increment => bindings.dsp_gain_fader_get_increment(handle);
  set increment(double value) =>
      bindings.dsp_gain_fader_set_increment(handle, value);

  /// The time in ms a new gain ramps over; 10 by default. Negative is 0.
  double get time => bindings.dsp_gain_fader_get_time(handle);
  set time(double value) => bindings.dsp_gain_fader_set_time(handle, value);

  /// The gain of the [position]: where the ramp heads.
  double get gain => bindings.dsp_gain_fader_get_gain(handle);

  /// The gain applied to the last sample processed.
  double get value => bindings.dsp_gain_fader_get_value(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_gain_fader_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Normalize].
base mixin _NormalizeGenerated on DspProcessor {
  /// The amplitude the peak is scaled to; 1 by default. A negative one inverts
  /// the signal. Not finite: ignored.
  double get amplitude => bindings.dsp_normalize_get_amplitude(handle);
  set amplitude(double value) =>
      bindings.dsp_normalize_set_amplitude(handle, value);

  /// The largest input magnitude so far, at least 0.000001. Setting it sets the
  /// peak to the magnitude of the value (0 starts over, as [reset]); a higher
  /// input raises it again. Not finite: ignored.
  double get peak => bindings.dsp_normalize_get_peak(handle);
  set peak(double value) => bindings.dsp_normalize_set_peak(handle, value);

  /// Sets the peak back to its minimum, as after construction. The amplitude
  /// stays.
  void reset() => bindings.dsp_normalize_reset(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_normalize_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_normalize_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [amplitude] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The amplitude comes from [amplitude]; the last value read stays as the
  /// setting.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock amplitude,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, amplitude, 'amplitude');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_normalize_process_signal(
      handle,
      input.pointer,
      amplitude.pointer,
      output.pointer,
      n,
    );
  }
}
