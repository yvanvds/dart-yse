dsp.FilePlaylist
================

.. code-block:: dart

   class FilePlaylist extends DspProcessor

Sound files played from disk one at a time, as a list of clips with
selections and settings of their own. The engine of a patch's
`~playlist`, and Max's `playlist~`.

.. code-block:: dart

   final list = dsp.FilePlaylist(channels: 2);
   final first = await list.append('intro.wav');
   await list.append('verse.wav');
   list.play(first);
   list.process([left, right]); // block after block


**Two sides.** The control side changes the list: the file tasks
([append], [remove], [clear], [move], [selection], [selectionMs],
[clearSelection], [setSetting]), and [collect]. The list getters
([clips], [clipFile], [clipName], [count], [version]) take a lock of
their own that no file call holds, so they never wait on the disk. The
audio side plays, never waits and allocates nothing: the transport
([play], [next], [stop], [pause], [resume]), the settings, [process]
and the getters of what the last process call did.

A clip number is its place in the list, from 1; 0 in [selection],
[selectionMs], [clearSelection] and [setSetting] is every clip.

**File tasks** behave as [FileStreamPlayer]'s do: they run one at a time on
the engine's background file thread (not while the engine is shut down)
and return a Future that fails with a [YseException] when the task fails (a
number that is not a clip, a file that cannot be opened, an empty
selection, a value out of range). Paths are taken as given, relative to
the working directory.

Mirrors the engine's `YSE::DSP::filePlaylist`.

Constructors
------------

.. code-block:: dart

   FilePlaylist({int channels = 1})

An empty list with [channels] outputs (1 .. 64).

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxClips

The most clips a list holds.

Properties
----------

.. code-block:: dart

   List<PlaylistClip> get clips

The clips in order. Never waits on the disk.

.. code-block:: dart

   int get channels

.. code-block:: dart

   set channels(int value)

The number of outputs. Allocates: only while no other thread processes the
playlist.

.. code-block:: dart

   int get count

The number of clips in the list. Never waits on the disk.

.. code-block:: dart

   int get version

Counts the changes to the list. Any thread.

.. code-block:: dart

   bool get releasePending

Whether something the audio side let go waits to be freed. Any thread.

.. code-block:: dart

   bool get loop

.. code-block:: dart

   set loop(bool value)

Whether a clip loops, unless it says otherwise; off by default.

.. code-block:: dart

   double get speed

.. code-block:: dart

   set speed(double value)

The speed, unless a clip says otherwise: 1 normal, below 0 backward; not a
finite number is ignored. 1 by default.

.. code-block:: dart

   double get pitchShift

.. code-block:: dart

   set pitchShift(double value)

The playlist's pitch shift as a ratio, which a clip's own overrides; not a
finite number above 0 is ignored. 1 by default.

.. code-block:: dart

   double get pitchShiftCents

.. code-block:: dart

   set pitchShiftCents(double value)

The playlist's pitch shift in cents, on top of [pitchShift], which a
clip's own overrides; not finite is ignored. 0 by default.

.. code-block:: dart

   bool get timeStretch

.. code-block:: dart

   set timeStretch(bool value)

Whether the speed changes only the tempo, unless a clip says otherwise;
off by default.

.. code-block:: dart

   PitchQuality get quality

.. code-block:: dart

   set quality(PitchQuality value)

The pitch shifter's algorithm, unless a clip says otherwise.

.. code-block:: dart

   bool get reportProgress

.. code-block:: dart

   set reportProgress(bool value)

Whether a progress report ([progressDue]) falls due every 50 ms of play.

.. code-block:: dart

   int get startedClip

The clip that started in the last process call, 0 none.

.. code-block:: dart

   int get doneClip

The clip that stopped (its end, or stop; not when another took over).

.. code-block:: dart

   int get loopedClip

The clip that went on from its start.

.. code-block:: dart

   bool get progressDue

Whether a progress report fell due in the last process call.

.. code-block:: dart

   double get progress

How far through its selection the clip that plays is, 0 to 1.

.. code-block:: dart

   int get playingClip

The clip that plays, paused or not; 0 none. Any thread.

.. code-block:: dart

   bool get paused

Whether playback is paused. Any thread.

.. code-block:: dart

   double get where

How far into its file the clip that plays is, 0 to below 1. Any thread.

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

   Future<int> append(String file, {int at = 0, String? name, bool detach = false})

A file task: adds [file] as a clip at place [at] (0, the default, or
past the end: the end), reported by [name] (by default the last part
of the path). Completes with the clip's number. Fails when the file
cannot be opened or the list is full.

.. code-block:: dart

   Future<void> remove(int number, {bool detach = false})

A file task: takes clip [number] out of the list.

.. code-block:: dart

   Future<int> clear({bool detach = false})

A file task: takes every clip out. Completes with how many there
were.

.. code-block:: dart

   Future<void> move(int from, int to, {bool detach = false})

A file task: puts clip [from] at place [to].

.. code-block:: dart

   Future<void> selection(int number, double start, double end, {bool detach = false})

A file task: makes clip [number] (0: every clip) play from [start] to
[end], as fractions of the file (0 to 1; an end of 0 or below is the
end).

.. code-block:: dart

   Future<void> selectionMs(int number, double startMs, double endMs, {bool detach = false})

A file task: [selection] in ms into the file.

.. code-block:: dart

   Future<void> clearSelection(int number, {bool detach = false})

A file task: makes clip [number] (0: every clip) play its whole file
again.

.. code-block:: dart

   Future<void> setSetting(int number, PlaylistSetting which, double? value, {bool detach = false})

A file task: gives clip [number] (0: every clip) a setting of its own,
or with a null [value] makes it follow the playlist again.
[PlaylistSetting.loop] and [PlaylistSetting.timeStretch] take 0 or not
0, [PlaylistSetting.speed] and [PlaylistSetting.pitchShiftCents] a
finite number, [PlaylistSetting.pitchShift] a number above 0 and
[PlaylistSetting.quality] 0 to 3.

.. code-block:: dart

   String clipFile(int number)

The file of clip [number]; empty for no such clip.

.. code-block:: dart

   String clipName(int number)

The name clip [number] is reported by; empty for no such clip.

.. code-block:: dart

   int process(List<DspBlock?> outputs, {DspBlock? position, int? length})

Plays [length] samples into [outputs] (by default as many as the
shortest of them and [position] holds): output k plays file channel
k, a null entry is not written and an entry past [channels] is
written as silence. [position] gets the playhead at each sample: the
clip number plus how far into its file it is (2.5 is halfway through
clip 2's file), 0 while nothing plays. Returns the number of samples
written.

.. code-block:: dart

   void collect()

Free the lists and streams the audio side let go. Takes the control lock.

.. code-block:: dart

   void play(int number)

Play clip `number` from the start of its selection: 0 stops.

.. code-block:: dart

   void next()

Play the clip after the one that plays or last played.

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

   void dispose()

Frees the native processor. Idempotent.

The engine waits for the task that runs, if one does, and fails the
ones that wait without running them. A task that reported before
completes as it reported; the Future of every other task fails with a
[YseException].

