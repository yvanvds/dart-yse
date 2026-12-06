Sound
=====

.. code-block:: dart

   class Sound implements Finalizable

A playable instance of an audio source.

Construct one sound per voice in the scene. The source can be a file on
disk (wav / ogg / flac and other formats depending on the platform);
buffer-backed and DSP-source variants ship in later milestones.

Constructors
------------

.. code-block:: dart

   factory Sound.fromFile(String filename, {Channel? channel, bool loop = false, double volume = 1.0, bool streaming = false})

Construct a sound backed by an audio file.

[filename] is an absolute path or a path relative to the working
directory, on every platform (up to libYSE 3.1 Windows looked it up
next to the executable instead). [channel] routes the sound through
that mixer node; pass `null` to use the master mix. [streaming]
streams the audio from disk instead of loading it into memory — use
for large one-off assets, avoid for sounds played repeatedly.

Throws [YseException] if the file cannot be loaded.

.. code-block:: dart

   factory Sound.fromPatcher(Patcher patcher, {Channel? channel, double volume = 1.0})

Construct a sound driven by a [Patcher] graph.

**Lifetime contract:** [patcher] must outlive this sound — the engine
renders its `~dac` output on every audio callback. The sound holds a
Dart reference to it, so garbage collection never frees the patcher
under a live sound; don't `.dispose()` the patcher before disposing the
sound (the engine keeps rendering the graph it already took over, but
every control call — [Patcher.passBang], [Patcher.messages], edits —
is gone with the handle).

Each `~dac` inlet feeds one of the patcher's `mainOutputs` channels:
a bare `~dac` one inlet per channel, `~dac 3 4` channels 3 and 4
(counted from 1). Since libYSE 3.2, `stop` or 0 sent to any `~dac` /
`~adc` turns the patcher's audio off (the sound renders silence while
messages and timers keep running) and `start` or a non-zero number
turns it back on.

Throws [YseException] if the sound cannot be created, or if [patcher]
is already driving another sound.

.. code-block:: dart

   factory Sound.fromBuffer(DspBuffer buffer, {Channel? channel, bool loop = false, double volume = 1.0})

Construct a sound backed by an in-memory [DspBuffer].

**Lifetime contract:** [buffer] must outlive this sound — the audio
thread reads from it on every callback, without a copy. The sound holds
a Dart reference to it, so garbage collection never frees the buffer
under a live sound; don't `.dispose()` the buffer before disposing the
sound. Right after is safe: the engine stops reading the buffer once
[dispose] returns.

.. code-block:: dart

   factory Sound.fromMultiBuffer(DspMultiBuffer buffer, {Channel? channel, bool loop = false, double volume = 1.0})

Construct a sound backed by an in-memory [DspMultiBuffer] — a stereo
or surround source with one buffer per channel.

The sound plays the length of the shortest channel. Set [spread] to
fan the source channels out around the sound's position (at 1, a
stereo source straight ahead plays channel 0 left and channel 1
right); at the default spread of 0 every channel pans to the same
point. [channel] routes it through that mixer node; pass `null` for
the master mix.

**Lifetime contract:** [buffer] must outlive this sound — the audio
thread reads from it on every callback, without a copy. The sound holds
a Dart reference to it, so garbage collection never frees it under a
live sound; don't `.dispose()` it before disposing the sound. Right
after is safe: the engine stops reading it once [dispose] returns.

Throws [YseException] if the sound cannot be created or loaded (for
example from a disposed [buffer]).

.. code-block:: dart

   factory Sound.fromSynth(Synth synth, {Channel? channel, double volume = 1.0})

Construct a positioned sound that renders a [Synth]'s voice pool.

Mirrors the engine's `YSE::sound::create(synth&, channel*, volume)`: the
sound supplies the single 3D position, [channel] routing and master
play/stop intent for every voice. Build the synth's voices (with its
`add*Voices` methods) before constructing this sound: attaching seals
the voice pool, and the engine starts cloning it only now.

**Lifetime contract:** [synth] must outlive this sound — the audio thread
renders its voices on every callback. The sound holds a Dart reference to
it, so garbage collection never frees the synth under a live sound;
don't `.dispose()` the synth before disposing the sound. Pass `null` for
[channel] to route through the master mix.

Throws [YseException] if the sound cannot be created.

Properties
----------

.. code-block:: dart

   bool get isValid

Whether this sound has a live native implementation.

.. code-block:: dart

   bool get isReady

Whether the asynchronous file load has finished.

Calling [play] on a not-yet-ready sound is safe — the start is queued.

.. code-block:: dart

   bool get isStreaming

Whether the sound is streamed from disk (vs loaded into memory).

.. code-block:: dart

   bool get isPlaying

Whether the sound is currently playing.

