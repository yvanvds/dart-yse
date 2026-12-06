// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_operators.h of the pinned engine.

part of 'dsp_operators.dart';

/// The generated accessors of [Accumulator].
base mixin _AccumulatorGenerated on DspProcessor {
  /// Sets the sum to 0.
  void reset() => bindings.dsp_accumulator_reset(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_accumulator_process_sample(handle, input);

  /// Runs one sample with the given [input] and [reset] and returns the output.
  /// A [reset] that is not 0 sets the sum to 0 first, so the output is [input].
  double processSampleReset(double input, double reset) =>
      bindings.dsp_accumulator_process_sample_reset(handle, input, reset);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_accumulator_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [reset] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The sum is set to 0 before every sample where [reset] is not 0.
  int processReset(
    DspBlock input,
    DspBlock output, {
    required DspBlock reset,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, reset, 'reset');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_accumulator_process_reset(
      handle,
      input.pointer,
      reset.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [ReverseSubtract].
base mixin _ReverseSubtractGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [right] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reverse_subtract_process(
      handle,
      input.pointer,
      right,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reverse_subtract_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [ReverseDivide].
base mixin _ReverseDivideGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [right] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reverse_divide_process(
      handle,
      input.pointer,
      right,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_reverse_divide_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Modulo].
base mixin _ModuloGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [divisor] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double divisor,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_modulo_process(
      handle,
      input.pointer,
      divisor,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [divisor] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock divisor,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, divisor, 'divisor');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_modulo_process_signal(
      handle,
      input.pointer,
      divisor.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Bitwise].
base mixin _BitwiseGenerated on DspProcessor {
  /// The operation; [BitwiseOp.and] by default.
  BitwiseOp get op => BitwiseOp.fromNative(bindings.dsp_bitwise_get_op(handle));
  set op(BitwiseOp value) => bindings.dsp_bitwise_set_op(handle, value.native);

  /// The 32 bits [process] works against, used as they are in every mode; 0 by
  /// default.
  int get mask => bindings.dsp_bitwise_get_mask(handle);
  set mask(int value) =>
      bindings.dsp_bitwise_set_mask(handle, checkUnsigned(value, 'value'));

  /// How the operands are read; [BitMode.bits] by default.
  BitMode get mode => BitMode.fromNative(bindings.dsp_bitwise_get_mode(handle));
  set mode(BitMode value) =>
      bindings.dsp_bitwise_set_mode(handle, value.native);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. Works against [mask].
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bitwise_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Works against [right] sample by sample, read with the right half of
  /// [mode].
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bitwise_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Bitnot].
base mixin _BitnotGenerated on DspProcessor {
  /// How the samples are read; [BitMode.bits] by default. Only the left half
  /// counts: [BitMode.bitsInteger] acts as [BitMode.bits] and
  /// [BitMode.integerBits] as [BitMode.integer].
  BitMode get mode => BitMode.fromNative(bindings.dsp_bitnot_get_mode(handle));
  set mode(BitMode value) => bindings.dsp_bitnot_set_mode(handle, value.native);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bitnot_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Bitshift].
base mixin _BitshiftGenerated on DspProcessor {
  /// The shift in bits: a positive one moves bits left (toward the sign bit), a
  /// negative one right; 0 by default.
  int get shift => bindings.dsp_bitshift_get_shift(handle);
  set shift(int value) => bindings.dsp_bitshift_set_shift(handle, value);

  /// How the samples are read; [BitMode.bits] by default. Only the left half
  /// counts: [BitMode.bitsInteger] acts as [BitMode.bits] and
  /// [BitMode.integerBits] as [BitMode.integer].
  BitMode get mode =>
      BitMode.fromNative(bindings.dsp_bitshift_get_mode(handle));
  set mode(BitMode value) =>
      bindings.dsp_bitshift_set_mode(handle, value.native);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bitshift_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Bitsafe].
base mixin _BitsafeGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. NaN and infinity become 0; every other sample passes bit
  /// for bit.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_bitsafe_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Compare].
base mixin _CompareGenerated on DspProcessor {
  /// The comparison, read as `input op right`; [CompareOp.equal] by default.
  CompareOp get op =>
      CompareOp.fromNative(bindings.dsp_compare_get_operator(handle));
  set op(CompareOp value) =>
      bindings.dsp_compare_set_operator(handle, value.native);

  /// The equality tolerance: samples this close count as equal for
  /// [CompareOp.equal], [CompareOp.notEqual], [CompareOp.greaterEqual] and
  /// [CompareOp.lessEqual]; 0 (exact) by default. A negative value is taken as
  /// 0.
  double get fuzzy => bindings.dsp_compare_get_fuzzy(handle);
  set fuzzy(double value) => bindings.dsp_compare_set_fuzzy(handle, value);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [right] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_compare_process(
      handle,
      input.pointer,
      right,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_compare_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Minimum].
base mixin _MinimumGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [right] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_minimum_process(
      handle,
      input.pointer,
      right,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_minimum_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Maximum].
base mixin _MaximumGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, with [right] fixed for the call, into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required double right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_maximum_process(
      handle,
      input.pointer,
      right,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [right] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock right,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, right, 'right');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_maximum_process_signal(
      handle,
      input.pointer,
      right.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Degrade].
base mixin _DegradeGenerated on DspProcessor {
  /// The fraction of the sample rate at which the input is taken, clamped to 0
  /// .. 1: 1 (the default) takes every sample, 0.5 every second one, 0 holds
  /// the last one for good. NaN is ignored.
  double get ratio => bindings.dsp_degrade_get_ratio(handle);
  set ratio(double value) => bindings.dsp_degrade_set_ratio(handle, value);

  /// The bits the output is quantized to, clamped to 1 .. 24; 24 by default.
  /// With b bits the output is `floor(held * q) / q` for `q = 2^(b - 1)`;
  /// nothing is clipped.
  int get bits => bindings.dsp_degrade_get_bits(handle);
  set bits(int value) => bindings.dsp_degrade_set_bits(handle, value);

  /// Sets the held sample to 0 and makes the next sample a take; the settings
  /// stay.
  void reset() => bindings.dsp_degrade_reset(handle);

  /// The sample last taken, before quantization.
  double get held => bindings.dsp_degrade_get_held(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_degrade_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_degrade_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [ratio] and [bits] per sample (one value per sample),
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written. The last values read stay as [ratio] and [bits]; a fractional
  /// number of bits is truncated.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock ratio,
    required DspBlock bits,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, ratio, 'ratio');
    DspBlock.check(n, bits, 'bits');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_degrade_process_signal(
      handle,
      input.pointer,
      ratio.pointer,
      bits.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Delta].
base mixin _DeltaGenerated on DspProcessor {
  /// Sets the remembered sample to 0, as after construction.
  void reset() => bindings.dsp_delta_reset(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_delta_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_delta_process(handle, input.pointer, output.pointer, n);
  }
}

/// The generated accessors of [Downsample].
base mixin _DownsampleGenerated on DspProcessor {
  /// The samples each take is held, at least 1 (a shorter period is raised to
  /// it); 1 by default. A fractional period takes at uneven distances whose
  /// average is exact. NaN is ignored.
  double get period => bindings.dsp_downsample_get_period(handle);
  set period(double value) => bindings.dsp_downsample_set_period(handle, value);

  /// Sets the held sample to 0 and makes the next sample a take; the period
  /// stays.
  void reset() => bindings.dsp_downsample_reset(handle);

  /// The sample last taken.
  double get held => bindings.dsp_downsample_get_held(handle);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_downsample_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_downsample_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [period] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The last period read stays as [period].
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock period,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, period, 'period');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_downsample_process_signal(
      handle,
      input.pointer,
      period.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Fold].
base mixin _FoldGenerated on DspProcessor {
  /// What happens to a sample outside the range; [FoldMode.fold] by default.
  FoldMode get mode => FoldMode.fromNative(bindings.dsp_fold_get_mode(handle));
  set mode(FoldMode value) => bindings.dsp_fold_set_mode(handle, value.native);

  /// The lower limit; 0 by default. A limit that is not finite is ignored; the
  /// limits may be in either order.
  double get low => bindings.dsp_fold_get_low(handle);
  set low(double value) => bindings.dsp_fold_set_low(handle, value);

  /// The upper limit; 1 by default. A limit that is not finite is ignored; the
  /// limits may be in either order.
  double get high => bindings.dsp_fold_get_high(handle);
  set high(double value) => bindings.dsp_fold_set_high(handle, value);

  /// Sets [low] and [high] in one call; a limit that is not finite is ignored.
  void setRange(double low, double high) =>
      bindings.dsp_fold_set_range(handle, low, high);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_fold_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_fold_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [low] and [high] per sample (one value per sample),
  /// into [output]. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written. The last limits read stay as [low] and [high].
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
    return bindings.dsp_fold_process_signal(
      handle,
      input.pointer,
      low.pointer,
      high.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Overdrive].
base mixin _OverdriveGenerated on DspProcessor {
  /// The drive factor: 1 (the default) is linear, above 1 amplifies small
  /// samples and rounds the peaks off (the usual range is 1 to 10), below 1
  /// bends the curve the other way. Not finite: ignored.
  double get drive => bindings.dsp_overdrive_get_drive(handle);
  set drive(double value) => bindings.dsp_overdrive_set_drive(handle, value);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_overdrive_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_overdrive_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [drive] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// The last drive read stays as [drive].
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock drive,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, drive, 'drive');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_overdrive_process_signal(
      handle,
      input.pointer,
      drive.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [CartToPolar].
base mixin _CartToPolarGenerated on DspProcessor {
  /// Produces [length] samples (by default as many as [re] holds), reading [re]
  /// per sample (one value per sample), with [im] fixed for the call, into
  /// [magnitude] and [phase]. Every output is optional: pass only the ones you
  /// read. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written.
  int process({
    required DspBlock re,
    required double im,
    DspBlock? magnitude,
    DspBlock? phase,
    int? length,
  }) {
    final n = DspBlock.span(length, re);
    final written = bindings.dsp_cart_to_polar_process(
      handle,
      re.pointer,
      im,
      DspBlock.optional(n, magnitude, 'magnitude'),
      DspBlock.optional(n, phase, 'phase'),
      n,
    );
    keepAlive(magnitude);
    keepAlive(phase);
    return written;
  }

  /// Produces [length] samples (by default as many as [re] holds), reading [re]
  /// and [im] per sample (one value per sample), into [magnitude] and [phase].
  /// Every output is optional: pass only the ones you read. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int processSignal({
    required DspBlock re,
    required DspBlock im,
    DspBlock? magnitude,
    DspBlock? phase,
    int? length,
  }) {
    final n = DspBlock.span(length, re);
    DspBlock.check(n, im, 'im');
    final written = bindings.dsp_cart_to_polar_process_signal(
      handle,
      re.pointer,
      im.pointer,
      DspBlock.optional(n, magnitude, 'magnitude'),
      DspBlock.optional(n, phase, 'phase'),
      n,
    );
    keepAlive(magnitude);
    keepAlive(phase);
    return written;
  }
}

/// The generated accessors of [PolarToCart].
base mixin _PolarToCartGenerated on DspProcessor {
  /// Produces [length] samples (by default as many as [magnitude] holds),
  /// reading [magnitude] per sample (one value per sample), with [phase] fixed
  /// for the call, into [re] and [im]. Every output is optional: pass only the
  /// ones you read. Every block must hold at least [length] samples, and an
  /// output may be an input block (in place). Returns the number of samples
  /// written.
  int process({
    required DspBlock magnitude,
    required double phase,
    DspBlock? re,
    DspBlock? im,
    int? length,
  }) {
    final n = DspBlock.span(length, magnitude);
    final written = bindings.dsp_polar_to_cart_process(
      handle,
      magnitude.pointer,
      phase,
      DspBlock.optional(n, re, 're'),
      DspBlock.optional(n, im, 'im'),
      n,
    );
    keepAlive(re);
    keepAlive(im);
    return written;
  }

  /// Produces [length] samples (by default as many as [magnitude] holds),
  /// reading [magnitude] and [phase] per sample (one value per sample), into
  /// [re] and [im]. Every output is optional: pass only the ones you read.
  /// Every block must hold at least [length] samples, and an output may be an
  /// input block (in place). Returns the number of samples written.
  int processSignal({
    required DspBlock magnitude,
    required DspBlock phase,
    DspBlock? re,
    DspBlock? im,
    int? length,
  }) {
    final n = DspBlock.span(length, magnitude);
    DspBlock.check(n, phase, 'phase');
    final written = bindings.dsp_polar_to_cart_process_signal(
      handle,
      magnitude.pointer,
      phase.pointer,
      DspBlock.optional(n, re, 're'),
      DspBlock.optional(n, im, 'im'),
      n,
    );
    keepAlive(re);
    keepAlive(im);
    return written;
  }
}

/// The generated accessors of [PhaseWrap].
base mixin _PhaseWrapGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_phase_wrap_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Round].
base mixin _RoundGenerated on DspProcessor {
  /// The step the samples are rounded to a multiple of; its sign is ignored,
  /// and 0 passes the signal through.
  double get step => bindings.dsp_round_get_step(handle);
  set step(double value) => bindings.dsp_round_set_step(handle, value);

  /// Whether a sample rounds to the nearest multiple (halfway away from zero)
  /// rather than down.
  bool get nearest => bindings.dsp_round_get_nearest(handle) != 0;
  set nearest(bool value) =>
      bindings.dsp_round_set_nearest(handle, value ? 1 : 0);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. Rounds against [step].
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_round_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [step] per sample (one value per sample), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Rounds against [step] sample by sample; the [step] property keeps the step
  /// that was set.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock step,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, step, 'step');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_round_process_signal(
      handle,
      input.pointer,
      step.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Trunc].
base mixin _TruncGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_trunc_process(handle, input.pointer, output.pointer, n);
  }
}

/// The generated accessors of [Scale].
base mixin _ScaleGenerated on DspProcessor {
  /// The mapping formula; [ScaleMode.modern] by default.
  ScaleMode get mode =>
      ScaleMode.fromNative(bindings.dsp_scale_get_mode(handle));
  set mode(ScaleMode value) =>
      bindings.dsp_scale_set_mode(handle, value.native);

  /// The input value that maps to [outLow]; 0 by default. Not finite: ignored.
  double get inLow => bindings.dsp_scale_get_in_low(handle);
  set inLow(double value) => bindings.dsp_scale_set_in_low(handle, value);

  /// The input value that maps to [outHigh]; 1 by default. Not finite: ignored.
  double get inHigh => bindings.dsp_scale_get_in_high(handle);
  set inHigh(double value) => bindings.dsp_scale_set_in_high(handle, value);

  /// The output for [inLow]; 0 by default. Not finite: ignored.
  double get outLow => bindings.dsp_scale_get_out_low(handle);
  set outLow(double value) => bindings.dsp_scale_set_out_low(handle, value);

  /// The output for [inHigh]; 1 by default. Not finite: ignored.
  double get outHigh => bindings.dsp_scale_get_out_high(handle);
  set outHigh(double value) => bindings.dsp_scale_set_out_high(handle, value);

  /// The curve: a power in [ScaleMode.modern] and [ScaleMode.modernInverse], a
  /// base in [ScaleMode.classic]; 1 (a straight line) by default. Not finite:
  /// ignored.
  double get exponent => bindings.dsp_scale_get_exponent(handle);
  set exponent(double value) => bindings.dsp_scale_set_exponent(handle, value);

  /// Sets [inLow] and [inHigh] in one call.
  void setInRange(double low, double high) =>
      bindings.dsp_scale_set_in_range(handle, low, high);

  /// Sets [outLow] and [outHigh] in one call.
  void setOutRange(double low, double high) =>
      bindings.dsp_scale_set_out_range(handle, low, high);

  /// Runs one sample, [input], through the processor and returns the output.
  double processSample(double input) =>
      bindings.dsp_scale_process_sample(handle, input);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_scale_process(handle, input.pointer, output.pointer, n);
  }

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [inLow], [inHigh], [outLow], [outHigh] and [exponent]
  /// per sample (one value per sample), into [output]. Every block must hold at
  /// least [length] samples, and an output may be an input block (in place).
  /// Returns the number of samples written. Reads every setting per sample; the
  /// last values read stay as the settings.
  int processSignal(
    DspBlock input,
    DspBlock output, {
    required DspBlock inLow,
    required DspBlock inHigh,
    required DspBlock outLow,
    required DspBlock outHigh,
    required DspBlock exponent,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, inLow, 'inLow');
    DspBlock.check(n, inHigh, 'inHigh');
    DspBlock.check(n, outLow, 'outLow');
    DspBlock.check(n, outHigh, 'outHigh');
    DspBlock.check(n, exponent, 'exponent');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_scale_process_signal(
      handle,
      input.pointer,
      inLow.pointer,
      inHigh.pointer,
      outLow.pointer,
      outHigh.pointer,
      exponent.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [Trig].
base mixin _TrigGenerated on DspProcessor {
  /// The function; [TrigFunction.cos] by default.
  TrigFunction get function =>
      TrigFunction.fromNative(bindings.dsp_trig_get_function(handle));
  set function(TrigFunction value) =>
      bindings.dsp_trig_set_function(handle, value.native);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_trig_process(handle, input.pointer, output.pointer, n);
  }
}

/// The generated accessors of [ArcTangent2].
base mixin _ArcTangent2Generated on DspProcessor {
  /// Produces [length] samples (by default as many as [y] holds), reading [y]
  /// per sample (one value per sample), with [x] fixed for the call, into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  int process(
    DspBlock output, {
    required DspBlock y,
    required double x,
    int? length,
  }) {
    final n = DspBlock.span(length, y);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_arc_tangent2_process(
      handle,
      y.pointer,
      x,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [y] holds), reading [y]
  /// and [x] per sample (one value per sample), into [output]. Every block must
  /// hold at least [length] samples, and an output may be an input block (in
  /// place). Returns the number of samples written.
  int processSignal(
    DspBlock output, {
    required DspBlock y,
    required DspBlock x,
    int? length,
  }) {
    final n = DspBlock.span(length, y);
    DspBlock.check(n, x, 'x');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_arc_tangent2_process_signal(
      handle,
      y.pointer,
      x.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [AmpToDb].
base mixin _AmpToDbGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_amp_to_db_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [DbToAmp].
base mixin _DbToAmpGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_db_to_amp_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [MsToSamples].
base mixin _MsToSamplesGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_ms_to_samples_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [SamplesToMs].
base mixin _SamplesToMsGenerated on DspProcessor {
  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_samples_to_ms_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}
