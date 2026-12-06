// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_sampling.h of the pinned engine.

part of 'dsp_sampling.dart';

/// The generated accessors of [SampleAccess].
base mixin _SampleAccessGenerated on DspProcessor {
  /// The channel read and written, from 0; 0 by default.
  int get channel => bindings.dsp_sample_access_get_channel(handle);
  set channel(int value) => bindings.dsp_sample_access_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Whether a written value is limited to -1 .. 1 first; on by default.
  bool get clip => bindings.dsp_sample_access_get_clip(handle) != 0;
  set clip(bool value) =>
      bindings.dsp_sample_access_set_clip(handle, value ? 1 : 0);
}

/// The generated accessors of [SampleIndexWriter].
base mixin _SampleIndexWriterGenerated on DspProcessor {
  /// Writes [buffer] from the next call on; null unbinds, and an unbound writer
  /// writes nothing. The writer takes a share of the buffer of its own, so it
  /// goes on writing it after every [SampleBuffer] handle on it is disposed,
  /// and lets go of it at the next [setBuffer] or at [dispose]. Allocates and
  /// locks: call it off a real-time loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_sample_index_writer_set_buffer(
        handle,
        buffer?.handle ?? nullptr,
      ),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The channel written, from 0; 0 by default.
  int get channel => bindings.dsp_sample_index_writer_get_channel(handle);
  set channel(int value) => bindings.dsp_sample_index_writer_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );
}

