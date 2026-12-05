import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'channel.dart';
import 'dsp_buffer.dart';
import 'dsp_object.dart';
import 'exception.dart';
import 'ffi_helpers.dart';
import 'library.dart';
import 'patcher.dart';
import 'pos.dart';
import 'synth.dart';
import 'system.dart' show System;

/// A playable instance of an audio source.
///
/// Construct one sound per voice in the scene. The source can be a file on
/// disk (wav / ogg / flac and other formats depending on the platform);
/// buffer-backed and DSP-source variants ship in later milestones.
class Sound implements Finalizable {
  static final _finalizer = NativeFinalizer(
    bindings.addresses.sound_destroy.cast(),
  );

  final YseBindings _b;
  Pointer<YseSound> _handle;

  /// What the engine borrows from this sound: the source it reads while the
  /// sound plays ([DspBuffer], [DspMultiBuffer], [Patcher] or [Synth]) under
  /// [_source], and the effect chain head assigned through [dsp] under
  /// [_dsp]. Held until after the native sound is destroyed, so garbage
  /// collection never frees either under a live sound, not even when the
  /// sound becomes unreachable at the same time (#65, #80, #84), and then
  /// parked until the engine has stopped reading them (#130, see [dispose]).
  late final Borrows _borrows = Borrows(this, settle: true);
  static const _source = #source;
  static const _dsp = #dsp;

  Sound._(this._b, this._handle) {
    _finalizer.attach(this, _handle.cast(), detach: this);
  }

  /// Construct a sound backed by an audio file.
  ///
  /// [filename] is an absolute path or a path relative to the working
  /// directory, on every platform (up to libYSE 3.1 Windows looked it up
  /// next to the executable instead). [channel] routes the sound through
  /// that mixer node; pass `null` to use the master mix. [streaming]
  /// streams the audio from disk instead of loading it into memory — use
  /// for large one-off assets, avoid for sounds played repeatedly.
  ///
  /// Throws [YseException] if the file cannot be loaded.
  factory Sound.fromFile(
    String filename, {
    Channel? channel,
    bool loop = false,
    double volume = 1.0,
    bool streaming = false,
  }) {
    final b = bindings;
    final h = b.sound_create();
    if (h.address == 0) {
      throw YseException('yse_sound_create returned null');
    }
    final s = Sound._(b, h);
    try {
      using((arena) {
        final pathPtr = filename.toNativeUtf8(allocator: arena);
        final chHandle = channel?.handle ?? nullptr;
        checkStatus(
          b.sound_load_file(
            h,
            pathPtr.cast(),
            chHandle,
            loop ? 1 : 0,
            volume,
            streaming ? 1 : 0,
          ),
          b,
        );
      });
      return s;
    } catch (_) {
      s.dispose();
      rethrow;
    }
  }

  /// Construct a sound driven by a [Patcher] graph.
  ///
  /// **Lifetime contract:** [patcher] must outlive this sound — the engine
  /// renders its `~dac` output on every audio callback. The sound holds a
  /// Dart reference to it, so garbage collection never frees the patcher
  /// under a live sound, nor in the few update ticks the engine still
  /// renders it after [dispose]; don't `.dispose()` the patcher before
  /// disposing the sound (the engine keeps rendering the graph it already
  /// took over, but every control call — [Patcher.passBang],
  /// [Patcher.messages], edits — is gone with the handle).
  ///
  /// Each `~dac` inlet feeds one of the patcher's `mainOutputs` channels:
  /// a bare `~dac` one inlet per channel, `~dac 3 4` channels 3 and 4
  /// (counted from 1). Since libYSE 3.2, `stop` or 0 sent to any `~dac` /
  /// `~adc` turns the patcher's audio off (the sound renders silence while
  /// messages and timers keep running) and `start` or a non-zero number
  /// turns it back on.
  ///
  /// Throws [YseException] if the sound cannot be created, or if [patcher]
  /// is already driving another sound.
  factory Sound.fromPatcher(
    Patcher patcher, {
    Channel? channel,
    double volume = 1.0,
  }) {
    final b = bindings;
    final h = b.sound_create();
    if (h.address == 0) {
      throw YseException('yse_sound_create returned null');
    }
    final s = Sound._(b, h);
    try {
      final chHandle = channel?.handle ?? nullptr;
      checkStatus(b.sound_load_patcher(h, patcher.handle, chHandle, volume), b);
      s._borrows[_source] = patcher;
      return s;
    } catch (_) {
      s.dispose();
      rethrow;
    }
  }

