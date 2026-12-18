dsp.SampleBuffer
================

.. code-block:: dart

   class SampleBuffer implements Finalizable

A shared sample buffer: a block of samples in one or more channels that
the host, patches and processors all read and write. The memory behind
a patch's `~buffer drums`, and Max's `buffer~`.

.. code-block:: dart

   final drums = dsp.SampleBuffer.named('drums')..replace('drums.wav');
   // A patch's [~play drums] or [~groove drums] now plays it.


**A handle is a share, not the buffer.** A buffer is reference counted:
it lives while anything holds a share of it, a [SampleBuffer] handle, a
processor bound to it ([BufferPlayer.setBuffer], ...), a [SampleReader]
or [SampleWriter], a [SampleSet] or a patch. [SampleBuffer.named],
[find], [findById] and [share] each return a new handle, and [dispose]
(or the garbage collector, for a handle never disposed) drops exactly
that one share. So disposing a handle never frees samples a patch or a
processor still reads: a `~play drums` goes on playing after the host's
last handle on `drums` is gone. A name is free again once the last
share of its buffer is.

**Names.** [SampleBuffer.named] reaches the same flat namespace as a
patch's `~buffer`, `~play`, `~groove`, `~record` (and every other
sampling object), in every patch: the host can load a file into `drums`
for a patch to play, or read back what a patch recorded. A
[SampleBuffer.new] buffer is private: it has no name and only the
processors it is given to see it.

**Changes are safe while others read.** A change (a file load, a resize,
an edit) builds new storage and publishes it at once; a reader in the
middle of a block finishes it on the old storage and hears the change
from the next block, never half of it. The old storage is freed later,
by [collect], [collectAll] or a session's `System.update`, once no reader
holds it. Every call that changes the buffer, reads or writes a file,
copies samples or computes peaks may allocate, lock or touch the disk:
keep it off a real-time loop. The shape getters ([channels], [frames],
[sampleRate], [lengthMs], [version], [id], [name]) and [writes] never
wait; read one by one they can disagree for a moment during a change,
which a [SampleReader.shape] never does.

**Files.** [read], [replace] and [write] take the path as given, relative
to the process's working directory: they are not routed through the
patcher's path resolver, so the host resolves a path itself. A patch's
own `~buffer` reads and writes go through the patcher's file rules;
since libYSE 3.2 a patch writes only inside its working directory unless
the host installs a `Patcher.pathResolver`.

**[DspBuffer] and `Sound.fromBuffer`.** A [DspBuffer] is a separate,
single-channel engine buffer that a [Sound] plays; a sample buffer is
what patches and the sampling processors use. They share no memory and
there is no native copy between them: copy through a [Float32List],
`sampleBuffer.copyIn(0, dspBuffer.read())` one way and
`dspBuffer.write(sampleBuffer.copyOut(0))` the other.

A handle is used by the isolate that made it (it is [Finalizable] and
cannot be sent), but the buffer it shares is the engine's, the same from
every isolate. No engine session is needed.

Mirrors the engine's `YSE::DSP::sampleBuffer`.

Constructors
------------

.. code-block:: dart

   factory SampleBuffer({int channels = 1, int frames = 0, double sampleRate = 0})

A private buffer, in no registry: [channels] channels of [frames]
samples of silence at [sampleRate] Hz (0, the default: the engine
rate, whatever it is when read).

.. code-block:: dart

   factory SampleBuffer.named(String name)

The buffer called [name], shared with every patch and every other
handle of that name. When nobody holds it yet it is created empty (one
channel, no samples) and [created] is true.

Static accessors
----------------

.. code-block:: dart

   static int get namedCount

How many named buffers exist.

Static methods
--------------

.. code-block:: dart

   static SampleBuffer? find(String name)

A new handle on the buffer called [name], or null when nobody holds
it. Never creates one.

.. code-block:: dart

   static SampleBuffer? findById(int id)

A new handle on the buffer whose [id] this is, named or not, or null
when it no longer exists.

.. code-block:: dart

   static void collectAll()

Frees the old storage of every buffer that no reader holds any more.
An engine session's `System.update` already does this; call it when
buffers change without a session.

Properties
----------

.. code-block:: dart

   final bool created

Whether the call that made this handle created the buffer: always for
[SampleBuffer.new], for [SampleBuffer.named] when nobody held the name
yet, and never for [find], [findById] and [share].

.. code-block:: dart

   Pointer<YseDspSampleBuffer> get handle

Internal: the native handle. Throws [StateError] after [dispose].

.. code-block:: dart

   bool get isDisposed

Whether [dispose] has run.

.. code-block:: dart

   String get name

The name patches reach the buffer by; empty for a private buffer.

.. code-block:: dart

   int get id

A number no other buffer in the process has, from 1.

.. code-block:: dart

   int get channels

The number of channels.

.. code-block:: dart

   int get frames

The length in frames (samples per channel).

.. code-block:: dart

   double get sampleRate

.. code-block:: dart

   set sampleRate(double rate)

The rate the samples are at, in Hz: a file's after [read] or
[replace], else the engine's.

Setting it relabels the samples without changing them; 0 is the
engine's rate.

.. code-block:: dart

   double get lengthMs

The length in milliseconds at [sampleRate].

.. code-block:: dart

   int get version

How many times the buffer has changed; 0 before the first change. A
[SampleWriter]'s writes do not count: those move [writes].

.. code-block:: dart

   int get writes