/// The generated accessors of [SampleIndexReader].
base mixin _SampleIndexReaderGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_sample_index_reader_set_buffer(
        handle,
        buffer?.handle ?? nullptr,
      ),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The channel read, from 0; 0 by default.
  int get channel => bindings.dsp_sample_index_reader_get_channel(handle);
  set channel(int value) => bindings.dsp_sample_index_reader_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The channel's sample at [index], truncated and held inside the buffer; 0
  /// for a channel the buffer lacks or an empty buffer.
  double read(double index) =>
      bindings.dsp_sample_index_reader_read(handle, index);

  /// Produces [length] samples (by default as many as [indexes] holds), reading
  /// [indexes] per sample (one value per sample), into [output]. Every block
  /// must hold at least [length] samples, and an output may be an input block
  /// (in place). Returns the number of samples written. Sample i of [output] is
  /// the channel at `indexes[i]`, read as [read] does.
  int process(DspBlock output, {required DspBlock indexes, int? length}) {
    final n = DspBlock.span(length, indexes);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_sample_index_reader_process(
      handle,
      indexes.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [output] holds), with
  /// [index] fixed for the call, into [output]. Every block must hold at least
  /// [length] samples, and an output may be an input block (in place). Returns
  /// the number of samples written. Every sample is the channel at [index],
  /// read as [read] does.
  int processIndex(DspBlock output, {required double index, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_sample_index_reader_process_index(
      handle,
      index,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [TableLookup].
base mixin _TableLookupGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_table_lookup_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The channel of the buffer the table is, from 0; 0 by default.
  int get channel => bindings.dsp_table_lookup_get_channel(handle);
  set channel(int value) => bindings.dsp_table_lookup_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// How the table is read between two entries; [TableInterp.none] by default.
  TableInterp get interp =>
      TableInterp.fromNative(bindings.dsp_table_lookup_get_interp(handle));
  set interp(TableInterp value) =>
      bindings.dsp_table_lookup_set_interp(handle, value.native);

  /// What the table reads outside its length; [TableExtend.zero] by default.
  TableExtend get extend =>
      TableExtend.fromNative(bindings.dsp_table_lookup_get_extend(handle));
  set extend(TableExtend value) =>
      bindings.dsp_table_lookup_set_extend(handle, value.native);

  /// What the input is: an index, or triggers that step or draw the position;
  /// [TableMode.lookup] by default.
  TableMode get mode =>
      TableMode.fromNative(bindings.dsp_table_lookup_get_mode(handle));
  set mode(TableMode value) =>
      bindings.dsp_table_lookup_set_mode(handle, value.native);

  /// What counts as a trigger in [TableMode.increment] and [TableMode.random];
  /// [TableTrigger.rising] by default.
  TableTrigger get trigger =>
      TableTrigger.fromNative(bindings.dsp_table_lookup_get_trigger(handle));
  set trigger(TableTrigger value) =>
      bindings.dsp_table_lookup_set_trigger(handle, value.native);

  /// Scale the input range `lo` .. `hi` to the table's length; equal ends, or
  /// one not finite, clear it.
  void setInputMap(double lo, double hi) =>
      bindings.dsp_table_lookup_set_input_map(handle, lo, hi);

  /// Clears the input map: the input is a table index again.
  void clearInputMap() => bindings.dsp_table_lookup_clear_input_map(handle);

  /// Whether an input map ([setInputMap]) is set.
  bool get hasInputMap => bindings.dsp_table_lookup_has_input_map(handle) != 0;

  /// Scale the table's value range to `lo` .. `hi`; equal ends, or one not
  /// finite, clear it.
  void setOutputScale(double lo, double hi) =>
      bindings.dsp_table_lookup_set_output_scale(handle, lo, hi);

  /// Clears the output scale: the table's values come out as they are.
  void clearOutputScale() =>
      bindings.dsp_table_lookup_clear_output_scale(handle);

  /// Whether an output scale ([setOutputScale]) is set.
  bool get hasOutputScale =>
      bindings.dsp_table_lookup_has_output_scale(handle) != 0;

  /// The value range the output scale maps from; below 1 is 1. 128 by default.
  int get range => bindings.dsp_table_lookup_get_range(handle);
  set range(int value) => bindings.dsp_table_lookup_set_range(handle, value);

  /// Whether the value range is -range .. range rather than 0 .. range - 1; off
  /// by default.
  bool get signedRange =>
      bindings.dsp_table_lookup_get_signed_range(handle) != 0;
  set signedRange(bool value) =>
      bindings.dsp_table_lookup_set_signed_range(handle, value ? 1 : 0);

  /// Restart the random draws.
  void seed(int seed) =>
      bindings.dsp_table_lookup_seed(handle, checkUnsigned(seed, 'seed'));

  /// A number for the input while no signal drives it: the position in
  /// [TableMode.lookup], a trigger test in [TableMode.increment] and
  /// [TableMode.random]. Reads the bound buffer.
  void setValue(double value) =>
      bindings.dsp_table_lookup_set_value(handle, value);

  /// Where the next [next] or [prev] goes from, read itself rather than stepped
  /// to.
  void goTo(double index) => bindings.dsp_table_lookup_go_to(handle, index);

  /// Step the position one entry up (past the end to the start).
  void next() => bindings.dsp_table_lookup_next(handle);

  /// Step the position one entry down (below 0 to the end).
  void prev() => bindings.dsp_table_lookup_prev(handle);

  /// Make the position an entry drawn at random, in proportion to its value.
  void draw() => bindings.dsp_table_lookup_draw(handle);

  /// The position, as a table index.
  double get position => bindings.dsp_table_lookup_get_position(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written. In [TableMode.lookup] [input] is an index per sample; in
  /// the other modes it holds triggers.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_table_lookup_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [output] holds), into
  /// [output]. Every block must hold at least [length] samples, and an output
  /// may be an input block (in place). Returns the number of samples written.
  /// With no input signal: every sample is the table at the [position].
  int processPosition(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_table_lookup_process_position(
      handle,
      output.pointer,
      n,
    );
  }

  /// One sample: the table at [index] (no input map) through the interpolation,
  /// the out-of-range rule and the output scale.
  double read(double index) => bindings.dsp_table_lookup_read(handle, index);
}

/// The generated accessors of [TransferLookup].
base mixin _TransferLookupGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_transfer_lookup_set_buffer(
        handle,
        buffer?.handle ?? nullptr,
      ),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The channel of the buffer the transfer function is, from 0; 0 by default.
  int get channel => bindings.dsp_transfer_lookup_get_channel(handle);
  set channel(int value) => bindings.dsp_transfer_lookup_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The frame an input of -1 reads; below 0 is 0. 0 by default.
  int get offset => bindings.dsp_transfer_lookup_get_offset(handle);
  set offset(int value) =>
      bindings.dsp_transfer_lookup_set_offset(handle, value);

  /// The frame the table ends before, from the start of the buffer; below 0 is
  /// 0. 512 by default.
  int get size => bindings.dsp_transfer_lookup_get_size(handle);
  set size(int value) => bindings.dsp_transfer_lookup_set_size(handle, value);

  /// The transfer function at input [x] (-1 .. 1); 0 outside it or without a
  /// table.
  double read(double x) => bindings.dsp_transfer_lookup_read(handle, x);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_transfer_lookup_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [output] holds), with [x]
  /// fixed for the call, into [output]. Every block must hold at least [length]
  /// samples, and an output may be an input block (in place). Returns the
  /// number of samples written.
  int processValue(DspBlock output, {required double x, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_transfer_lookup_process_value(
      handle,
      x,
      output.pointer,
      n,
    );
  }
}

/// The generated accessors of [WaveReader].
base mixin _WaveReaderGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_wave_reader_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
  /// off a real-time loop.
  int get channels => bindings.dsp_wave_reader_get_channels(handle);
  set channels(int value) => checkStatus(
    bindings.dsp_wave_reader_set_channels(
      handle,
      checkUnsigned(value, 'value'),
    ),
    bindings,
  );

  /// The region's start in ms into the buffer. 0 by default.
  double get start => bindings.dsp_wave_reader_get_start(handle);
  set start(double value) => bindings.dsp_wave_reader_set_start(handle, value);

  /// The region's end in ms into the buffer; 0 (the default) is the end of the
  /// buffer.
  double get end => bindings.dsp_wave_reader_get_end(handle);
  set end(double value) => bindings.dsp_wave_reader_set_end(handle, value);

  /// The rows the region is cut into; 0 and 1 are one row. 1 by default.
  int get rows => bindings.dsp_wave_reader_get_rows(handle);
  set rows(int value) =>
      bindings.dsp_wave_reader_set_rows(handle, checkUnsigned(value, 'value'));

  /// How the region is read between two samples; [WaveInterp.linear] by
  /// default.
  WaveInterp get interp =>
      WaveInterp.fromNative(bindings.dsp_wave_reader_get_interp(handle));
  set interp(WaveInterp value) =>
      bindings.dsp_wave_reader_set_interp(handle, value.native);

  /// The bias of the [WaveInterp.hermite] curve; 0 by default.
  double get bias => bindings.dsp_wave_reader_get_bias(handle);
  set bias(double value) => bindings.dsp_wave_reader_set_bias(handle, value);

  /// The tension of the [WaveInterp.hermite] curve; 0 by default.
  double get tension => bindings.dsp_wave_reader_get_tension(handle);
  set tension(double value) =>
      bindings.dsp_wave_reader_set_tension(handle, value);

  /// One sample of buffer channel [channel] at [phase] (0 .. 1 over the
  /// region), in the row [rowPhase] (0 .. 1) picks.
  double read(int channel, double phase, double rowPhase) =>
      bindings.dsp_wave_reader_read(
        handle,
        checkUnsigned(channel, 'channel'),
        phase,
        rowPhase,
      );
}

/// The generated accessors of [FirFilter].
base mixin _FirFilterGenerated on DspProcessor {
  /// Reads the taps from [buffer], at the start of every block, from the next
  /// call on; null unbinds, and an unbound filter outputs silence. The filter
  /// takes a share of the buffer of its own, so it goes on reading it after
  /// every [SampleBuffer] handle on it is disposed, and lets go of it at the
  /// next [setBuffer] or at [dispose]. Allocates and locks: call it off a
  /// real-time loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_fir_filter_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The channel of the buffer the taps are read from, from 0; 0 by default.
  int get channel => bindings.dsp_fir_filter_get_channel(handle);
  set channel(int value) => bindings.dsp_fir_filter_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The frame of the first tap; below 0 is 0. 0 by default.
  int get offset => bindings.dsp_fir_filter_get_offset(handle);
  set offset(int value) => bindings.dsp_fir_filter_set_offset(handle, value);

  /// The number of taps, 0 .. 4096 (held there); 0 (the default) outputs
  /// silence.
  int get size => bindings.dsp_fir_filter_get_size(handle);
  set size(int value) => bindings.dsp_fir_filter_set_size(handle, value);

  /// Set the input history to 0.
  void clear() => bindings.dsp_fir_filter_clear(handle);

  /// The taps the last block used: the size cut at the end of the buffer.
  int get taps => bindings.dsp_fir_filter_get_taps(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [output]. Every block must hold at least [length] samples,
  /// and an output may be an input block (in place). Returns the number of
  /// samples written.
  int process(DspBlock input, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    return bindings.dsp_fir_filter_process(
      handle,
      input.pointer,
      output.pointer,
      n,
    );
  }

  /// Produces [length] samples (by default as many as [output] holds), with [x]
  /// fixed for the call, into [output]. Every block must hold at least [length]
  /// samples, and an output may be an input block (in place). Returns the
  /// number of samples written.
  int processValue(DspBlock output, {required double x, int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_fir_filter_process_value(handle, x, output.pointer, n);
  }
}

/// The generated accessors of [Stutter].
base mixin _StutterGenerated on DspProcessor {
  /// The samples the record buffer holds, fixed at construction.
  int get capacity => bindings.dsp_stutter_get_capacity(handle);

  /// The outputs (and phases), fixed at construction.
  int get outputs => bindings.dsp_stutter_get_outputs(handle);

  /// The largest size, at most the capacity. The capacity.
  int get maxSize => bindings.dsp_stutter_get_max_size(handle);
  set maxSize(int value) =>
      bindings.dsp_stutter_set_max_size(handle, checkUnsigned(value, 'value'));

  /// The samples a trigger copies, at most the max size.
  int get size => bindings.dsp_stutter_get_size(handle);
  set size(int value) =>
      bindings.dsp_stutter_set_size(handle, checkUnsigned(value, 'value'));

  /// Whether a trigger is a positive edge (the default) rather than a negative
  /// one.
  bool get positive => bindings.dsp_stutter_get_polarity(handle) != 0;
  set positive(bool value) =>
      bindings.dsp_stutter_set_polarity(handle, value ? 1 : 0);

  /// Samples copied per engine block after a trigger; 0 copies at once.
  int get copyRate => bindings.dsp_stutter_get_copy_rate(handle);
  set copyRate(int value) =>
      bindings.dsp_stutter_set_copy_rate(handle, checkUnsigned(value, 'value'));

  /// The random gain variation, 0 .. 1. 0 by default.
  double get ampVariation => bindings.dsp_stutter_get_amp_variation(handle);
  set ampVariation(double value) =>
      bindings.dsp_stutter_set_amp_variation(handle, value);

  /// The chance in percent that a trigger silences the outputs. 0 by default.
  double get dropoutChance => bindings.dsp_stutter_get_dropout_chance(handle);
  set dropoutChance(double value) =>
      bindings.dsp_stutter_set_dropout_chance(handle, value);

  /// The chance in percent that a trigger keeps the fragment it has. 0 by
  /// default.
  double get repeatChance => bindings.dsp_stutter_get_repeat_chance(handle);
  set repeatChance(double value) =>
      bindings.dsp_stutter_set_repeat_chance(handle, value);

  /// Restarts the random draws of the gain, the dropouts and the repeats from
  /// [seed].
  void seed(int seed) =>
      bindings.dsp_stutter_seed(handle, checkUnsigned(seed, 'seed'));

  /// Copy at the first sample of the next block (Max's bang).
  void trigger() => bindings.dsp_stutter_trigger(handle);

  /// Zero the record buffer and the fragment, stop a copy.
  void clear() => bindings.dsp_stutter_clear(handle);

  /// The fragment's length: the size at the last trigger that copied.
  int get length => bindings.dsp_stutter_get_length(handle);

  /// Whether the last trigger dropped the outputs out.
  bool get droppedOut => bindings.dsp_stutter_get_dropped_out(handle) != 0;

  /// The gain the last trigger drew.
  double get gain => bindings.dsp_stutter_get_gain(handle);

  /// Whether a copy spread over blocks still runs.
  bool get copying => bindings.dsp_stutter_get_copying(handle) != 0;

  /// The fragment the last trigger copied, [length] samples.
  Float32List fragment() => readFloatList(
    (out, capacity) => bindings.dsp_stutter_get_fragment(handle, out, capacity),
  );
}

/// The generated accessors of [BufferRecorder].
base mixin _BufferRecorderGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_buffer_recorder_set_buffer(
        handle,
        buffer?.handle ?? nullptr,
      ),
      bindings,
    );
    keepAlive(buffer);
  }

  /// Starts recording (at the loop start, or with [append] where the last
  /// recording stopped), or stops.
  void record(bool on) =>
      bindings.dsp_buffer_recorder_record(handle, on ? 1 : 0);

  /// Whether a recording runs; 0 once it stopped at the end point.
  bool get recording => bindings.dsp_buffer_recorder_get_recording(handle) != 0;

  /// Whether a recording that starts goes on where the last one stopped rather
  /// than at the loop start; off by default.
  bool get append => bindings.dsp_buffer_recorder_get_append(handle) != 0;
  set append(bool value) =>
      bindings.dsp_buffer_recorder_set_append(handle, value ? 1 : 0);

  /// Whether a recording that reaches the loop end goes on from the loop start
  /// rather than stopping; off by default.
  bool get loop => bindings.dsp_buffer_recorder_get_loop(handle) != 0;
  set loop(bool value) =>
      bindings.dsp_buffer_recorder_set_loop(handle, value ? 1 : 0);

  /// Sets both loop points in ms; an end of 0 is the end of the buffer.
  void setLoopPoints(double startMs, double endMs) =>
      bindings.dsp_buffer_recorder_set_loop_points(handle, startMs, endMs);

  /// The loop start in ms into the buffer; 0 by default.
  double get loopStart => bindings.dsp_buffer_recorder_get_loop_start(handle);
  set loopStart(double value) =>
      bindings.dsp_buffer_recorder_set_loop_start(handle, value);

  /// The loop end in ms into the buffer; 0 (the default) is the end of the
  /// buffer.
  double get loopEnd => bindings.dsp_buffer_recorder_get_loop_end(handle);
  set loopEnd(double value) =>
      bindings.dsp_buffer_recorder_set_loop_end(handle, value);

  /// Both loop points back to 0: the whole buffer.
  void reset() => bindings.dsp_buffer_recorder_reset(handle);

  /// The frame the next sample goes to.
  int get position => bindings.dsp_buffer_recorder_get_position(handle);

  /// Runs [length] samples of [input] (by default all of it) through the
  /// processor, into [sync]. Every output is optional: pass only the ones you
  /// read. Every block must hold at least [length] samples, and an output may
  /// be an input block (in place). Returns the number of samples written.
  /// Records into channel 0. [sync] gets the sync signal: 0 .. 1 over the loop
  /// while recording.
  int process(DspBlock input, {DspBlock? sync, int? length}) {
    final n = DspBlock.span(length, input);
    final written = bindings.dsp_buffer_recorder_process(
      handle,
      input.pointer,
      DspBlock.optional(n, sync, 'sync'),
      n,
    );
    keepAlive(sync);
    return written;
  }
}

/// The generated accessors of [BufferPlayer].
base mixin _BufferPlayerGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_buffer_player_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
  /// off a real-time loop.
  int get channels => bindings.dsp_buffer_player_get_channels(handle);
  set channels(int value) => checkStatus(
    bindings.dsp_buffer_player_set_channels(
      handle,
      checkUnsigned(value, 'value'),
    ),
    bindings,
  );

  /// Stops playback. Not an end: [done] stays false.
  void stop() => bindings.dsp_buffer_player_stop(handle);

  /// Pauses playback where it is.
  void pause() => bindings.dsp_buffer_player_pause(handle);

  /// Resumes playback paused with [pause].
  void resume() => bindings.dsp_buffer_player_resume(handle);

  /// Whether the player plays (paused or not).
  bool get playing => bindings.dsp_buffer_player_get_playing(handle) != 0;

  /// Whether playback is paused.
  bool get paused => bindings.dsp_buffer_player_get_paused(handle) != 0;

  /// Whether a block of the last process call reached the end point (not in a
  /// loop). A start, stop, pause or resume clears it.
  bool get done => bindings.dsp_buffer_player_get_done(handle) != 0;

  /// Where playback is, in ms into the buffer.
  double get position => bindings.dsp_buffer_player_get_position(handle);

  /// Whether playback that reaches the end point starts again at the start
  /// point; off by default.
  bool get loop => bindings.dsp_buffer_player_get_loop(handle) != 0;
  set loop(bool value) =>
      bindings.dsp_buffer_player_set_loop(handle, value ? 1 : 0);

  /// Whether the loop is crossfaded over [interpTime]; off by default.
  bool get loopInterp =>
      bindings.dsp_buffer_player_get_loop_interp(handle) != 0;
  set loopInterp(bool value) =>
      bindings.dsp_buffer_player_set_loop_interp(handle, value ? 1 : 0);

  /// The loop crossfade in ms; below 0 or NaN is 0. 50 by default.
  double get interpTime => bindings.dsp_buffer_player_get_interp_time(handle);
  set interpTime(double value) =>
      bindings.dsp_buffer_player_set_interp_time(handle, value);
}