  /// Construct a sound backed by an in-memory [DspBuffer].
  ///
  /// **Lifetime contract:** [buffer] must outlive this sound — the audio
  /// thread reads from it on every callback, without a copy. Don't
  /// `.dispose()` the buffer before disposing the sound. Disposing it right
  /// after the sound is safe: the engine still reads the buffer for a few
  /// update ticks after [dispose], so the buffer's native storage is freed
  /// only once the engine has let go (see [dispose]). The sound holds a
  /// Dart reference to the buffer for that whole time, so garbage
  /// collection never frees it early either.
  factory Sound.fromBuffer(
    DspBuffer buffer, {
    Channel? channel,
    bool loop = false,
    double volume = 1.0,
  }) {
    final b = bindings;
    final h = b.sound_create();
    if (h.address == 0) {
      throw YseException('yse_sound_create returned null');
    }
    final s = Sound._(b, h);
    try {
      final chHandle = channel?.handle ?? nullptr;
      checkStatus(
        b.sound_load_buffer(h, buffer.handle, chHandle, loop ? 1 : 0, volume),
        b,
      );
      s._borrows[_source] = buffer;
      return s;
    } catch (_) {
      s.dispose();
      rethrow;
    }
  }

  /// Construct a sound backed by an in-memory [DspMultiBuffer] — a stereo
  /// or surround source with one buffer per channel.
  ///
  /// The sound plays the length of the shortest channel. Set [spread] to
  /// fan the source channels out around the sound's position (at 1, a
  /// stereo source straight ahead plays channel 0 left and channel 1
  /// right); at the default spread of 0 every channel pans to the same
  /// point. [channel] routes it through that mixer node; pass `null` for
  /// the master mix.
  ///
  /// **Lifetime contract:** [buffer] must outlive this sound — the audio
  /// thread reads from it on every callback, without a copy. Don't
  /// `.dispose()` it before disposing the sound. Disposing it right after
  /// the sound is safe: its native storage is freed only once the engine has
  /// stopped reading it, a few update ticks after [dispose]. The sound holds
  /// a Dart reference to it for that whole time, so garbage collection never
  /// frees it early either.
  ///
  /// Throws [YseException] if the sound cannot be created or loaded (for
  /// example from a disposed [buffer]).
  factory Sound.fromMultiBuffer(
    DspMultiBuffer buffer, {
    Channel? channel,
    bool loop = false,
    double volume = 1.0,
  }) {
    final b = bindings;
    final h = b.sound_create();
    if (h.address == 0) {
      throw YseException('yse_sound_create returned null');
    }
    final s = Sound._(b, h);
    try {
      final chHandle = channel?.handle ?? nullptr;
      checkStatus(
        b.sound_load_multi_buffer(
          h,
          buffer.handle,
          chHandle,
          loop ? 1 : 0,
          volume,
        ),
        b,
      );
      s._borrows[_source] = buffer;
      return s;
    } catch (_) {
      s.dispose();
      rethrow;
    }
  }

  /// Construct a positioned sound that renders a [Synth]'s voice pool.
  ///
  /// Mirrors the engine's `YSE::sound::create(synth&, channel*, volume)`: the
  /// sound supplies the single 3D position, [channel] routing and master
  /// play/stop intent for every voice. Build the synth's voices (with its
  /// `add*Voices` methods) before constructing this sound: attaching seals
  /// the voice pool, and the engine starts cloning it only now.
  ///
  /// **Lifetime contract:** [synth] must outlive this sound — the audio thread
  /// renders its voices on every callback. The sound holds a Dart reference to
  /// it, so garbage collection never frees the synth under a live sound, nor
  /// in the few update ticks the engine still renders it after [dispose];
  /// don't `.dispose()` the synth before disposing the sound. Pass `null` for
  /// [channel] to route through the master mix.
  ///
  /// Throws [YseException] if the sound cannot be created.
  factory Sound.fromSynth(
    Synth synth, {
    Channel? channel,
    double volume = 1.0,
  }) {
    final b = bindings;
    final h = b.sound_create();
    if (h.address == 0) {
      throw YseException('yse_sound_create returned null');
    }
    final s = Sound._(b, h);
    try {
      final chHandle = channel?.handle ?? nullptr;
      checkStatus(synth.attachToSound(h, chHandle, volume), b);
      s._borrows[_source] = synth;
      return s;
    } catch (_) {
      s.dispose();
      rethrow;
    }
  }

