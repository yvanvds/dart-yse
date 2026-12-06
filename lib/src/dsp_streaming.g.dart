// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_streaming.h of the pinned engine.

part of 'dsp_streaming.dart';

/// The generated accessors of [FileStreamPlayer].
base mixin _FileStreamPlayerGenerated on DspProcessor {
  /// The number of outputs. Allocates: only while no other thread processes the
  /// player.
  int get channels => bindings.dsp_file_stream_player_get_channels(handle);
  set channels(int value) => checkStatus(
    bindings.dsp_file_stream_player_set_channels(
      handle,
      checkUnsigned(value, 'value'),
    ),
    bindings,
  );

  /// Free the streams the audio side let go. Takes the control lock.
  void collect() => bindings.dsp_file_stream_player_collect(handle);

  /// Whether streams the audio side let go wait to be freed. Any thread.
  bool get releasePending =>
      bindings.dsp_file_stream_player_get_release_pending(handle) != 0;

  /// Play cue `number` from its start: 0 stops, 1 is the open file.
  void play(int number) => bindings.dsp_file_stream_player_play(handle, number);

  /// Plays the open file from [startMs] to [endMs] (0 or below: its end).
  void seek(double startMs, double endMs) =>
      bindings.dsp_file_stream_player_seek(handle, startMs, endMs);

  /// Stops playback.
  void stop() => bindings.dsp_file_stream_player_stop(handle);

  /// Pauses playback where it is.
  void pause() => bindings.dsp_file_stream_player_pause(handle);

  /// Resumes playback paused with [pause].
  void resume() => bindings.dsp_file_stream_player_resume(handle);

  /// Whether every cue loops; off by default.
  bool get loop => bindings.dsp_file_stream_player_get_loop(handle) != 0;
  set loop(bool value) =>
      bindings.dsp_file_stream_player_set_loop(handle, value ? 1 : 0);

  /// The one cue that loops, 0 for none; 0 by default.
  int get loopOne => bindings.dsp_file_stream_player_get_loop_one(handle);
  set loopOne(int value) =>
      bindings.dsp_file_stream_player_set_loop_one(handle, value);

  /// The speed, 1 normal, below 0 backward; not a number is 0.
  double get speed => bindings.dsp_file_stream_player_get_speed(handle);
  set speed(double value) =>
      bindings.dsp_file_stream_player_set_speed(handle, value);

  /// Whether the outputs past the file's channels repeat them (rather than stay
  /// silent); off by default.
  bool get modout => bindings.dsp_file_stream_player_get_modout(handle) != 0;
  set modout(bool value) =>
      bindings.dsp_file_stream_player_set_modout(handle, value ? 1 : 0);

  /// The pitch shift as a ratio; not a finite number above 0 is ignored. 1 by
  /// default.
  double get pitchShift =>
      bindings.dsp_file_stream_player_get_pitch_shift(handle);
  set pitchShift(double value) =>
      bindings.dsp_file_stream_player_set_pitch_shift(handle, value);

  /// The pitch shift in cents, on top; not finite is ignored. 0 by default.
  double get pitchShiftCents =>
      bindings.dsp_file_stream_player_get_pitch_shift_cents(handle);
  set pitchShiftCents(double value) =>
      bindings.dsp_file_stream_player_set_pitch_shift_cents(handle, value);

  /// Whether the speed changes only the tempo, not the pitch; off by default.
  bool get timeStretch =>
      bindings.dsp_file_stream_player_get_time_stretch(handle) != 0;
  set timeStretch(bool value) =>
      bindings.dsp_file_stream_player_set_time_stretch(handle, value ? 1 : 0);

  /// The pitch shifters' algorithm; a value outside the enum is ignored.
  PitchQuality get quality => PitchQuality.fromNative(
    bindings.dsp_file_stream_player_get_quality(handle),
  );
  set quality(PitchQuality value) =>
      bindings.dsp_file_stream_player_set_quality(handle, value.native);

  /// Whether playback stopped in the last process call (an end, or stop).
  bool get done => bindings.dsp_file_stream_player_get_done(handle) != 0;

  /// The loops the cue that plays made in the last process call.
  int get looped => bindings.dsp_file_stream_player_get_looped(handle);

  /// Whether a cue plays (paused or not).
  bool get playing => bindings.dsp_file_stream_player_get_playing(handle) != 0;

  /// Whether playback is paused.
  bool get paused => bindings.dsp_file_stream_player_get_paused(handle) != 0;

  /// The cue that plays, 0 none.
  int get playingCue => bindings.dsp_file_stream_player_get_cue(handle);

  /// Whether the player has a stream for cue [number] (1: an open file), as of
  /// the last process call.
  bool hasCue(int number) =>
      bindings.dsp_file_stream_player_has_cue(handle, number) != 0;

  /// Whether the cue table changed since the streams in use were opened: time
  /// to sync.
  bool get stale => bindings.dsp_file_stream_player_get_stale(handle) != 0;
}