/// The generated accessors of [GroovePlayer].
base mixin _GroovePlayerGenerated on DspProcessor {
  /// Reads (or writes) [buffer] from the next call on; null unbinds, and an
  /// unbound processor reads silence and writes nothing. The processor takes a
  /// share of the buffer of its own, so it goes on with the buffer after every
  /// [SampleBuffer] handle on it is disposed, and lets go of it at the next
  /// [setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
  /// loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_groove_player_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
  /// off a real-time loop.
  int get channels => bindings.dsp_groove_player_get_channels(handle);
  set channels(int value) => checkStatus(
    bindings.dsp_groove_player_set_channels(
      handle,
      checkUnsigned(value, 'value'),
    ),
    bindings,
  );

  /// Jump to `ms` and play from there; below 0 or NaN is 0.
  void setPosition(double ms) =>
      bindings.dsp_groove_player_set_position(handle, ms);

  /// Where playback is, in ms into the buffer.
  double get position => bindings.dsp_groove_player_get_position(handle);

  /// Jumps to the loop start and plays from there.
  void startLoop() => bindings.dsp_groove_player_start_loop(handle);

  /// Jumps to the loop end and plays from there.
  void endLoop() => bindings.dsp_groove_player_end_loop(handle);

  /// Stops until the next [setPosition], [startLoop] or [endLoop].
  void stop() => bindings.dsp_groove_player_stop(handle);

  /// Whether the player plays.
  bool get playing => bindings.dsp_groove_player_get_playing(handle) != 0;

  /// Both loop points in ms; an end of 0 is the end of the buffer.
  void setLoopPoints(double startMs, double endMs) =>
      bindings.dsp_groove_player_set_loop_points(handle, startMs, endMs);

  /// The loop start in ms into the buffer; 0 by default.
  double get loopStart => bindings.dsp_groove_player_get_loop_start(handle);
  set loopStart(double value) =>
      bindings.dsp_groove_player_set_loop_start(handle, value);

  /// The loop end in ms into the buffer; 0 (the default) is the end of the
  /// buffer.
  double get loopEnd => bindings.dsp_groove_player_get_loop_end(handle);
  set loopEnd(double value) =>
      bindings.dsp_groove_player_set_loop_end(handle, value);

  /// Both loop points back to 0: the whole buffer.
  void reset() => bindings.dsp_groove_player_reset(handle);

  /// What playback does at the loop points; [GrooveLoop.off] by default.
  GrooveLoop get loop =>
      GrooveLoop.fromNative(bindings.dsp_groove_player_get_loop(handle));
  set loop(GrooveLoop value) =>
      bindings.dsp_groove_player_set_loop(handle, value.native);

  /// Whether the loop is crossfaded over [interpTime]; off by default.
  bool get loopInterp =>
      bindings.dsp_groove_player_get_loop_interp(handle) != 0;
  set loopInterp(bool value) =>
      bindings.dsp_groove_player_set_loop_interp(handle, value ? 1 : 0);

  /// The loop crossfade in ms; below 0 or NaN is 0. 50 by default.
  double get interpTime => bindings.dsp_groove_player_get_interp_time(handle);
  set interpTime(double value) =>
      bindings.dsp_groove_player_set_interp_time(handle, value);
}

