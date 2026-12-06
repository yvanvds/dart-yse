dsp.FileRecorder
================

.. code-block:: dart

   class FileRecorder extends DspProcessor

Records signals to a sound file on disk. The engine of a patch's
`~sfrecord`, and Max's `sfrecord~`.

.. code-block:: dart

   final rec = dsp.FileRecorder(inputs: 2);
   await rec.open('take.wav');
   rec.record(true);
   rec.process([left, right]); // block after block
   rec.record(false);
   rec.process([left, right]); // the stop takes effect here
   await rec.close();


The audio side ([process]) copies each block into a ring of
[ringFrames] frames and the engine's background thread writes the ring
to the file; a ring that fills drops frames ([dropped]) rather than
wait. [write] flushes it on the calling thread.

**Two sides.** The control side: the file tasks ([open], [close]),
[write], [file] and [framesWritten] (which take the engine's control
lock), and [resize]. The settings of the next file ([sampleType],
[byteSwap], [fileChannels], [dither], [quantization], [sortLoop]) and
the counters may be read and set at any time. The audio side: [record],
[recordFor], [loop], the ramps, [process] and [recording]; a start or
stop takes effect at the next [process].

**File tasks** behave as [FileStreamPlayer]'s do: they run on the
engine's background file thread (not while the engine is shut down) and
return a Future that fails with a [YseException] when the task fails. The path
is taken as given, relative to the working directory: it is not routed
through the patcher's path resolver, and the patch-side write
confinement of libYSE 3.2 (dart-yse #107) does not apply to a host's
recorder.

Mirrors the engine's `YSE::DSP::fileRecorder`.

Constructors
------------

.. code-block:: dart

   FileRecorder({int inputs = 1, int ringFrames = 0})

A recorder for [inputs] inputs (1 .. 64) with a ring of [ringFrames]
frames (0, the default: 65536; a ring shorter than 4096 frames is made
that long).

Properties
----------

.. code-block:: dart

   String get file

The open file; empty without one. Takes the control lock.

.. code-block:: dart

   int get inputs

The number of inputs.

.. code-block:: dart

   int get ringFrames

The length of the ring the audio side records into, in frames.

.. code-block:: dart

   RecorderSampleType get sampleType

.. code-block:: dart

   set sampleType(RecorderSampleType value)

How the next file stores samples; [RecorderSampleType.int16] by default.
Any thread.

.. code-block:: dart

   bool get byteSwap

.. code-block:: dart

   set byteSwap(bool value)

Whether a [RecorderFileType.headerless] file has the byte order opposite
to this machine's; off by default.

.. code-block:: dart

   int get fileChannels

.. code-block:: dart

   set fileChannels(int value)

The next file's channels (held at the most); 0 is the input count.

.. code-block:: dart

   RecorderDither get dither

.. code-block:: dart

   set dither(RecorderDither value)

The dither of integer samples, from the next write; [RecorderDither.off]
by default.

.. code-block:: dart

   RecorderQuantize get quantization

.. code-block:: dart

   set quantization(RecorderQuantize value)

How integer samples are quantized, from the next write;
[RecorderQuantize.round] by default.

.. code-block:: dart

   bool get sortLoop

.. code-block:: dart

   set sortLoop(bool value)

Whether a [loop] recording is put in order, oldest frame first, when its
file is finished.

.. code-block:: dart

   int get framesWritten

Frames the file holds, of the file open or the last one closed. Takes the
control lock.

.. code-block:: dart

   bool get isOpen

Whether a file is open (an open made it, no stop or close has finished it
yet). Any thread.

.. code-block:: dart

   bool get writePending

Whether there is something to write. Any thread.

.. code-block:: dart

   int get failures

Files that could not be written to the end. Any thread.

.. code-block:: dart

   int get dropped

Frames of the current or last recording dropped because the ring was full.
Any thread.

.. code-block:: dart

   double get beginRamp

.. code-block:: dart

   set beginRamp(double value)

The fade-in at a recording's start, in ms; below 0 is 0.

.. code-block:: dart

   double get endRamp

.. code-block:: dart

   set endRamp(double value)

The fade-out at a recording's end, in ms; a stop records on that long.

.. code-block:: dart

   bool get recording

Whether a recording runs, its fade-out included.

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

   Future<void> open(String path, {RecorderFileType type = RecorderFileType.auto, bool detach = false})

A file task: creates [path] to record into, of [type] (by default from
the extension), closing an open file first. Fails when it cannot be
created (no such folder, a type that does not take the [sampleType]).

.. code-block:: dart

   Future<void> close({bool detach = false})

A file task: writes what was recorded and closes the open file,
cutting a recording that still runs. Fails when no file was open.

.. code-block:: dart

   int process(List<DspBlock?> inputs, {DspBlock? time, int? length})

Records [length] samples of [inputs] (by default as many as the
shortest of them and [time] holds): input k into file channel k, a
null entry recording silence, entries past [inputs] not recorded.
[time] gets how long the recording has run at each sample, in ms.
Returns the number of samples taken.

.. code-block:: dart

   void resize(int inputs, int ringFrames)

Another input count and ring length (0: the default); closes an open file,
keeping what it holds. Allocates and blocks on the disk: only while no
other thread processes the recorder.

.. code-block:: dart

   int write()

Move what the ring holds into the file now, and finish it after a stop;
returns the frames written. Blocks on the disk and takes the control lock.
The background write does the same after each process call that recorded,
so a host calls this only to flush at a moment of its choosing.

.. code-block:: dart

   void record(bool on)

Starts recording into the open file until stopped, or stops (and closes
the open file when nothing records). Each open records once.

.. code-block:: dart

   void recordFor(double ms)

Records for [ms] milliseconds, then stops; 0 or less records until
stopped.

.. code-block:: dart

   void loop(double ms)

Records until stopped, keeping the last [ms] milliseconds (not into a FLAC
or Ogg file).

.. code-block:: dart

   void dispose()

Frees the native processor. Idempotent.

The engine waits for the task that runs, if one does, and fails the
ones that wait without running them. A task that reported before
completes as it reported; the Future of every other task fails with a
[YseException].

