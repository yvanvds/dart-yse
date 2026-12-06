dsp.SfzSampler
==============

.. code-block:: dart

   class SfzSampler extends DspProcessor

A polyphonic SFZ instrument, played by notes, the sustain pedal, the
pitch wheel and raw MIDI, with a tuning of its own. The engine of a
patch's `~sfizz`.

.. code-block:: dart

   final piano = dsp.SfzSampler();
   await piano.load('piano.sfz');
   piano.noteOn(60, 0.8);
   piano.process(left: left, right: right); // block after block


**Two sides.** The control side: the file tasks ([load], [reload],
[setVoices], [setInstrument]) and [file] and [collect], which take the
engine's control lock. The audio side: the notes, the controllers, the
tuning, [process] and [active]. A new instrument or voice pool plays
from the next [process]; notes of the one it replaces stop.

**File tasks** behave as [FileStreamPlayer]'s do: they run on the
engine's background file thread (not while the engine is shut down) and
return a Future that fails with a [YseException] when the task fails. Paths are
taken as given, relative to the working directory; the sample paths in
an `.sfz` file are relative to that file.

Mirrors the engine's `YSE::DSP::sfzSampler`.

Constructors
------------

.. code-block:: dart

   SfzSampler({int voices = defaultVoices})

A sampler with [voices] voices (1 .. 1024) and no instrument: silent
until one is loaded.

Static accessors
----------------

.. code-block:: dart

   static const dynamic defaultVoices

The voices a sampler holds by default.

.. code-block:: dart

   static const dynamic maxVoices

The most voices.

.. code-block:: dart

   static const dynamic maxDegrees

The most degrees a scale ([setScale]) has, its period included.

Static methods
--------------

.. code-block:: dart

   static double? scalaPitch(String text)

One pitch of a Scala scale in cents: a number with a decimal point is
cents, an integer or `a/b` a ratio. Null when [text] is no pitch.

.. code-block:: dart

   static Float32List? scalaDegrees(String text)

The degrees of the text of a Scala `.scl` file, in cents, for
[setScale]; null when [text] is no scale.

Properties
----------

.. code-block:: dart

   String get file

The file of the instrument handed over last; empty without one. Takes
the control lock.

.. code-block:: dart

   int get voices

The voices the sampler holds. Any thread.

.. code-block:: dart

   bool get loaded

Whether an instrument was handed over. Any thread.

.. code-block:: dart

   int get regions

The regions of the instrument handed over last. Any thread.

.. code-block:: dart

   int get version

Counts the pools handed over. Any thread.

.. code-block:: dart

   bool get collectPending

Whether a pool waits to be freed. Any thread.

.. code-block:: dart

   bool get sustain

.. code-block:: dart

   set sustain(bool value)

Whether the sustain pedal is down; letting it up releases the notes it
held.

.. code-block:: dart

   double get pitchBend

.. code-block:: dart

   set pitchBend(double value)

The pitch wheel, -1 to 1 (held there): two semitones either way.

.. code-block:: dart

   double get volume

.. code-block:: dart

   set volume(double value)

The output volume in dB, smoothed. 0 by default.

.. code-block:: dart

   double get base

.. code-block:: dart

   set base(double value)

The frequency of the [reference] key, in Hz; 0 or less, or not finite, is
ignored. 440 by default.

.. code-block:: dart

   int get reference

.. code-block:: dart

   set reference(int value)

The key that sounds at the base frequency, 0 .. 127. 69 by default.

.. code-block:: dart

   int get middle

.. code-block:: dart

   set middle(int value)

The key a scale starts on, 0 .. 127. 60 by default.

.. code-block:: dart

   int get scaleSize

The degrees of the scale; 0 for equal temperament.

.. code-block:: dart

   int get active

The voices sounding after the last process call.

.. code-block:: dart

   int get pendingTasks

The tasks of this processor waiting for the background file thread or
running there, detached ones included. Never waits.

.. code-block:: dart

   int get droppedTasks

The task calls refused because every task slot was taken. Never
waits.

.. code-block:: dart

   int get failedTasks

The tasks that finished failed, detached ones included. Never waits.

Methods
-------

.. code-block:: dart

   Future<void> load(String path, {bool detach = false})

A file task: reads the `.sfz` file [path] and decodes its samples.
Fails, keeping the instrument that plays, when the file cannot be
read or has no playable region.

.. code-block:: dart

   Future<void> reload({bool detach = false})

A file task: reads the file [load] read last again. Fails without
one.

.. code-block:: dart

   Future<bool> setVoices(int count, {bool detach = false})

A file task: makes the sampler hold [count] voices (held to 1 ..
[maxVoices]). Completes with whether that changed the count.

.. code-block:: dart

   Future<void> setInstrument(SfzInstrument instrument, {String? name, bool detach = false})

A file task: plays [instrument], loaded with [SfzInstrument.load] or
[SfzInstrument.fromSample]. The sampler takes a share of its own, so
[instrument] may be disposed once the call returns. [name] is what
[file] says. Fails for an instrument that is not valid; throws
[StateError] for a disposed one.

.. code-block:: dart

   void collect()

Free the pool the audio side let go. Takes the control lock.

.. code-block:: dart

   void noteOn(int note, double velocity)

Starts key [note] (0 .. 127) at [velocity] (0 to 1; 0 is a note off).

.. code-block:: dart

   void noteOff(int note)

Releases key [note] (held while the pedal is down).

.. code-block:: dart

   void allNotesOff()

Release every note, the pedal's too.

.. code-block:: dart

   void allSoundOff()

Silence every voice at once.

.. code-block:: dart

   void midi({required int status, required int data1, required int data2})

Plays one raw MIDI channel message (any channel): a note on or off,
controllers 64 (sustain), 120, 121 and 123, or the pitch wheel.

.. code-block:: dart

   void setScale(List<double> cents)

Sets the scale: [cents] holds the degrees above the [middle] key in cents,
the last one the period (at most 128); an empty list is equal temperament.

.. code-block:: dart

   double pitch(int note)

The frequency key [note] sounds at under the tuning, in Hz.

.. code-block:: dart

   int process({required DspBlock left, required DspBlock right, int? length})

Produces [length] samples (by default as many as [left] holds), into
[left] and [right]. Every block must hold at least [length] samples, and
an output may be an input block (in place). Returns the number of samples
written. Renders into [left] and [right], both required.

.. code-block:: dart

   void dispose()

Frees the native processor. Idempotent.

The engine waits for the task that runs, if one does, and fails the
ones that wait without running them. A task that reported before
completes as it reported; the Future of every other task fails with a
[YseException].