  /// Whether this sound has a live native implementation.
  bool get isValid => _b.sound_is_valid(_handle) != 0;

  /// Whether the asynchronous file load has finished.
  ///
  /// Calling [play] on a not-yet-ready sound is safe — the start is queued.
  bool get isReady => _b.sound_is_ready(_handle) != 0;

  /// Whether the sound is streamed from disk (vs loaded into memory).
  bool get isStreaming => _b.sound_is_streaming(_handle) != 0;

  // ─── transport ────────────────────────────────────────────────────────────

  /// Start playback.
  void play() => _b.sound_play(_handle);

  /// Pause playback. [play] resumes from the current position.
  void pause() => _b.sound_pause(_handle);

  /// Stop playback and rewind to the start of the source.
  void stop() => _b.sound_stop(_handle);

  /// Cycle playing → paused → playing, or stopped → playing.
  void toggle() => _b.sound_toggle(_handle);

  /// Restart from the beginning regardless of current position.
  void restart() => _b.sound_restart(_handle);

  /// Whether the sound is currently playing.
  bool get isPlaying => _b.sound_is_playing(_handle) != 0;

  /// Whether the sound is currently paused.
  bool get isPaused => _b.sound_is_paused(_handle) != 0;

  /// Whether the sound is currently stopped.
  bool get isStopped => _b.sound_is_stopped(_handle) != 0;

  // ─── 3D + mixing ──────────────────────────────────────────────────────────

  /// Position of this sound in the virtual scene.
  Pos get position => Pos.fromNative(_b.sound_get_pos(_handle));
  set position(Pos value) => using((arena) {
    _b.sound_set_pos(_handle, value.toNative(arena));
  });

  /// Volume in the range [0.0, 1.0].
  double get volume => _b.sound_get_volume(_handle);
  set volume(double value) => _b.sound_set_volume(_handle, value, 0);

  /// Fade to [target] over [fade] milliseconds.
  void fadeTo(double target, {required Duration fade}) =>
      _b.sound_set_volume(_handle, target, fade.inMilliseconds);

  /// Playback speed. 2.0 is one octave up, 0.5 is one octave down.
  /// Negative plays backwards (not supported for streaming sounds).
  double get speed => _b.sound_get_speed(_handle);
  set speed(double value) => _b.sound_set_speed(_handle, value);

  /// Audible radius — beyond this distance the sound fades out.
  double get size => _b.sound_get_size(_handle);
  set size(double value) => _b.sound_set_size(_handle, value);

  /// Channel spread for multichannel sounds (no-op for mono).
  double get spread => _b.sound_get_spread(_handle);
  set spread(double value) => _b.sound_set_spread(_handle, value);

  /// Whether the sound loops continuously.
  bool get looping => _b.sound_get_looping(_handle) != 0;
  set looping(bool value) => _b.sound_set_looping(_handle, value ? 1 : 0);

  /// Whether the sound is positioned relative to the listener.
  bool get relative => _b.sound_get_relative(_handle) != 0;
  set relative(bool value) => _b.sound_set_relative(_handle, value ? 1 : 0);

  /// Whether doppler shift is enabled for this sound.
  bool get doppler => _b.sound_get_doppler(_handle) != 0;
  set doppler(bool value) => _b.sound_set_doppler(_handle, value ? 1 : 0);

  /// Shorthand for relative + listener-origin position + no doppler.
  bool get pan2D => _b.sound_get_pan2d(_handle) != 0;
  set pan2D(bool value) => _b.sound_set_pan2d(_handle, value ? 1 : 0);