/// The generated accessors of [FilePlaylist].
base mixin _FilePlaylistGenerated on DspProcessor {
  /// The number of outputs. Allocates: only while no other thread processes the
  /// playlist.
  int get channels => bindings.dsp_file_playlist_get_channels(handle);
  set channels(int value) => checkStatus(
    bindings.dsp_file_playlist_set_channels(
      handle,
      checkUnsigned(value, 'value'),
    ),
    bindings,
  );

  /// The number of clips in the list. Never waits on the disk.
  int get count => bindings.dsp_file_playlist_get_count(handle);

  /// Counts the changes to the list. Any thread.
  int get version => bindings.dsp_file_playlist_get_version(handle);

  /// Free the lists and streams the audio side let go. Takes the control lock.
  void collect() => bindings.dsp_file_playlist_collect(handle);

  /// Whether something the audio side let go waits to be freed. Any thread.
  bool get releasePending =>
      bindings.dsp_file_playlist_get_release_pending(handle) != 0;

  /// Play clip `number` from the start of its selection: 0 stops.
  void play(int number) => bindings.dsp_file_playlist_play(handle, number);

  /// Play the clip after the one that plays or last played.
  void next() => bindings.dsp_file_playlist_next(handle);

  /// Stops playback.
  void stop() => bindings.dsp_file_playlist_stop(handle);

  /// Pauses playback where it is.
  void pause() => bindings.dsp_file_playlist_pause(handle);

  /// Resumes playback paused with [pause].
  void resume() => bindings.dsp_file_playlist_resume(handle);

  /// Whether a clip loops, unless it says otherwise; off by default.
  bool get loop => bindings.dsp_file_playlist_get_loop(handle) != 0;
  set loop(bool value) =>
      bindings.dsp_file_playlist_set_loop(handle, value ? 1 : 0);

  /// The speed, unless a clip says otherwise: 1 normal, below 0 backward; not a
  /// finite number is ignored. 1 by default.
  double get speed => bindings.dsp_file_playlist_get_speed(handle);
  set speed(double value) =>
      bindings.dsp_file_playlist_set_speed(handle, value);

  /// The playlist's pitch shift as a ratio, which a clip's own overrides; not a
  /// finite number above 0 is ignored. 1 by default.
  double get pitchShift => bindings.dsp_file_playlist_get_pitch_shift(handle);
  set pitchShift(double value) =>
      bindings.dsp_file_playlist_set_pitch_shift(handle, value);

  /// The playlist's pitch shift in cents, on top of [pitchShift], which a
  /// clip's own overrides; not finite is ignored. 0 by default.
  double get pitchShiftCents =>
      bindings.dsp_file_playlist_get_pitch_shift_cents(handle);
  set pitchShiftCents(double value) =>
      bindings.dsp_file_playlist_set_pitch_shift_cents(handle, value);

  /// Whether the speed changes only the tempo, unless a clip says otherwise;
  /// off by default.
  bool get timeStretch =>
      bindings.dsp_file_playlist_get_time_stretch(handle) != 0;
  set timeStretch(bool value) =>
      bindings.dsp_file_playlist_set_time_stretch(handle, value ? 1 : 0);

  /// The pitch shifter's algorithm, unless a clip says otherwise.
  PitchQuality get quality =>
      PitchQuality.fromNative(bindings.dsp_file_playlist_get_quality(handle));
  set quality(PitchQuality value) =>
      bindings.dsp_file_playlist_set_quality(handle, value.native);

  /// Whether a progress report ([progressDue]) falls due every 50 ms of play.
  bool get reportProgress =>
      bindings.dsp_file_playlist_get_report_progress(handle) != 0;
  set reportProgress(bool value) =>
      bindings.dsp_file_playlist_set_report_progress(handle, value ? 1 : 0);

  /// The clip that started in the last process call, 0 none.
  int get startedClip => bindings.dsp_file_playlist_get_started(handle);

  /// The clip that stopped (its end, or stop; not when another took over).
  int get doneClip => bindings.dsp_file_playlist_get_done(handle);

  /// The clip that went on from its start.
  int get loopedClip => bindings.dsp_file_playlist_get_looped(handle);

  /// Whether a progress report fell due in the last process call.
  bool get progressDue =>
      bindings.dsp_file_playlist_get_progress_due(handle) != 0;

  /// How far through its selection the clip that plays is, 0 to 1.
  double get progress => bindings.dsp_file_playlist_get_progress(handle);

  /// The clip that plays, paused or not; 0 none. Any thread.
  int get playingClip => bindings.dsp_file_playlist_get_playing(handle);

  /// Whether playback is paused. Any thread.
  bool get paused => bindings.dsp_file_playlist_get_paused(handle) != 0;

  /// How far into its file the clip that plays is, 0 to below 1. Any thread.
  double get where => bindings.dsp_file_playlist_get_where(handle);
}