/// The generated accessors of [TimeStretch].
base mixin _TimeStretchGenerated on DspProcessor {
  /// The length factor, held to the min .. max; not finite or not above 0:
  /// ignored. 1 by default.
  double get stretch => bindings.dsp_time_stretch_get_stretch(handle);
  set stretch(double value) =>
      bindings.dsp_time_stretch_set_stretch(handle, value);

  /// The pitch factor, held to the min .. max. 1 by default.
  double get pitch => bindings.dsp_time_stretch_get_pitch(handle);
  set pitch(double value) => bindings.dsp_time_stretch_set_pitch(handle, value);

  /// Sets the [pitch] in cents: a factor of 2 to the power cents / 1200.
  void setCents(double cents) =>
      bindings.dsp_time_stretch_set_cents(handle, cents);

  /// The analysis frame and overlap; [StretchQuality.better] by default.
  StretchQuality get quality =>
      StretchQuality.fromNative(bindings.dsp_time_stretch_get_quality(handle));
  set quality(StretchQuality value) =>
      bindings.dsp_time_stretch_set_quality(handle, value.native);

  /// The material the stretch is tuned for; [StretchMode.basic] by default.
  StretchMode get mode =>
      StretchMode.fromNative(bindings.dsp_time_stretch_get_mode(handle));
  set mode(StretchMode value) =>
      bindings.dsp_time_stretch_set_mode(handle, value.native);

  /// 1 pulls the result onto the nearest semitone. 0 by default.
  bool get pitchCorrection =>
      bindings.dsp_time_stretch_get_pitch_correction(handle) != 0;
  set pitchCorrection(bool value) =>
      bindings.dsp_time_stretch_set_pitch_correction(handle, value ? 1 : 0);

  /// The A the correction tunes from, held to 400 .. 500 Hz. 440 by default.
  double get standardPitch =>
      bindings.dsp_time_stretch_get_standard_pitch(handle);
  set standardPitch(double value) =>
      bindings.dsp_time_stretch_set_standard_pitch(handle, value);

  /// How long the correction takes to reach full strength, in ms. 0 by default.
  double get slurTime => bindings.dsp_time_stretch_get_slur_time(handle);
  set slurTime(double value) =>
      bindings.dsp_time_stretch_set_slur_time(handle, value);

  /// Clears the time map: the one [stretch] factor applies again.
  void clearMarkers() => bindings.dsp_time_stretch_clear_markers(handle);

  /// How many frames the result of `frames` source frames has.
  int outputFrames(int frames) => bindings.dsp_time_stretch_output_frames(
    handle,
    checkUnsigned(frames, 'frames'),
  );

  /// The frame size a buffer at [rate] Hz is analysed with.
  int frameSize(double rate) =>
      bindings.dsp_time_stretch_frame_size(handle, rate);

  /// The overlap a buffer is analysed with.
  int overlap() => bindings.dsp_time_stretch_overlap(handle);
}