  /// Whether occlusion is active for this sound.
  ///
  /// An occlusion-enabled sound is ducked by the value the
  /// [System.occlusion] callback returns for it on every
  /// [System.update] (`gain *= 1 - occlusion`). With no callback installed
  /// the sound keeps the last value it received (0 initially).
  bool get occlusion => _b.sound_get_occlusion(_handle) != 0;
  set occlusion(bool value) => _b.sound_set_occlusion(_handle, value ? 1 : 0);

  /// Fade out over [time], then stop.
  void fadeAndStop(Duration time) =>
      _b.sound_fade_and_stop(_handle, time.inMilliseconds);

  // ─── playhead ─────────────────────────────────────────────────────────────

  /// Playhead position in samples.
  double get time => _b.sound_get_time(_handle);
  set time(double samples) => _b.sound_set_time(_handle, samples);

  /// Length of the source in samples.
  int get length => _b.sound_length(_handle);

  /// Move this sound to a different channel.
  void moveTo(Channel target) => _b.sound_move_to(_handle, target.handle);

  /// Attach a DSP effect chain to this sound.
  ///
  /// Pass `null` to clear. The engine holds a borrowed reference to [dsp]
  /// for as long as the sound is live, and keeps running it for a few
  /// update ticks after [dispose] (see there). The sound holds a Dart
  /// reference to the assigned head for that whole time, and each effect
  /// holds the one [DspObject.link]ed after it, so garbage collection never
  /// frees any part of the chain while the engine can still run it (#80,
  /// #84, #130).
  set dsp(DspObject? dsp) {
    _b.sound_set_dsp(_handle, dsp?.handle ?? nullptr);
    _borrows[_dsp] = dsp;
  }

  String? _busName;

  /// The name this sound answers to on the global bus, or `null` when it is
  /// anonymous (the default).
  ///
  /// Once named `foo`, the engine subscribes the sound to:
  ///
  /// * `sound.foo.volume` — a `BusFloat` (or `BusInt`), as [volume];
  /// * `sound.foo.speed` — a `BusFloat` (or `BusInt`), as [speed];
  /// * `sound.foo.position` — a `BusList` of three floats `[x, y, z]`, as
  ///   [position].
  ///
  /// so a `Bus.publish` (or a script's `yse.send`, or a patcher `.s`) drives
  /// it with no host round-trip. Values that arrive before the sound's load
  /// has succeeded are dropped.
  ///
  /// Setting `null` or `''` clears the name and its subscriptions; renaming
  /// re-subscribes. Names are unique per sound — a duplicate is rejected and
  /// logged by the engine, with no error here (this getter still reports the
  /// requested name). Only effective while the engine is between init and
  /// close. There is no native getter: this returns the last value set
  /// through this wrapper, matching `Synth.busName`.
  String? get busName => _busName;
  set busName(String? name) {
    using((arena) {
      _b.sound_set_name(
        _handle,
        name == null || name.isEmpty
            ? nullptr
            : name.toNativeUtf8(allocator: arena).cast(),
      );
    });
    _busName = name == null || name.isEmpty ? null : name;
  }

  /// Destroy the underlying native sound and detach the finalizer.
  ///
  /// Idempotent. After [dispose] the sound is unusable.
  ///
  /// The engine does not let go of the sound at once: it renders it once
  /// more before the next [System.update] is processed and once more (the
  /// fade-out) after it, reading its source and effect chain each time
  /// (upstream yvanvds/yse-soundengine#1337). So what the sound borrowed —
  /// its [DspBuffer], [DspMultiBuffer], [Patcher] or [Synth] source and its
  /// [dsp] chain — stays held until three further [System.update] calls
  /// have each been followed by a render (a device callback, or
  /// [System.renderOffline]), or until [System.close]. A `dispose()` of a
  /// [DspBuffer] or [DspMultiBuffer] in that window frees its native storage
  /// only at that point, so disposing the sound and then its buffer is safe.
  /// The same holds when a sound is garbage collected instead of disposed.
  void dispose() {
    if (_handle.address == 0) return;
    _finalizer.detach(this);
    _b.sound_destroy(_handle);
    _handle = nullptr;
    _borrows.release();
  }
}
