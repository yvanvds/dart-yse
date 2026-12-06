// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_spectral.h of the pinned engine.

part of 'dsp_spectral.dart';

/// The generated accessors of [StreamingFft].
base mixin _StreamingFftGenerated on DspProcessor {
  /// The frame size, in samples: a power of two, 16 to 65536.
  int get size => bindings.dsp_streaming_fft_get_size(handle);

  /// Samples from the start of one frame to the next: a power of two, at least
  /// the size.
  int get interval => bindings.dsp_streaming_fft_get_interval(handle);

  /// Samples into the stream that the first frame starts, 0 to [interval] - 1
  /// (MSP's phase); a new offset is taken modulo the interval and moves the
  /// frames along the stream from now on.
  int get offset => bindings.dsp_streaming_fft_get_offset(handle);
  set offset(int value) => bindings.dsp_streaming_fft_set_offset(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Samples from a frame's first input to its first output: the size.
  int get latency => bindings.dsp_streaming_fft_get_latency(handle);

  /// Back to the start: the frame and the output cleared, the next sample is
  /// sample 0 of the stream.
  void reset() => bindings.dsp_streaming_fft_reset(handle);

  /// Produces [length] samples (by default as many as [real] holds), reading
  /// [real] and [imaginary] per sample (one value per sample), into [realOut],
  /// [imaginaryOut] and [syncOut]. [imaginaryOut] and [syncOut] are optional:
  /// pass only the ones you read. [imaginary] is optional: leave it out for
  /// none. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written.
  int process({
    required DspBlock real,
    DspBlock? imaginary,
    required DspBlock realOut,
    DspBlock? imaginaryOut,
    DspBlock? syncOut,
    int? length,
  }) {
    final n = DspBlock.span(length, real);
    DspBlock.check(n, realOut, 'realOut');
    final written = bindings.dsp_streaming_fft_process(
      handle,
      real.pointer,
      DspBlock.optional(n, imaginary, 'imaginary'),
      realOut.pointer,
      DspBlock.optional(n, imaginaryOut, 'imaginaryOut'),
      DspBlock.optional(n, syncOut, 'syncOut'),
      n,
    );
    keepAlive(imaginary);
    keepAlive(imaginaryOut);
    keepAlive(syncOut);
    return written;
  }
}

/// The generated accessors of [StreamingInverseFft].
base mixin _StreamingInverseFftGenerated on DspProcessor {}

/// The generated accessors of [StftAnalysis].
base mixin _StftAnalysisGenerated on DspProcessor {
  /// The frame size, in samples (fitted as [Stft.fitSize] fits it).
  int get size => bindings.dsp_stft_analysis_get_size(handle);

  /// The bins of the spectrum: [size] / 2 + 1 (DC to Nyquist), or all [size]
  /// with the full spectrum.
  int get bins => bindings.dsp_stft_analysis_get_bins(handle);

  /// Whether the spectrum keeps every bin rather than DC to Nyquist.
  bool get isFullSpectrum =>
      bindings.dsp_stft_analysis_is_full_spectrum(handle) != 0;

  /// The window the frames are weighted with, from the next [analyse];
  /// [StftWindow.hanning] by default.
  StftWindow get window =>
      StftWindow.fromNative(bindings.dsp_stft_analysis_get_window(handle));
  set window(StftWindow value) =>
      bindings.dsp_stft_analysis_set_window(handle, value.native);

  /// Windows the latest [size] samples (the stream reads as 0 before its first
  /// sample) and transforms them into the spectrum [spectrum] reads.
  void analyse() => bindings.dsp_stft_analysis_analyse(handle);

  /// Back to the start: the samples taken in and the spectrum cleared.
  void reset() => bindings.dsp_stft_analysis_reset(handle);
}

/// The generated accessors of [StftSynthesis].
base mixin _StftSynthesisGenerated on DspProcessor {
  /// The frame size, in samples (fitted as [Stft.fitSize] fits it).
  int get size => bindings.dsp_stft_synthesis_get_size(handle);

  /// Samples from one frame to the next: [size] / [overlap].
  int get hop => bindings.dsp_stft_synthesis_get_hop(handle);

  /// How many times the frames overlap (fitted as [Stft.fitOverlap] fits it).
  int get overlap => bindings.dsp_stft_synthesis_get_overlap(handle);

  /// The bins of a frame: [size] / 2 + 1 (DC to Nyquist), or all [size] with
  /// the full spectrum.
  int get bins => bindings.dsp_stft_synthesis_get_bins(handle);

  /// Whether a frame holds every bin rather than DC to Nyquist.
  bool get isFullSpectrum =>
      bindings.dsp_stft_synthesis_is_full_spectrum(handle) != 0;

  /// The synthesis [window] and the [analysisWindow] the overlap-add gain is
  /// computed for, from the next [synthesise].
  void setWindow(StftWindow window, StftWindow analysisWindow) =>
      bindings.dsp_stft_synthesis_set_window(
        handle,
        window.native,
        analysisWindow.native,
      );

  /// The synthesis window.
  StftWindow get window =>
      StftWindow.fromNative(bindings.dsp_stft_synthesis_get_window(handle));

  /// The analysis window the overlap-add gain is computed for.
  StftWindow get analysisWindow => StftWindow.fromNative(
    bindings.dsp_stft_synthesis_get_analysis_window(handle),
  );

  /// The overlap-add gain `position` samples into a frame.
  double gain(int position) => bindings.dsp_stft_synthesis_get_gain(
    handle,
    checkUnsigned(position, 'position'),
  );

  /// Sets every bin to 0.
  void clear() => bindings.dsp_stft_synthesis_clear(handle);

  /// Transforms the bins back and adds the frame into the output from the next
  /// sample on; the bins are 0 afterwards.
  void synthesise() => bindings.dsp_stft_synthesis_synthesise(handle);

  /// Back to the start: the bins and the output cleared.
  void reset() => bindings.dsp_stft_synthesis_reset(handle);
}

/// The generated accessors of [Stft].
base mixin _StftGenerated on DspProcessor {
  /// The frame size, in samples: a power of two, 16 to 65536.
  int get size => bindings.dsp_stft_get_size(handle);

  /// Samples from one frame to the next: [size] / [overlap].
  int get hop => bindings.dsp_stft_get_hop(handle);

  /// How many times the frames overlap.
  int get overlap => bindings.dsp_stft_get_overlap(handle);

  /// Samples into the stream that the first frame starts, 0 to [hop] - 1; a new
  /// offset is taken modulo the hop and moves the frames along the stream from
  /// now on.
  int get offset => bindings.dsp_stft_get_offset(handle);
  set offset(int value) =>
      bindings.dsp_stft_set_offset(handle, checkUnsigned(value, 'value'));

  /// The bins of a frame the callback gets: [size] / 2 + 1 (DC to Nyquist), or
  /// all [size] with the full spectrum.
  int get bins => bindings.dsp_stft_get_bins(handle);

  /// Whether a frame holds every bin rather than DC to Nyquist.
  bool get isFullSpectrum => bindings.dsp_stft_is_full_spectrum(handle) != 0;

  /// Samples from a sample's input to its output: the size.
  int get latency => bindings.dsp_stft_get_latency(handle);

  /// Frames completed since construction or reset.
  int get frames => bindings.dsp_stft_get_frames(handle);

  /// The [analysis] and [synthesis] windows, from the next frame; Hann on both
  /// sides by default.
  void setWindow(StftWindow analysis, StftWindow synthesis) =>
      bindings.dsp_stft_set_window(handle, analysis.native, synthesis.native);

  /// The analysis window.
  StftWindow get analysisWindow =>
      StftWindow.fromNative(bindings.dsp_stft_get_analysis_window(handle));

  /// The synthesis window.
  StftWindow get synthesisWindow =>
      StftWindow.fromNative(bindings.dsp_stft_get_synthesis_window(handle));

  /// Back to the start: the input, the output and the frame count cleared.
  void reset() => bindings.dsp_stft_reset(handle);
}

/// The generated accessors of [FrameClock].
base mixin _FrameClockGenerated on DspProcessor {
  /// The frame size, in samples.
  int get size => bindings.dsp_frame_clock_get_size(handle);

  /// Samples from the start of one frame to the next.
  int get interval => bindings.dsp_frame_clock_get_interval(handle);

  /// Samples into the stream that the first frame starts, 0 to [interval] - 1;
  /// a new offset is taken modulo the interval, and the stream keeps its place.
  int get offset => bindings.dsp_frame_clock_get_offset(handle);
  set offset(int value) => bindings.dsp_frame_clock_set_offset(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Where the next sample falls in its period.
  int get position => bindings.dsp_frame_clock_get_position(handle);

  /// Samples until the next frame completes, counting the one that completes
  /// it: 1 to the interval.
  int untilFrame() => bindings.dsp_frame_clock_until_frame(handle);

  /// Moves on by [samples], at most [untilFrame]. Whether those samples
  /// completed a frame.
  bool advance(int samples) =>
      bindings.dsp_frame_clock_advance(
        handle,
        checkUnsigned(samples, 'samples'),
      ) !=
      0;

  /// Back to the start of the stream.
  void reset() => bindings.dsp_frame_clock_reset(handle);
}

/// The generated accessors of [Vectral].
base mixin _VectralGenerated on DspProcessor {
  /// How many values the frame holds at most.
  int get capacity => bindings.dsp_vectral_get_capacity(handle);

  /// The frame size in use: indexes 0 .. [size] - 1 are used, clamped to 1 ..
  /// [capacity]. A new size clears the frame.
  int get size => bindings.dsp_vectral_get_size(handle);
  set size(int value) =>
      bindings.dsp_vectral_set_size(handle, checkUnsigned(value, 'value'));

  /// Linear smoothing over `up` / `down` frames; picks that mode.
  void setRampSmooth(double up, double down) =>
      bindings.dsp_vectral_set_rampsmooth(handle, up, down);

  /// Logarithmic smoothing by `up` / `down`; picks that mode.
  void setSlide(double up, double down) =>
      bindings.dsp_vectral_set_slide(handle, up, down);

  /// The change per frame limited to `lowest` .. `highest`; picks that mode.
  void setDeltaClip(double lowest, double highest) =>
      bindings.dsp_vectral_set_deltaclip(handle, lowest, highest);

  /// Sets every stored value to 0.
  void clear() => bindings.dsp_vectral_clear(handle);

  /// The mode in use, which the last of [setRampSmooth], [setSlide] and
  /// [setDeltaClip] picked; [VectralMode.rampSmooth] by default.
  VectralMode get mode =>
      VectralMode.fromNative(bindings.dsp_vectral_get_mode(handle));

  /// The ramp length while a value rises, in frames, as last set.
  double get rampUp => bindings.dsp_vectral_get_ramp_up(handle);

  /// The ramp length while a value falls, in frames, as last set.
  double get rampDown => bindings.dsp_vectral_get_ramp_down(handle);

  /// The slide amount while a value rises, as last set.
  double get slideUp => bindings.dsp_vectral_get_slide_up(handle);

  /// The slide amount while a value falls, as last set.
  double get slideDown => bindings.dsp_vectral_get_slide_down(handle);

  /// The lowest change per frame, as last set.
  double get clipLowest => bindings.dsp_vectral_get_clip_lowest(handle);

  /// The highest change per frame, as last set.
  double get clipHighest => bindings.dsp_vectral_get_clip_highest(handle);

  /// The stored value at `index`; 0 outside the frame.
  double value(int index) =>
      bindings.dsp_vectral_get_value(handle, checkUnsigned(index, 'index'));

  /// Runs one sample with the given [outputIndex], [inputIndex] and [input] and
  /// returns the output. Stores [input] at [inputIndex], then returns the value
  /// at [outputIndex].
  double processSample({
    required double outputIndex,
    required double inputIndex,
    required double input,
  }) => bindings.dsp_vectral_process_sample(
    handle,
    outputIndex,
    inputIndex,
    input,
  );

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, reading [outputIndex] and [inputIndex] per sample (one value
  /// per sample), into [output]. Every block must hold at least [length]
  /// samples, and an output may be an input block (in place). Returns the
  /// number of samples written.
  int process(
    DspBlock input,
    DspBlock output, {
    required DspBlock outputIndex,
    required DspBlock inputIndex,
    int? length,
  }) {
    final n = DspBlock.span(length, outputIndex);
    DspBlock.check(n, inputIndex, 'inputIndex');
    DspBlock.check(n, input, 'input');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_vectral_process(
      handle,
      outputIndex.pointer,
      inputIndex.pointer,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [FrameDelta].
base mixin _FrameDeltaGenerated on DspProcessor {
  /// How many bins the processor keeps.
  int get capacity => bindings.dsp_frame_delta_get_capacity(handle);

  /// Sets every stored bin to 0: the next frame comes out as it goes in.
  void clear() => bindings.dsp_frame_delta_clear(handle);

  /// The value bin `bin` had in the last frame; 0 past the capacity.
  double previous(int bin) =>
      bindings.dsp_frame_delta_get_previous(handle, checkUnsigned(bin, 'bin'));

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. Each 128-sample block (and a shorter last one) is one
  /// whole frame: sample i against sample i of the block before.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_frame_delta_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [FrameAccumulate].
base mixin _FrameAccumulateGenerated on DspProcessor {
  /// How many bins the processor keeps.
  int get capacity => bindings.dsp_frame_accumulate_get_capacity(handle);

  /// Whether the sums are wrapped into -pi .. pi, from the next run on.
  bool get wrap => bindings.dsp_frame_accumulate_get_wrap(handle) != 0;
  set wrap(bool value) =>
      bindings.dsp_frame_accumulate_set_wrap(handle, value ? 1 : 0);

  /// Sets every sum to 0.
  void clear() => bindings.dsp_frame_accumulate_clear(handle);

  /// The sum of bin `bin` after the last frame; 0 past the capacity.
  double value(int bin) => bindings.dsp_frame_accumulate_get_value(
    handle,
    checkUnsigned(bin, 'bin'),
  );

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. Each 128-sample block (and a shorter last one) is one
  /// whole frame: sample i added to the sum of sample i of the blocks before.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_frame_accumulate_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [FrameAverage].
base mixin _FrameAverageGenerated on DspProcessor {
  /// How many bins the processor keeps.
  int get capacity => bindings.dsp_frame_average_get_capacity(handle);

  /// The most frames [frameCount] can be set to.
  int get maxFrames => bindings.dsp_frame_average_get_max_frames(handle);

  /// The frames averaged, clamped to 1 .. [maxFrames]. A change clears.
  int get frameCount => bindings.dsp_frame_average_get_frame_count(handle);
  set frameCount(int value) => bindings.dsp_frame_average_set_frame_count(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The block call's frame length in samples; 0 makes every 128-sample block a
  /// frame.
  int get frameSize => bindings.dsp_frame_average_get_frame_size(handle);
  set frameSize(int value) => bindings.dsp_frame_average_set_frame_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Sets every stored frame to 0: the next frames come out scaled down again,
  /// as at the start. The block call's place in its frame is kept.
  void clear() => bindings.dsp_frame_average_clear(handle);

  /// The average of bin `bin` after the last frame; 0 past the capacity.
  double value(int bin) =>
      bindings.dsp_frame_average_get_value(handle, checkUnsigned(bin, 'bin'));

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_frame_average_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [FrameSmooth].
base mixin _FrameSmoothGenerated on DspProcessor {
  /// The values averaged, clamped to 1 .. 1024, from the next bin on; 3 by
  /// default.
  int get smoothness => bindings.dsp_frame_smooth_get_smoothness(handle);
  set smoothness(int value) => bindings.dsp_frame_smooth_set_smoothness(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The block call's frame length in samples, across blocks; 0 (the default)
  /// makes every 128-sample block a frame.
  int get frameSize => bindings.dsp_frame_smooth_get_frame_size(handle);
  set frameSize(int value) => bindings.dsp_frame_smooth_set_frame_size(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Forgets the values before: the next bin starts a new window. The block
  /// call's place in its frame is kept.
  void clear() => bindings.dsp_frame_smooth_clear(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_frame_smooth_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [FrameSource].
base mixin _FrameSourceGenerated on DspProcessor {
  /// How many values the processor keeps.
  int get capacity => bindings.dsp_frame_source_get_capacity(handle);

  /// Unsets every bin: the whole frame is the [fill] value.
  void clear() => bindings.dsp_frame_source_clear(handle);

  /// One past the last bin set: the bins from here on put out the [fill] value.
  int get length => bindings.dsp_frame_source_get_length(handle);

  /// What the bins no value was set for put out (not finite counts as 0); 0 by
  /// default.
  double get fill => bindings.dsp_frame_source_get_fill(handle);
  set fill(double value) => bindings.dsp_frame_source_set_fill(handle, value);

  /// Whether a full-spectrum frame's bins above Nyquist mirror those below
  /// (rather than put out 0); off by default.
  bool get mirror => bindings.dsp_frame_source_get_mirror(handle) != 0;
  set mirror(bool value) =>
      bindings.dsp_frame_source_set_mirror(handle, value ? 1 : 0);

  /// What bin `bin` puts out in a half-spectrum frame or a block.
  double value(int bin) =>
      bindings.dsp_frame_source_get_value(handle, checkUnsigned(bin, 'bin'));

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// Each 128-sample block (and a shorter last one) is one whole frame: sample
  /// i of each is [value] i.
  int process(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_frame_source_process(handle, output.pointer, n);
  }
}

/// The generated accessors of [FrameSnapshot].
base mixin _FrameSnapshotGenerated on DspProcessor {
  /// How many bins of a frame the processor keeps.
  int get capacity => bindings.dsp_frame_snapshot_get_capacity(handle);

  /// Takes [length] samples of [input] (by default all of it). Every block must
  /// hold at least [length] samples. Returns the number of samples taken. Each
  /// 128-sample block (and a shorter last one) is one whole frame, which
  /// [values] then reads.
  int process(DspBlock input, {int? length}) {
    final n = DspBlock.span(length, input);
    return bindings.dsp_frame_snapshot_process(handle, input.pointer, n);
  }

  /// Whole frames taken since construction or clear.
  int get frames => bindings.dsp_frame_snapshot_get_frames(handle);

  /// The bins of the last whole frame, kept or not; 0 before the first.
  int get bins => bindings.dsp_frame_snapshot_get_bins(handle);

  /// Bin `bin` of the last whole frame; 0 past its size.
  double value(int bin) =>
      bindings.dsp_frame_snapshot_get_value(handle, checkUnsigned(bin, 'bin'));

  /// The values of the last whole frame, bin k at k: its bins, at most
  /// [capacity] of them; empty before the first.
  Float32List values() => readFloatList(
    (out, capacity) =>
        bindings.dsp_frame_snapshot_get_values(handle, out, capacity),
  );

  /// Forgets every frame: [frames] and [values] are empty, and a frame being
  /// taken is dropped.
  void clear() => bindings.dsp_frame_snapshot_clear(handle);
}

/// The generated accessors of [SpectralPitchShift].
base mixin _SpectralPitchShiftGenerated on DspProcessor {
  /// How many bins the processor keeps state for.
  int get capacity => bindings.dsp_spectral_pitch_shift_get_capacity(handle);

  /// The pitch ratio, from the next frame: 2 an octave up, 0.5 an octave down,
  /// 1 (the default) unchanged. Held to 0 .. 16 (four octaves up); not finite
  /// counts as 1.
  double get ratio => bindings.dsp_spectral_pitch_shift_get_ratio(handle);
  set ratio(double value) =>
      bindings.dsp_spectral_pitch_shift_set_ratio(handle, value);

  /// A shift in Hz added to every transposed peak, either sign, from the next
  /// frame. Not finite counts as 0; 0 by default.
  double get frequencyShift =>
      bindings.dsp_spectral_pitch_shift_get_frequency_shift(handle);
  set frequencyShift(double value) =>
      bindings.dsp_spectral_pitch_shift_set_frequency_shift(handle, value);

  /// Whether bins moved out of 0 .. Nyquist are dropped instead of folded back;
  /// off by default.
  bool get clip => bindings.dsp_spectral_pitch_shift_get_clip(handle) != 0;
  set clip(bool value) =>
      bindings.dsp_spectral_pitch_shift_set_clip(handle, value ? 1 : 0);

  /// Forgets the frames before: the next one is a first frame.
  void reset() => bindings.dsp_spectral_pitch_shift_reset(handle);
}

/// The generated accessors of [SpectralFreqShift].
base mixin _SpectralFreqShiftGenerated on DspProcessor {
  /// How many bins the processor keeps.
  int get capacity => bindings.dsp_spectral_freq_shift_get_capacity(handle);

  /// The shift in Hz, either sign, from the next frame: added to every
  /// frequency. Not finite counts as 0.
  double get frequencyShift =>
      bindings.dsp_spectral_freq_shift_get_frequency_shift(handle);
  set frequencyShift(double value) =>
      bindings.dsp_spectral_freq_shift_set_frequency_shift(handle, value);

  /// Whether bins moved out of 0 .. Nyquist are dropped instead of folded back;
  /// off by default.
  bool get clip => bindings.dsp_spectral_freq_shift_get_clip(handle) != 0;
  set clip(bool value) =>
      bindings.dsp_spectral_freq_shift_set_clip(handle, value ? 1 : 0);

  /// Forgets the frames before: the next one is a first frame, its angle 0.
  void reset() => bindings.dsp_spectral_freq_shift_reset(handle);

  /// The angle the last frame was turned by, in radians.
  double get angle => bindings.dsp_spectral_freq_shift_get_angle(handle);
}
