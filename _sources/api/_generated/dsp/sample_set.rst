dsp.SampleSet
=============

.. code-block:: dart

   class SampleSet implements Finalizable

A numbered set of [SampleBuffer]s that share a name, Max's
`polybuffer~`: the set called `kit` holds the named buffers `kit.1`,
`kit.2`, ... in the order they were added, each an ordinary buffer a
patch's `~play kit.2` or [SampleBuffer.named] reaches. Indexes count
from 1.

Like a [SampleBuffer], a handle is one share of the set: every
`~polybuffer` of the same name, in any patch, and the host share one
set, which lives while anything holds a share. [dispose] drops this
handle's.

Every call but [name], [id], [length] and [version] may allocate, lock
or touch the disk: keep it off a real-time loop.

Mirrors the engine's `YSE::DSP::sampleBufferSet`.

Constructors
------------

.. code-block:: dart

   factory SampleSet.named(String name)

The set called [name], created empty when nobody holds it (and then
[created] is true). An empty name makes a new set with a name of its
own (`polybuffer-` and its id).

Static methods
--------------

.. code-block:: dart

   static SampleSet? find(String name)

A new handle on the set called [name], or null when nobody holds it.

.. code-block:: dart

   static SampleSet? findById(int id)

A new handle on the set whose [id] this is, or null when it no longer
exists.

.. code-block:: dart

   static String nameOf(String setName, int index)

The name the buffer at [index] of the set called [setName] has,
without a handle: `setName.index`.

Properties
----------

.. code-block:: dart

   final bool created

Whether the call that made this handle created the set.

.. code-block:: dart

   Pointer<YseDspSampleSet> get handle

Internal: the native handle. Throws [StateError] after [dispose].

.. code-block:: dart

   bool get isDisposed

Whether [dispose] has run.

.. code-block:: dart

   String get name

The set's name.

.. code-block:: dart

   int get id

A number no other set in the process has.

.. code-block:: dart

   int get length

How many buffers the set holds.

.. code-block:: dart

   int get version

Counts the changes to the set (a buffer added, the set cleared).

.. code-block:: dart

   int get memoryBytes

The bytes the buffers' samples take.

Methods
-------

.. code-block:: dart

   void dispose()

Drops this handle's share of the set. Idempotent. The set and its
buffers live on while anything else holds a share.

.. code-block:: dart

   SampleBuffer? buffer(int index)

A new handle on the buffer at [index] (from 1), or null past
[length] or for 0. Dispose it on its own.

.. code-block:: dart

   String bufferName(int index)

The name of the buffer at [index] (`kit.3`), whether or not the set
holds that many.

.. code-block:: dart

   String shortName(int index)

The name of the file read into the buffer at [index], without its
folder and extension; empty when none was read or there is no such
buffer.

.. code-block:: dart

   SampleBuffer append(String path)

Reads the sound file at [path] into a new buffer at the end (Max's
`append`) and returns a handle on it. Throws [YseException] when the
file cannot be read; the set is then unchanged.

.. code-block:: dart

   SampleBuffer appendEmpty(double ms, {int channels = 1})

Adds a buffer of [ms] milliseconds of silence at the engine rate, in
[channels] channels (at least 1), at the end, and returns a handle on
it.

.. code-block:: dart

   int readFolder(String folder)

Reads every sound file in [folder], in the natural order of their
names, into new buffers at the end. Returns how many were added.

.. code-block:: dart

   int writeToFolder(String folder, {SampleFile format = SampleFile.auto})

Writes every buffer to a file in [folder] (made when missing), as
[format] says. Returns how many files were written.

.. code-block:: dart

   void clear()

Empties every buffer and lets go of them; the next one added is
`name.1` again.

.. code-block:: dart

   String toString()