.. code-block:: dart

   bool get isPaused

Whether the sound is currently paused.

.. code-block:: dart

   bool get isStopped

Whether the sound is currently stopped.

.. code-block:: dart

   Pos get position

.. code-block:: dart

   set position(Pos value)

Position of this sound in the virtual scene.

.. code-block:: dart

   double get volume

.. code-block:: dart

   set volume(double value)

Volume in the range [0.0, 1.0].

.. code-block:: dart

   double get speed

.. code-block:: dart

   set speed(double value)

Playback speed. 2.0 is one octave up, 0.5 is one octave down.
Negative plays backwards (not supported for streaming sounds).

.. code-block:: dart

   double get size

.. code-block:: dart

   set size(double value)

Audible radius — beyond this distance the sound fades out.

.. code-block:: dart

   double get spread

.. code-block:: dart

   set spread(double value)

Channel spread for multichannel sounds (no-op for mono).

.. code-block:: dart

   bool get looping

.. code-block:: dart

   set looping(bool value)

Whether the sound loops continuously.

.. code-block:: dart

   bool get relative

.. code-block:: dart

   set relative(bool value)

Whether the sound is positioned relative to the listener.

.. code-block:: dart

   bool get doppler

.. code-block:: dart

   set doppler(bool value)

Whether doppler shift is enabled for this sound.

.. code-block:: dart

   bool get pan2D

.. code-block:: dart

   set pan2D(bool value)

Shorthand for relative + listener-origin position + no doppler.

.. code-block:: dart

   bool get occlusion

.. code-block:: dart

   set occlusion(bool value)

Whether occlusion is active for this sound.

An occlusion-enabled sound is ducked by the value the
[System.occlusion] callback returns for it on every
[System.update] (`gain *= 1 - occlusion`). With no callback installed
the sound keeps the last value it received (0 initially).

.. code-block:: dart

   double get time

.. code-block:: dart

   set time(double samples)

Playhead position in samples.

.. code-block:: dart

   int get length

Length of the source in samples.

.. code-block:: dart

   set dsp(DspObject? dsp)

Attach a DSP effect chain to this sound.

Pass `null` to clear. The engine holds a borrowed reference to [dsp]
for as long as the sound is live; [dsp] must outlive this sound. Once
[dispose] returns the engine no longer runs the chain, so it may be
disposed at once (libYSE 3.2.1, upstream #1340). The sound holds a Dart
reference to the assigned head, and each effect holds the one
[DspObject.link]ed after it, so garbage collection never frees any part
of the chain under a live sound (#80, #84).

.. code-block:: dart

   String? get busName

.. code-block:: dart

   set busName(String? name)

The name this sound answers to on the global bus, or `null` when it is
anonymous (the default).

Once named `foo`, the engine subscribes the sound to:

* `sound.foo.volume` — a `BusFloat` (or `BusInt`), as [volume];
* `sound.foo.speed` — a `BusFloat` (or `BusInt`), as [speed];
* `sound.foo.position` — a `BusList` of three floats `[x, y, z]`, as
  [position].

so a `Bus.publish` (or a script's `yse.send`, or a patcher `.s`) drives
it with no host round-trip. Values that arrive before the sound's load
has succeeded are dropped.

Setting `null` or `''` clears the name and its subscriptions; renaming
re-subscribes. Names are unique per sound — a duplicate is rejected and
logged by the engine, with no error here (this getter still reports the
requested name). Only effective while the engine is between init and
close. There is no native getter: this returns the last value set
through this wrapper, matching `Synth.busName`.

Methods
-------

.. code-block:: dart

   void play()

Start playback.

.. code-block:: dart

   void pause()

Pause playback. [play] resumes from the current position.

.. code-block:: dart

   void stop()

Stop playback and rewind to the start of the source.

.. code-block:: dart

   void toggle()

Cycle playing → paused → playing, or stopped → playing.

.. code-block:: dart

   void restart()

Restart from the beginning regardless of current position.

.. code-block:: dart

   void fadeTo(double target, {required Duration fade})

Fade to [target] over [fade] milliseconds.

.. code-block:: dart

   void fadeAndStop(Duration time)

Fade out over [time], then stop.

.. code-block:: dart

   void moveTo(Channel target)

Move this sound to a different channel.

.. code-block:: dart

   void dispose()

Destroy the underlying native sound and detach the finalizer.

Idempotent. After [dispose] the sound is unusable.

Once it returns, the engine no longer reads the sound's source or runs
its [dsp] chain (a sound still playing fades out over the next block
without reading the source again), so a [DspBuffer], [DspMultiBuffer]
or effect it used may be disposed right after it (libYSE 3.2.1,
upstream yvanvds/yse-soundengine#1337 and #1340).

