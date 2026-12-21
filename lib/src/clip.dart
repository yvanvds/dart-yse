import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'exception.dart';
import 'ffi_helpers.dart';
import 'library.dart';
import 'midi.dart';
import 'synth.dart';
import 'system.dart';

/// One timed note event on a [ClipTransport].
///
/// Positioned in beats on the clip's bound [DomainClock]. The engine fires
/// the note-on at [startBeat] and the matching note-off [durationBeats]
/// later, all from the audio thread — the Dart side never dispatches a note.
class ClipEvent {
  /// Beat within the loop at which the note starts (`>= 0`).
  final double startBeat;

  /// Note length in beats.
  final double durationBeats;

  /// MIDI channel in the musical layer's 1-based numbering, `1..16` — the
  /// same base as [Synth]. A [MidiOut] sink receives it on the wire as
  /// `channel - 1`, so this is not the 0-based channel `MidiOut.noteOn` takes.
  final int channel;

  /// MIDI note number, `0..127`.
  final int pitch;

  /// Velocity, normalized to `[0, 1]`.
  final double velocity;

  /// Optional per-note pitch bend in `[-1, 1]` for microtonal voicing;
  /// `0` (the default) applies no bend.
  final double pitchBend;

  /// Construct a note event. [velocity] defaults to full, [pitchBend] to none.
  const ClipEvent({
    required this.startBeat,
    required this.durationBeats,
    required this.channel,
    required this.pitch,
    this.velocity = 1.0,
    this.pitchBend = 0.0,
  });
}

/// Engine-driven MIDI clip playback (issue #21).
///
/// A clip loops a flat, beat-timed [ClipEvent] list against a bound
/// [DomainClock], dispatched from the audio thread. Because the engine owns
/// *when* every event fires, playback does not jitter under UI-isolate load
/// the way a timer-driven `noteOn`/`noteOff` over FFI does.
///
/// Wire a clip to one or more sinks — external MIDI-out ports via
/// [connectMidiOut] (and the [ClipTransport.new] `midiOut` shortcut). Route
/// the playback with [setEvents] (replaceable while playing; the engine swaps
/// the list at the next audio-block boundary and still delivers note-offs for
/// notes sounding across the swap), then [play] / [stop].
///
/// Threading (CLAUDE.md): construct and drive this from the [System] isolate.
/// The audio thread performs the actual dispatch; MIDI sends run on a
/// dedicated sender thread, so the audio callback never touches the device.
///
/// Route a clip to an internal [Synth] instead of (or alongside) external
/// MIDI-out ports via [connectSynth] — the clip drives the synth's
/// `noteOn` / `noteOff` from the audio thread.
class ClipTransport implements Finalizable {
  static final _finalizer = NativeFinalizer(
    bindings.addresses.clip_destroy.cast(),
  );

  final YseBindings _b;
  Pointer<YseClip> _handle;

  /// The connected sinks ([Synth]s and [MidiOut]s) the engine borrows, held
  /// until they are disconnected or this clip's native destroy has run, so
  /// garbage collection never frees a sink under a live clip (#84).
  late final Borrows _sinks = Borrows(this);

  ClipTransport._(this._b, this._handle) {
    _finalizer.attach(this, _handle.cast(), detach: this);
  }

  /// Create a clip bound to [clock], optionally connecting [midiOut] as a
  /// sink in one step.
  ///
  /// Throws [YseException] if the native clip cannot be created or if no live
  /// clock owns `clock.name`.
  factory ClipTransport(DomainClock clock, {MidiOut? midiOut}) {
    final b = bindings;
    final h = b.clip_create();
    if (h.address == 0) {
      throw YseException('yse_clip_create returned null');
    }
    final clip = ClipTransport._(b, h);
    try {
      clip.bind(clock);
      if (midiOut != null) clip.connectMidiOut(midiOut);
      return clip;
    } catch (_) {
      clip.dispose();
      rethrow;
    }
  }

  /// Bind (or re-bind) the clip to a live domain [clock] by name.
  ///
  /// Binding shares the clock's lifetime, so the clip and its clock may be
  /// disposed in either order: disposing the bound clock first stops it
  /// advancing, and the clip simply stops firing.
  ///
  /// Throws [YseException] if no live clock owns `clock.name` — which also
  /// unbinds the clip from any clock it was bound to.
  void bind(DomainClock clock) {
    final status = using((arena) {
      final cname = clock.name.toNativeUtf8(allocator: arena);
      return _b.clip_bind(_handle, cname.cast());
    });
    checkStatus(status, _b);
  }

  /// Route this clip's playback to an external MIDI output port. [out] must
  /// already have opened a port. May be called for several ports.
  ///
  /// The clip holds a Dart reference to [out] until [disconnectMidiOut] or
  /// [dispose], so garbage collection never frees the port under it.
  void connectMidiOut(MidiOut out) {
    _b.clip_connect_midi_out(_handle, out.handle);
    _sinks.add(out);
  }

  /// Stop routing this clip to [out]. Notes this clip started on [out] are
  /// released (since libYSE 3.4).
  void disconnectMidiOut(MidiOut out) {
    _b.clip_disconnect_midi_out(_handle, out.handle);
    _sinks.remove(out);
  }

  /// Route this clip's playback to an internal [synth]. The engine drives the
  /// synth's note events from the audio thread. [synth] must outlive the clip
  /// (or be disconnected first). May be called for several synths.
  ///
  /// The clip holds a Dart reference to [synth] until [disconnectSynth] or
  /// [dispose], so garbage collection never frees the synth under it; don't
  /// `.dispose()` the synth while it is connected.
  void connectSynth(Synth synth) {
    _b.clip_connect_synth(_handle, synth.handle);
    _sinks.add(synth);
  }

