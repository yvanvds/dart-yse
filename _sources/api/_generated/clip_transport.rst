ClipTransport
=============

.. code-block:: dart

   class ClipTransport implements Finalizable

Engine-driven MIDI clip playback (issue #21).

A clip loops a flat, beat-timed [ClipEvent] list against a bound
[DomainClock], dispatched from the audio thread. Because the engine owns
*when* every event fires, playback does not jitter under UI-isolate load
the way a timer-driven `noteOn`/`noteOff` over FFI does.

Wire a clip to one or more sinks — external MIDI-out ports via
[connectMidiOut] (and the [ClipTransport.new] `midiOut` shortcut). Route
the playback with [setEvents] (replaceable while playing; the engine swaps
the list at the next audio-block boundary and still delivers note-offs for
notes sounding across the swap), then [play] / [stop].

Threading (CLAUDE.md): construct and drive this from the [System] isolate.
The audio thread performs the actual dispatch; MIDI sends run on a
dedicated sender thread, so the audio callback never touches the device.

Route a clip to an internal [Synth] instead of (or alongside) external
MIDI-out ports via [connectSynth] — the clip drives the synth's
`noteOn` / `noteOff` from the audio thread.

Constructors
------------

.. code-block:: dart

   factory ClipTransport(DomainClock clock, {MidiOut? midiOut})

Create a clip bound to [clock], optionally connecting [midiOut] as a
sink in one step.

Throws [YseException] if the native clip cannot be created or if no live
clock owns `clock.name`.

Properties
----------

.. code-block:: dart

   bool get isPlaying

Whether the clip is currently playing.

Methods
-------

.. code-block:: dart

   void bind(DomainClock clock)

Bind (or re-bind) the clip to a live domain [clock] by name.

Binding shares the clock's lifetime, so the clip and its clock may be
disposed in either order: disposing the bound clock first stops it
advancing, and the clip simply stops firing.

Throws [YseException] if no live clock owns `clock.name` — which also
unbinds the clip from any clock it was bound to.

.. code-block:: dart

   void connectMidiOut(MidiOut out)

Route this clip's playback to an external MIDI output port. [out] must
already have opened a port. May be called for several ports.

The clip holds a Dart reference to [out] until [disconnectMidiOut] or
[dispose], so garbage collection never frees the port under it.

.. code-block:: dart

   void disconnectMidiOut(MidiOut out)

Stop routing this clip to [out]. Notes this clip started on [out] are
released (since libYSE 3.4).

.. code-block:: dart

   void connectSynth(Synth synth)

Route this clip's playback to an internal [synth]. The engine drives the
synth's note events from the audio thread. [synth] must outlive the clip
(or be disconnected first). May be called for several synths.

The clip holds a Dart reference to [synth] until [disconnectSynth] or
[dispose], so garbage collection never frees the synth under it; don't
`.dispose()` the synth while it is connected.

.. code-block:: dart

   void disconnectSynth(Synth synth)

Stop routing this clip to [synth]. Notes this clip started on [synth]
are released, and when this returns no engine thread still uses
[synth], so it may be disposed right after (since libYSE 3.4).

.. code-block:: dart

   void setEvents(List<ClipEvent> events, {required double loopBeats})

Replace the note-event list and set the loop length in one call.

The swap is safe while [isPlaying]: the engine applies the new list at
the next audio-block boundary and still delivers note-offs for notes
sounding across the swap. [loopBeats] is the loop length in beats; a
value `<= 0` disables looping (the events fire once). Passing an empty
[events] list clears the clip.

.. code-block:: dart

   void play()

Start now, in step with the bound clock: event times count from the
clock's beat 0. Cancels a pending [playAt].

.. code-block:: dart

   void playAt(double beat)

Start when the bound clock reaches [beat], with the clip's beat 0 at
[beat].

Event times and loop passes count from [beat], and an event at
`startBeat` 0 plays. If [beat] has already passed, the clip starts at
once, in phase with that origin, without the events it missed. A clip
that is already playing plays on until [beat], releases its notes and
starts over there. A new call replaces the pending beat; [play] and
[stop] cancel it, and so does [cancelPlayAt].

[isPlaying] turns true when the start happens, not on this call.

Throws [ArgumentError] when [beat] is not finite (the engine would
ignore it silently).

.. code-block:: dart

   void cancelPlayAt()

Drop a pending [playAt]. No effect once the start has happened.

.. code-block:: dart

   void stopAt(double beat)

Stop when the bound clock reaches [beat].

No note starts at or after [beat], and notes still sounding are
released there, exactly as [stop] releases them. If [beat] has already
passed, the clip stops at once. A pending [playAt] on the same or a
later beat stays, so `stopAt(8)` + `playAt(8)` restarts the clip on
beat 8. When one clip stops and another starts on the same beat, the
first clip's note-offs reach a shared [Synth] or [MidiOut] before the
second clip's note-ons. A new call replaces the pending beat; [stop]
cancels it, and so does [cancelStopAt].

[isPlaying] turns false when the stop happens, not on this call.

Throws [ArgumentError] when [beat] is not finite (the engine would
ignore it silently).

.. code-block:: dart

   void cancelStopAt()

Drop a pending [stopAt]. No effect once the stop has happened.

.. code-block:: dart

   void stop()

Stop playback now. Cancels a pending [playAt] and [stopAt].

On stop the engine flushes note-offs for exactly the notes this transport
still has sounding — its own `(channel, pitch)` pairs — to every connected
sink (synths and MIDI-out ports). This is the per-transport equivalent of
the note-off delivery [setEvents] guarantees across a swap: no note this
transport started is left hanging.

The release is scoped to this transport — it is *not* a global
all-notes-off. On a [MidiOut] shared with other concurrent clips, stopping
one clip never silences notes the others started, even when they share a
MIDI channel. A consumer routing several clips through one port therefore
does not need its own `allNotesOff` safety net on stop.

.. code-block:: dart

   void dispose()

Destroy the underlying native clip and detach the finalizer.

Releases every note the clip still has sounding, exactly as [stop] does,
so disposing a playing clip leaves no hanging notes on its sinks. Safe
in any order relative to the bound [DomainClock], and a clip handle
stays valid across `System.close()` — it may be disposed after the
engine closes.