/// The generated accessors of [FileRecorder].
base mixin _FileRecorderGenerated on DspProcessor {
  /// Another input count and ring length (0: the default); closes an open file,
  /// keeping what it holds. Allocates and blocks on the disk: only while no
  /// other thread processes the recorder.
  void resize(int inputs, int ringFrames) => checkStatus(
    bindings.dsp_file_recorder_resize(
      handle,
      checkUnsigned(inputs, 'inputs'),
      checkUnsigned(ringFrames, 'ringFrames'),
    ),
    bindings,
  );

  /// The number of inputs.
  int get inputs => bindings.dsp_file_recorder_get_inputs(handle);

  /// The length of the ring the audio side records into, in frames.
  int get ringFrames => bindings.dsp_file_recorder_get_ring_frames(handle);

  /// How the next file stores samples; [RecorderSampleType.int16] by default.
  /// Any thread.
  RecorderSampleType get sampleType => RecorderSampleType.fromNative(
    bindings.dsp_file_recorder_get_sample_type(handle),
  );
  set sampleType(RecorderSampleType value) =>
      bindings.dsp_file_recorder_set_sample_type(handle, value.native);

  /// Whether a [RecorderFileType.headerless] file has the byte order opposite
  /// to this machine's; off by default.
  bool get byteSwap => bindings.dsp_file_recorder_get_byte_swap(handle) != 0;
  set byteSwap(bool value) =>
      bindings.dsp_file_recorder_set_byte_swap(handle, value ? 1 : 0);

  /// The next file's channels (held at the most); 0 is the input count.
  int get fileChannels => bindings.dsp_file_recorder_get_file_channels(handle);
  set fileChannels(int value) => bindings.dsp_file_recorder_set_file_channels(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The dither of integer samples, from the next write; [RecorderDither.off]
  /// by default.
  RecorderDither get dither =>
      RecorderDither.fromNative(bindings.dsp_file_recorder_get_dither(handle));
  set dither(RecorderDither value) =>
      bindings.dsp_file_recorder_set_dither(handle, value.native);

  /// How integer samples are quantized, from the next write;
  /// [RecorderQuantize.round] by default.
  RecorderQuantize get quantization => RecorderQuantize.fromNative(
    bindings.dsp_file_recorder_get_quantization(handle),
  );
  set quantization(RecorderQuantize value) =>
      bindings.dsp_file_recorder_set_quantization(handle, value.native);

  /// Whether a [loop] recording is put in order, oldest frame first, when its
  /// file is finished.
  bool get sortLoop => bindings.dsp_file_recorder_get_sort_loop(handle) != 0;
  set sortLoop(bool value) =>
      bindings.dsp_file_recorder_set_sort_loop(handle, value ? 1 : 0);

  /// Move what the ring holds into the file now, and finish it after a stop;
  /// returns the frames written. Blocks on the disk and takes the control lock.
  /// The background write does the same after each process call that recorded,
  /// so a host calls this only to flush at a moment of its choosing.
  int write() => bindings.dsp_file_recorder_write(handle);

  /// Frames the file holds, of the file open or the last one closed. Takes the
  /// control lock.
  int get framesWritten =>
      bindings.dsp_file_recorder_get_frames_written(handle);

  /// Whether a file is open (an open made it, no stop or close has finished it
  /// yet). Any thread.
  bool get isOpen => bindings.dsp_file_recorder_get_open(handle) != 0;

  /// Whether there is something to write. Any thread.
  bool get writePending => bindings.dsp_file_recorder_get_pending(handle) != 0;

  /// Files that could not be written to the end. Any thread.
  int get failures => bindings.dsp_file_recorder_get_failures(handle);

  /// Frames of the current or last recording dropped because the ring was full.
  /// Any thread.
  int get dropped => bindings.dsp_file_recorder_get_dropped(handle);

  /// Starts recording into the open file until stopped, or stops (and closes
  /// the open file when nothing records). Each open records once.
  void record(bool on) => bindings.dsp_file_recorder_record(handle, on ? 1 : 0);

  /// Records for [ms] milliseconds, then stops; 0 or less records until
  /// stopped.
  void recordFor(double ms) =>
      bindings.dsp_file_recorder_record_for(handle, ms);

  /// Records until stopped, keeping the last [ms] milliseconds (not into a FLAC
  /// or Ogg file).
  void loop(double ms) => bindings.dsp_file_recorder_loop(handle, ms);

  /// The fade-in at a recording's start, in ms; below 0 is 0.
  double get beginRamp => bindings.dsp_file_recorder_get_begin_ramp(handle);
  set beginRamp(double value) =>
      bindings.dsp_file_recorder_set_begin_ramp(handle, value);

  /// The fade-out at a recording's end, in ms; a stop records on that long.
  double get endRamp => bindings.dsp_file_recorder_get_end_ramp(handle);
  set endRamp(double value) =>
      bindings.dsp_file_recorder_set_end_ramp(handle, value);

  /// Whether a recording runs, its fade-out included.
  bool get recording => bindings.dsp_file_recorder_get_recording(handle) != 0;
}

/// The generated accessors of [SfzSampler].
base mixin _SfzSamplerGenerated on DspProcessor {
  /// The voices the sampler holds. Any thread.
  int get voices => bindings.dsp_sfz_sampler_get_voices(handle);

  /// Whether an instrument was handed over. Any thread.
  bool get loaded => bindings.dsp_sfz_sampler_get_loaded(handle) != 0;

  /// The regions of the instrument handed over last. Any thread.
  int get regions => bindings.dsp_sfz_sampler_get_regions(handle);

  /// Counts the pools handed over. Any thread.
  int get version => bindings.dsp_sfz_sampler_get_version(handle);

  /// Free the pool the audio side let go. Takes the control lock.
  void collect() => bindings.dsp_sfz_sampler_collect(handle);

  /// Whether a pool waits to be freed. Any thread.
  bool get collectPending =>
      bindings.dsp_sfz_sampler_get_collect_pending(handle) != 0;

  /// Starts key [note] (0 .. 127) at [velocity] (0 to 1; 0 is a note off).
  void noteOn(int note, double velocity) =>
      bindings.dsp_sfz_sampler_note_on(handle, note, velocity);

  /// Releases key [note] (held while the pedal is down).
  void noteOff(int note) => bindings.dsp_sfz_sampler_note_off(handle, note);

  /// Whether the sustain pedal is down; letting it up releases the notes it
  /// held.
  bool get sustain => bindings.dsp_sfz_sampler_get_sustain(handle) != 0;
  set sustain(bool value) =>
      bindings.dsp_sfz_sampler_set_sustain(handle, value ? 1 : 0);

  /// The pitch wheel, -1 to 1 (held there): two semitones either way.
  double get pitchBend => bindings.dsp_sfz_sampler_get_pitch_bend(handle);
  set pitchBend(double value) =>
      bindings.dsp_sfz_sampler_set_pitch_bend(handle, value);

  /// Release every note, the pedal's too.
  void allNotesOff() => bindings.dsp_sfz_sampler_all_notes_off(handle);

  /// Silence every voice at once.
  void allSoundOff() => bindings.dsp_sfz_sampler_all_sound_off(handle);

  /// Plays one raw MIDI channel message (any channel): a note on or off,
  /// controllers 64 (sustain), 120, 121 and 123, or the pitch wheel.
  void midi({required int status, required int data1, required int data2}) =>
      bindings.dsp_sfz_sampler_midi(handle, status, data1, data2);

  /// The output volume in dB, smoothed. 0 by default.
  double get volume => bindings.dsp_sfz_sampler_get_volume(handle);
  set volume(double value) =>
      bindings.dsp_sfz_sampler_set_volume(handle, value);

  /// The frequency of the [reference] key, in Hz; 0 or less, or not finite, is
  /// ignored. 440 by default.
  double get base => bindings.dsp_sfz_sampler_get_base(handle);
  set base(double value) => bindings.dsp_sfz_sampler_set_base(handle, value);

  /// The key that sounds at the base frequency, 0 .. 127. 69 by default.
  int get reference => bindings.dsp_sfz_sampler_get_reference(handle);
  set reference(int value) =>
      bindings.dsp_sfz_sampler_set_reference(handle, value);

  /// The key a scale starts on, 0 .. 127. 60 by default.
  int get middle => bindings.dsp_sfz_sampler_get_middle(handle);
  set middle(int value) => bindings.dsp_sfz_sampler_set_middle(handle, value);

  /// Sets the scale: [cents] holds the degrees above the [middle] key in cents,
  /// the last one the period (at most 128); an empty list is equal temperament.
  void setScale(List<double> cents) {
    withFloats(
      cents,
      (p) => bindings.dsp_sfz_sampler_set_scale(handle, p, cents.length),
    );
  }

  /// The degrees of the scale; 0 for equal temperament.
  int get scaleSize => bindings.dsp_sfz_sampler_get_scale_size(handle);

  /// The frequency key [note] sounds at under the tuning, in Hz.
  double pitch(int note) => bindings.dsp_sfz_sampler_pitch(handle, note);

  /// Produces [length] samples (by default as many as [left] holds), into
  /// [left] and [right]. Every block must hold at least [length] samples, and
  /// an output may be an input block (in place). Returns the number of samples
  /// written. Renders into [left] and [right], both required.
  int process({required DspBlock left, required DspBlock right, int? length}) {
    final n = DspBlock.span(length, left);
    DspBlock.check(n, right, 'right');
    return bindings.dsp_sfz_sampler_process(
      handle,
      left.pointer,
      right.pointer,
      n,
    );
  }

  /// The voices sounding after the last process call.
  int get active => bindings.dsp_sfz_sampler_get_active(handle);
}
