dsp.FileStreamPlayer
====================

.. code-block:: dart

   class FileStreamPlayer extends DspProcessor

Plays sound files streamed from disk: an open file (cue 1) and the
numbered cues of a [FileStreamCues] table, with loops, speed, pitch
shift and time stretch. The engine of a patch's `~sfplay`, and Max's
`sfplay~`.

.. code-block:: dart

   final player = dsp.FileStreamPlayer(channels: 2);
   await player.open('loop.wav');
   player.play(1);
   player.process([left, right]); // block after block


**Two sides.** The control side opens files and allocates: the file
tasks ([open], [close], [preload], [clear], [clearCues], [setCueList],
[sync]), and [file], [cueList] and [collect], which take the engine's
control lock and may wait while a task runs. The audio side plays,
never waits and allocates nothing: the transport ([play], [playList],
[seek], [stop], [pause], [resume]), the settings, [process] and the
getters of what the last process call did. A transport call takes
effect at the start of the next [process].

**File tasks** run on the engine's background file thread, one at a
time in the order they were submitted. Each returns a Future that
completes when the task is done and fails with a [YseException] when it
fails, and throws [YseException] at once when the engine refuses it
(all four task slots taken, counted by [droppedTasks]). A call that
needs what a task opens waits for its Future: play cue 1 after
`await open(...)`. With `detach: true` nobody waits: the Future
completes as soon as the task is submitted and only [failedTasks]
counts a failure. The background thread runs without an engine session
too, but not while the engine is shut down: between `System.close` and
the next `System.init` a task fails at once.
[dispose] waits for the task that runs and fails the others.

Paths are taken as given, relative to the working directory: they are
not routed through the patcher's path resolver, so the host resolves a
path itself.

Mirrors the engine's `YSE::DSP::fileStreamPlayer`.

Constructors
------------

.. code-block:: dart

   FileStreamPlayer({int channels = 1})

A stopped player with [channels] outputs (1 .. 64, held there) and a
cue table of its own.

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxList

The most cues [playList] plays.

Properties
----------

.. code-block:: dart

   String get file

The open file; empty without one. Takes the control lock.

.. code-block:: dart

   int get channels

.. code-block:: dart

   set channels(int value)

The number of outputs. Allocates: only while no other thread processes the
player.

.. code-block:: dart

   bool get releasePending

Whether streams the audio side let go wait to be freed. Any thread.

.. code-block:: dart

   bool get loop

.. code-block:: dart

   set loop(bool value)

Whether every cue loops; off by default.

.. code-block:: dart

   int get loopOne

.. code-block:: dart

   set loopOne(int value)

The one cue that loops, 0 for none; 0 by default.

.. code-block:: dart

   double get speed

.. code-block:: dart

   set speed(double value)

The speed, 1 normal, below 0 backward; not a number is 0.

.. code-block:: dart

   bool get modout

.. code-block:: dart

   set modout(bool value)

Whether the outputs past the file's channels repeat them (rather than stay
silent); off by default.

.. code-block:: dart

   double get pitchShift

.. code-block:: dart

   set pitchShift(double value)

The pitch shift as a ratio; not a finite number above 0 is ignored. 1 by
default.

.. code-block:: dart

   double get pitchShiftCents

.. code-block:: dart

   set pitchShiftCents(double value)

The pitch shift in cents, on top; not finite is ignored. 0 by default.

.. code-block:: dart

   bool get timeStretch

.. code-block:: dart

   set timeStretch(bool value)

Whether the speed changes only the tempo, not the pitch; off by default.

.. code-block:: dart

   PitchQuality get quality

.. code-block:: dart

   set quality(PitchQuality value)

The pitch shifters' algorithm; a value outside the enum is ignored.

.. code-block:: dart

   bool get done

Whether playback stopped in the last process call (an end, or stop).

.. code-block:: dart

   int get looped

The loops the cue that plays made in the last process call.

.. code-block:: dart

   bool get playing

Whether a cue plays (paused or not).

.. code-block:: dart

   bool get paused

Whether playback is paused.

.. code-block:: dart

   int get playingCue

The cue that plays, 0 none.

.. code-block:: dart

   bool get stale

Whether the cue table changed since the streams in use were opened: time
to sync.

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

   Future<void> open(String file, {bool detach = false})

A file task: opens [file] as cue 1, replacing the open file.

.. code-block:: dart

   Future<void> close({String? file, bool detach = false})

A file task: closes [file] (by default the open file only): cue 1 if
it is the open file, and its cues in the cue table. Fails when nothing
was closed.

.. code-block:: dart

   Future<void> preload(int number, {String? file, double startMs = 0, double endMs = 0, double speed = 1, bool normalized = false, bool reverse = false, bool detach = false})

A file task: defines cue [number] in the cue table, as
[FileStreamCues.preload] does, and syncs. [file] is by default the
open file.

.. code-block:: dart

   Future<void> clear({bool detach = false})

A file task: removes every cue from the cue table and syncs; the open
file stays.

.. code-block:: dart

   Future<void> clearCues(List<int> numbers, {bool detach = false})

A file task: removes the cues [numbers] names from the cue table and
syncs.

.. code-block:: dart

   Future<void> setCueList(FileStreamCues? cues, {bool detach = false})

A file task: plays the cues of [cues] (null: a new table of the
player's own) and syncs. The player takes a share of its own, so
[cues] may be disposed once the call returns.

.. code-block:: dart

   Future<void> sync({bool detach = false})

A file task: opens streams for the cue table as it is now, keeping
those of unchanged cues. Fails when a cue's file no longer opens.

.. code-block:: dart

   FileStreamCues cueList()

The cue table the player plays, as a new handle (a share of it) to
dispose. Takes the control lock.

.. code-block:: dart

   void playList(List<int> numbers)

Plays [numbers] one after the other (at most [maxList]; the rest is
ignored).

.. code-block:: dart

   int process(List<DspBlock?> outputs, {DspBlock? position, int? length})

Plays [length] samples into [outputs] (by default as many as the
shortest of them and [position] holds): output k plays file channel
k, a null entry is not written and an entry past [channels] is
written as silence. [position] gets where the cue that plays is at
each sample, in ms into its file (0 while stopped). Returns the number
of samples written.

.. code-block:: dart

   void collect()

Free the streams the audio side let go. Takes the control lock.

.. code-block:: dart

   void play(int number)

Play cue `number` from its start: 0 stops, 1 is the open file.

.. code-block:: dart

   void seek(double startMs, double endMs)

Plays the open file from [startMs] to [endMs] (0 or below: its end).

.. code-block:: dart

   void stop()

Stops playback.

.. code-block:: dart

   void pause()

Pauses playback where it is.

.. code-block:: dart

   void resume()

Resumes playback paused with [pause].

.. code-block:: dart

   bool hasCue(int number)

Whether the player has a stream for cue [number] (1: an open file), as of
the last process call.

.. code-block:: dart

   void dispose()

Frees the native processor. Idempotent.

The engine waits for the task that runs, if one does, and fails the
ones that wait without running them. A task that reported before
completes as it reported; the Future of every other task fails with a
[YseException].