  /// Stop routing this clip to [synth]. Notes this clip started on [synth]
  /// are released, and when this returns no engine thread still uses
  /// [synth], so it may be disposed right after (since libYSE 3.4).
  void disconnectSynth(Synth synth) {
    _b.clip_disconnect_synth(_handle, synth.handle);
    _sinks.remove(synth);
  }

  /// Replace the note-event list and set the loop length in one call.
  ///
  /// The swap is safe while [isPlaying]: the engine applies the new list at
  /// the next audio-block boundary and still delivers note-offs for notes
  /// sounding across the swap. [loopBeats] is the loop length in beats; a
  /// value `<= 0` disables looping (the events fire once). Passing an empty
  /// [events] list clears the clip.
  void setEvents(List<ClipEvent> events, {required double loopBeats}) {
    using((arena) {
      final n = events.length;
      if (n == 0) {
        _b.clip_set_events(_handle, nullptr, 0);
      } else {
        final buf = arena<YseClipEvent>(n);
        for (var i = 0; i < n; i++) {
          final e = events[i];
          final slot = buf[i];
          slot.start_beat = e.startBeat;
          slot.duration_beats = e.durationBeats;
          slot.channel = e.channel;
          slot.pitch = e.pitch;
          slot.velocity = e.velocity;
          slot.pitch_bend = e.pitchBend;
        }
        _b.clip_set_events(_handle, buf, n);
      }
    });
    _b.clip_set_loop_length(_handle, loopBeats);
  }

  /// Start now, in step with the bound clock: event times count from the
  /// clock's beat 0. Cancels a pending [playAt].
  void play() => _b.clip_play(_handle);

  /// Start when the bound clock reaches [beat], with the clip's beat 0 at
  /// [beat].
  ///
  /// Event times and loop passes count from [beat], and an event at
  /// `startBeat` 0 plays. If [beat] has already passed, the clip starts at
  /// once, in phase with that origin, without the events it missed. A clip
  /// that is already playing plays on until [beat], releases its notes and
  /// starts over there. A new call replaces the pending beat; [play] and
  /// [stop] cancel it, and so does [cancelPlayAt].
  ///
  /// [isPlaying] turns true when the start happens, not on this call.
  ///
  /// Throws [ArgumentError] when [beat] is not finite (the engine would
  /// ignore it silently).
  void playAt(double beat) {
    _checkBeat(beat);
    _b.clip_play_at(_handle, beat);
  }

  /// Drop a pending [playAt]. No effect once the start has happened.
  void cancelPlayAt() => _b.clip_cancel_play_at(_handle);

  /// Stop when the bound clock reaches [beat].
  ///
  /// No note starts at or after [beat], and notes still sounding are
  /// released there, exactly as [stop] releases them. If [beat] has already
  /// passed, the clip stops at once. A pending [playAt] on the same or a
  /// later beat stays, so `stopAt(8)` + `playAt(8)` restarts the clip on
  /// beat 8. When one clip stops and another starts on the same beat, the
  /// first clip's note-offs reach a shared [Synth] or [MidiOut] before the
  /// second clip's note-ons. A new call replaces the pending beat; [stop]
  /// cancels it, and so does [cancelStopAt].
  ///
  /// [isPlaying] turns false when the stop happens, not on this call.
  ///
  /// Throws [ArgumentError] when [beat] is not finite (the engine would
  /// ignore it silently).
  void stopAt(double beat) {
    _checkBeat(beat);
    _b.clip_stop_at(_handle, beat);
  }

  /// Drop a pending [stopAt]. No effect once the stop has happened.
  void cancelStopAt() => _b.clip_cancel_stop_at(_handle);

  static void _checkBeat(double beat) {
    if (!beat.isFinite) {
      throw ArgumentError.value(beat, 'beat', 'must be finite');
    }
  }

  /// Stop playback now. Cancels a pending [playAt] and [stopAt].
  ///
  /// On stop the engine flushes note-offs for exactly the notes this transport
  /// still has sounding — its own `(channel, pitch)` pairs — to every connected
  /// sink (synths and MIDI-out ports). This is the per-transport equivalent of
  /// the note-off delivery [setEvents] guarantees across a swap: no note this
  /// transport started is left hanging.
  ///
  /// The release is scoped to this transport — it is *not* a global
  /// all-notes-off. On a [MidiOut] shared with other concurrent clips, stopping
  /// one clip never silences notes the others started, even when they share a
  /// MIDI channel. A consumer routing several clips through one port therefore
  /// does not need its own `allNotesOff` safety net on stop.
  void stop() => _b.clip_stop(_handle);

  /// Whether the clip is currently playing.
  bool get isPlaying => _b.clip_is_playing(_handle) != 0;

  /// Destroy the underlying native clip and detach the finalizer.
  ///
  /// Releases every note the clip still has sounding, exactly as [stop] does,
  /// so disposing a playing clip leaves no hanging notes on its sinks. Safe
  /// in any order relative to the bound [DomainClock], and a clip handle
  /// stays valid across `System.close()` — it may be disposed after the
  /// engine closes.
  void dispose() {
    if (_handle.address == 0) return;
    _finalizer.detach(this);
    _b.clip_destroy(_handle);
    _handle = nullptr;
    _sinks.release();
  }
}