/// The generated accessors of [WaveformView].
base mixin _WaveformViewGenerated on DspProcessor {
  /// The buffer's length in [frames] and its [sampleRate] (0 or less: the
  /// engine's).
  void setShape(int frames, double sampleRate) =>
      bindings.dsp_waveform_view_set_shape(
        handle,
        checkUnsigned(frames, 'frames'),
        sampleRate,
      );

  /// The buffer's length in frames.
  int get frames => bindings.dsp_waveform_view_get_frames(handle);

  /// The buffer's sample rate.
  double get sampleRate => bindings.dsp_waveform_view_get_sample_rate(handle);

  /// The buffer's length in ms.
  double get bufferLength =>
      bindings.dsp_waveform_view_get_buffer_length(handle);

  /// The start of the part shown, in ms.
  double get displayStart =>
      bindings.dsp_waveform_view_get_display_start(handle);

  /// The length of the part shown, in ms.
  double get displayLength =>
      bindings.dsp_waveform_view_get_display_length(handle);

  /// Whether the whole buffer is shown.
  bool get wholeBuffer =>
      bindings.dsp_waveform_view_get_whole_buffer(handle) != 0;

  /// The start of the selection, in ms.
  double get selectionStart =>
      bindings.dsp_waveform_view_get_selection_start(handle);

  /// The end of the selection, in ms.
  double get selectionEnd =>
      bindings.dsp_waveform_view_get_selection_end(handle);

  /// What [setLine] counts in; [WaveformUnit.ms] by default.
  WaveformUnit get lineUnit =>
      WaveformUnit.fromNative(bindings.dsp_waveform_view_get_line_unit(handle));
  set lineUnit(WaveformUnit value) =>
      bindings.dsp_waveform_view_set_line_unit(handle, value.native);

  /// What a mouse gesture does; [WaveformMode.select] by default.
  WaveformMode get mode =>
      WaveformMode.fromNative(bindings.dsp_waveform_view_get_mode(handle));
  set mode(WaveformMode value) =>
      bindings.dsp_waveform_view_set_mode(handle, value.native);

  /// When a gesture reports the selection; [WaveformOutput.continuous] by
  /// default.
  WaveformOutput get output =>
      WaveformOutput.fromNative(bindings.dsp_waveform_view_get_output(handle));
  set output(WaveformOutput value) =>
      bindings.dsp_waveform_view_set_output(handle, value.native);

  /// Whether a change made by a call (not the mouse) is left unreported; off by
  /// default.
  bool get quiet => bindings.dsp_waveform_view_get_quiet(handle) != 0;
  set quiet(bool value) =>
      bindings.dsp_waveform_view_set_quiet(handle, value ? 1 : 0);

  /// What a selection time snaps to; [WaveformSnap.none] by default.
  WaveformSnap get snap =>
      WaveformSnap.fromNative(bindings.dsp_waveform_view_get_snap(handle));
  set snap(WaveformSnap value) =>
      bindings.dsp_waveform_view_set_snap(handle, value.native);

  /// The grid step, counted in [unit]; NaN is ignored. 1000 by default.
  double get grid => bindings.dsp_waveform_view_get_grid(handle);
  set grid(double value) => bindings.dsp_waveform_view_set_grid(handle, value);

  /// The grid in ms; 0 when there is none.
  double get gridSpacing => bindings.dsp_waveform_view_get_grid_spacing(handle);

  /// How many ticks divide a grid step; 0 for none.
  int get ticks => bindings.dsp_waveform_view_get_ticks(handle);
  set ticks(int value) => bindings.dsp_waveform_view_set_ticks(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Where the grid starts, in ms.
  double get offset => bindings.dsp_waveform_view_get_offset(handle);
  set offset(double value) =>
      bindings.dsp_waveform_view_set_offset(handle, value);

  /// What the grid is counted in; [WaveformUnit.ms] by default.
  WaveformUnit get unit =>
      WaveformUnit.fromNative(bindings.dsp_waveform_view_get_unit(handle));
  set unit(WaveformUnit value) =>
      bindings.dsp_waveform_view_set_unit(handle, value.native);

  /// Sets the tempo in [bpm] (0 or less, or NaN, keeps it) and the
  /// [beatsPerBar] (0 keeps them).
  void setTempo(double bpm, int beatsPerBar) =>
      bindings.dsp_waveform_view_set_tempo(
        handle,
        bpm,
        checkUnsigned(beatsPerBar, 'beatsPerBar'),
      );

  /// The tempo of [WaveformUnit.bpm]; 120 by default.
  double get tempo => bindings.dsp_waveform_view_get_tempo(handle);

  /// The beats in a bar of [WaveformUnit.bpm]; 4 by default.
  int get beats => bindings.dsp_waveform_view_get_beats(handle);

  /// The vertical magnification; 1 by default.
  double get verticalZoom =>
      bindings.dsp_waveform_view_get_vertical_zoom(handle);
  set verticalZoom(double value) =>
      bindings.dsp_waveform_view_set_vertical_zoom(handle, value);

  /// Where the zero line sits, from -1 (bottom) to 1 (top); 0 by default.
  double get verticalOffset =>
      bindings.dsp_waveform_view_get_vertical_offset(handle);
  set verticalOffset(double value) =>
      bindings.dsp_waveform_view_set_vertical_offset(handle, value);

  /// Whether [WaveformMode.draw] limits what it writes to -1 .. 1; off by
  /// default.
  bool get clipDraw => bindings.dsp_waveform_view_get_clip_draw(handle) != 0;
  set clipDraw(bool value) =>
      bindings.dsp_waveform_view_set_clip_draw(handle, value ? 1 : 0);

  /// Whether a vertical drag in [WaveformMode.move] zooms in when it goes down
  /// rather than up; off by default.
  bool get zoomDown => bindings.dsp_waveform_view_get_zoom_down(handle) != 0;
  set zoomDown(bool value) =>
      bindings.dsp_waveform_view_set_zoom_down(handle, value ? 1 : 0);

  /// The channel shown and drawn, from 0; 0 by default.
  int get channel => bindings.dsp_waveform_view_get_channel(handle);
  set channel(int value) => bindings.dsp_waveform_view_set_channel(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The amplitude at `y`.
  double amplitude(double y) => bindings.dsp_waveform_view_amplitude(handle, y);
}