How many times the samples were written in place, by a [SampleWriter]
or a processor that writes a buffer ([BufferRecorder], ...), or by a
patch's `~record`, `~poke`, `~peek` or `~waveform`; 0 before the first
such write. Each call or block that writes at least one sample counts
once. Such a write does not move [version], and a change of the buffer
does not count here.

A host that draws the buffer ([peaksMs]) redraws when [version] or
[writes] differs from what it last drew. Read both before taking the
peaks, so a write made meanwhile shows as a difference next time.

.. code-block:: dart

   SampleBufferInfo get info

The shape, rate and file details, all taken at one moment.

.. code-block:: dart

   String get filePath

The path of the file last read into the buffer, as it was given;
empty without one.

.. code-block:: dart

   String get fileName

The part of [filePath] after its last slash or backslash.

.. code-block:: dart

   int get retiredCount

How many old storages wait for [collect]. Diagnostics.

Methods
-------

.. code-block:: dart

   void dispose()

Drops this handle's share of the buffer. Idempotent.

The buffer itself lives on while anything else holds a share of it:
another handle, a bound processor, a reader or writer, a set or a
patch. Only the last share frees the samples.

.. code-block:: dart

   SampleBuffer share()

Another handle on the same buffer, one more share of it, to dispose
on its own.

.. code-block:: dart

   bool isSameBuffer(SampleBuffer other)

Whether [other] is a handle on the same buffer.

.. code-block:: dart

   void read(String path, {double startMs = 0, double? durationMs, int channels = 0})

Reads the audio file at [path] into the buffer (Max's `read`), from
[startMs] into the file. The buffer takes the file's sample rate.

Without a [durationMs] the file is read to its end and the buffer
resized to fit; with one the buffer keeps its length, cleared and then
filled from the start. [channels] 0 (the default) takes the file's
channel count, a negative number keeps the buffer's and a positive one
sets it.

[path] is not resolved against a patch's search paths (see the class
doc). Throws [YseException] when the file cannot be read; the buffer
is then unchanged.

.. code-block:: dart

   void replace(String path)

Reads the whole audio file at [path] and takes its length, channels
and rate (Max's `replace`). Throws [YseException] when the file cannot
be read; the buffer is then unchanged.

.. code-block:: dart

   void write(String path, {SampleFile format = SampleFile.auto})

Saves every channel to an audio file at [path], as [format] says (by
default from the extension). Throws [YseException] when the buffer is
empty or the file cannot be written.

.. code-block:: dart

   void resize(int frames, {int? channels})

Sets the length to [frames] and, when given, the channel count to
[channels]. What fits is kept; new samples are 0.

.. code-block:: dart

   void resizeMs(double ms, {int? channels})

[resize] in milliseconds at [sampleRate].

.. code-block:: dart

   void crop(int start, int end)

Keeps frames [start] up to (not including) [end]. Throws
[YseException], changing nothing, when the range holds no frame.

.. code-block:: dart

   void cropMs(double startMs, double endMs)

[crop] in milliseconds at [sampleRate].

.. code-block:: dart

   void clear()

Sets every sample to 0, keeping the shape.

.. code-block:: dart

   void fill(double value)

Sets every sample to [value].

.. code-block:: dart

   void fillSine({double cycles = 1, double divisor = 1, bool cosine = false})

Fills every channel with [cycles] / [divisor] cycles of a sine, or of
a cosine when [cosine].

.. code-block:: dart

   void applyWindow(SampleWindow window, {bool half = false, double beta = 6})

Multiplies every channel by [window]; with [half] by its second half
only (a fade out). [beta] shapes [SampleWindow.kaiser].

.. code-block:: dart

   void applyGain(double gain)

Multiplies every sample by [gain].

.. code-block:: dart

   void applyOffset(double offset)

Adds [offset] to every sample.

.. code-block:: dart

   void applyDeltas()

Makes each sample its difference from the one before.

.. code-block:: dart

   void normalize([double peak = 1])

Scales the samples so the largest absolute one is [peak]; silence
stays silent.

.. code-block:: dart

   void copyFrom(SampleBuffer source)

Takes the shape, rate, samples and file details of [source] (Max's
`duplicate`).

.. code-block:: dart

   void copyIn(int channel, List<double> values, {int start = 0})

Copies [values] into [channel] from frame [start] on; what falls
outside the buffer is dropped. The shape does not change.

.. code-block:: dart

   int setContents({required int channels, required int frames, List<double>? samples})

Replaces the shape and every sample in one change: [channels]
channels of [frames] frames, from [samples] (planar: channel after
channel, `channels * frames` values), or silence without them. The
rate and file details stay. Returns the [version] the change was
published as.

.. code-block:: dart

   Float32List copyOut(int channel, {int start = 0, int? count})

A copy of [count] samples of [channel] from frame [start] (by default
to the end), all of one moment: fewer at the end of the buffer, none
for a channel the buffer lacks.

.. code-block:: dart

   ({Float32List minima, Float32List maxima}) peaks(int channel, {required int buckets, int start = 0, int? frames})

The smallest and largest sample of each of [buckets] equal parts of
[frames] frames of [channel] from frame [start] (by default to the
end): the columns of a waveform display. Empty lists for a channel the
buffer lacks or no frames.

.. code-block:: dart

   ({Float32List minima, Float32List maxima}) peaksMs(int channel, {required int buckets, double startMs = 0, double lengthMs = 0})

[peaks] over [lengthMs] from [startMs] (to the end when 0 or less).

.. code-block:: dart

   void collect()

Frees the old storage of this buffer that no reader holds any more.

.. code-block:: dart

   String toString()

