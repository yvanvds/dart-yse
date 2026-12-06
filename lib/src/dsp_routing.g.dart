// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_routing.h of the pinned engine.

part of 'dsp_routing.dart';

/// The generated accessors of [SignalSelector].
base mixin _SignalSelectorGenerated on DspProcessor {
  /// The channels, fixed at construction.
  int get channels => bindings.dsp_signal_selector_get_channels(handle);

  /// The open channel, counted from 1; 0 when closed. Setting 0 or below
  /// closes, above [channels] opens the last; with a [rampTime] the switch
  /// fades. Reads the channel the outputs are heading for.
  int get open => bindings.dsp_signal_selector_get_open(handle);
  set open(int value) => bindings.dsp_signal_selector_set_open(handle, value);

  /// Opens the next channel, wrapping, and channel 1 when closed.
  void next() => bindings.dsp_signal_selector_next(handle);

  /// The crossfade time of a switch in ms; 0 (the default) switches hard. Below
  /// 0 is 0; not finite: ignored.
  double get rampTime => bindings.dsp_signal_selector_get_ramp_time(handle);
  set rampTime(double value) =>
      bindings.dsp_signal_selector_set_ramp_time(handle, value);

  /// Whether a control signal steps rather than chooses: each change of its
  /// whole part opens the next channel, and 0 or less closes. Off by default.
  bool get stepMode => bindings.dsp_signal_selector_get_step_mode(handle) != 0;
  set stepMode(bool value) =>
      bindings.dsp_signal_selector_set_step_mode(handle, value ? 1 : 0);

  /// The gain channel [channel] (from 1) passes with now: 1 open, 0 closed, in
  /// between during a fade; 0 for a channel the selector lacks.
  double gain(int channel) =>
      bindings.dsp_signal_selector_get_gain(handle, channel);
}

/// The generated accessors of [MixMatrix].
base mixin _MixMatrixGenerated on DspProcessor {
  /// The inputs, fixed at construction.
  int get inputs => bindings.dsp_mix_matrix_get_inputs(handle);

  /// The outputs, fixed at construction.
  int get outputs => bindings.dsp_mix_matrix_get_outputs(handle);

  /// Connects [input] to [output] at [defaultGain], ramped over [rampTime].
  void connect(int input, int output) => bindings.dsp_mix_matrix_connect(
    handle,
    checkUnsigned(input, 'input'),
    checkUnsigned(output, 'output'),
  );

  /// Disconnects [input] from [output], ramped over [rampTime].
  void disconnect(int input, int output) => bindings.dsp_mix_matrix_disconnect(
    handle,
    checkUnsigned(input, 'input'),
    checkUnsigned(output, 'output'),
  );

  /// Disconnects every crosspoint, each ramped over [rampTime].
  void clear() => bindings.dsp_mix_matrix_clear(handle);

  /// The time in ms a change ramps over; 10 by default. Below 0 is 0; not
  /// finite: ignored.
  double get rampTime => bindings.dsp_mix_matrix_get_ramp_time(handle);
  set rampTime(double value) =>
      bindings.dsp_mix_matrix_set_ramp_time(handle, value);

  /// The gain [connect] uses, set at construction. Not finite: ignored.
  double get defaultGain => bindings.dsp_mix_matrix_get_default_gain(handle);
  set defaultGain(double value) =>
      bindings.dsp_mix_matrix_set_default_gain(handle, value);

  /// What a new connection disconnects; [MixExclusive.off] by default. Turning
  /// it on leaves the connections already made alone.
  MixExclusive get exclusive =>
      MixExclusive.fromNative(bindings.dsp_mix_matrix_get_exclusive(handle));
  set exclusive(MixExclusive value) =>
      bindings.dsp_mix_matrix_set_exclusive(handle, value.native);

  /// The gain from [input] to [output] now, part way through a ramp while it
  /// moves; 0 for a port the matrix lacks.
  double gain(int input, int output) => bindings.dsp_mix_matrix_get_gain(
    handle,
    checkUnsigned(input, 'input'),
    checkUnsigned(output, 'output'),
  );

  /// The gain from [input] to [output] is heading for, the last one set; 0 for
  /// a port the matrix lacks.
  double target(int input, int output) => bindings.dsp_mix_matrix_get_target(
    handle,
    checkUnsigned(input, 'input'),
    checkUnsigned(output, 'output'),
  );

  /// Whether any crosspoint is ramping.
  bool get isRamping => bindings.dsp_mix_matrix_is_ramping(handle) != 0;
}

/// The generated accessors of [VoiceAllocator].
base mixin _VoiceAllocatorGenerated on DspProcessor {
  /// The voices in the pool, fixed at construction.
  int get capacity => bindings.dsp_voice_allocator_get_capacity(handle);

  /// How many voices notes may go to, voices 0 .. voices - 1, clamped to 1 ..
  /// [capacity]; the capacity by default.
  int get voices => bindings.dsp_voice_allocator_get_voices(handle);
  set voices(int value) =>
      bindings.dsp_voice_allocator_set_voices(handle, value);

  /// Whether a note with no free voice takes the one started longest ago; off
  /// by default.
  bool get steal => bindings.dsp_voice_allocator_get_steal(handle) != 0;
  set steal(bool value) =>
      bindings.dsp_voice_allocator_set_steal(handle, value ? 1 : 0);

  /// Marks [voice] as started now, the newest for stealing, without making it
  /// hold a note.
  void touch(int voice) => bindings.dsp_voice_allocator_touch(handle, voice);

  /// Releases the voice holding [pitch] (the oldest of them) and returns it, or
  /// [noVoice] when none does.
  int noteOff(int pitch) =>
      bindings.dsp_voice_allocator_note_off(handle, pitch);

  /// Frees [voice], whatever it holds.
  void release(int voice) =>
      bindings.dsp_voice_allocator_release(handle, voice);

  /// The pitch [voice] holds, or -1 when it holds none.
  int pitch(int voice) => bindings.dsp_voice_allocator_get_pitch(handle, voice);

  /// How many voices hold a note.
  int get held => bindings.dsp_voice_allocator_get_held(handle);

  /// Every voice free and unstarted, as on a new pool; [voices] and [steal]
  /// stay.
  void reset() => bindings.dsp_voice_allocator_reset(handle);
}
