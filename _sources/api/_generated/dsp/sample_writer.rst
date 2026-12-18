dsp.SampleWriter
================

.. code-block:: dart

   class SampleWriter extends DspProcessor

One claim to write a [SampleBuffer] in place on a processing loop:
every call takes the buffer's current storage, writes into it and lets
it go, allocating nothing and taking no lock. Every reader sees a write
at once. A write keeps the buffer's shape (what falls outside it is
dropped) and does not change its [SampleBuffer.version], but counts in
[SampleBuffer.writes]; a change of the buffer made meanwhile wins.

The writer holds a share of the buffer it writes ([setBuffer]). It also
reads, and is what [SampleAccess], [Stutter.copyTo] and [WaveformView]
take.

Mirrors the engine's `YSE::DSP::sampleBufferWriter`.

Constructors
------------

.. code-block:: dart

   factory SampleWriter([SampleBuffer? buffer])

A writer of [buffer], or an unbound one.

Properties
----------

.. code-block:: dart

   SampleShape get shape

The shape of the storage this call sees.

Methods
-------

.. code-block:: dart

   int read(int channel, DspBlock output, {int start = 0, int? length})

Copies [length] samples (by default as many as [output] holds) of
[channel] from frame [start] into [output], all from one storage.
Returns how many: fewer at the end of the buffer, 0 for a channel it
lacks or when unbound.

.. code-block:: dart

   int write(int channel, DspBlock values, {int start = 0, int? length})

Writes [length] samples (by default all) of [values] into [channel]
from frame [start]. Returns how many: fewer at the end of the buffer,
0 for a channel it lacks or when unbound.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Writes [buffer] from the next call on; null unbinds, and an unbound writer
writes nothing and reads silence. The writer takes a share of the buffer
of its own, so it goes on with the buffer after every [SampleBuffer]
handle on it is disposed, and lets go of it at the next [setBuffer] or at
[dispose]. Allocates and locks: call it off a real-time loop.

.. code-block:: dart

   double at(int channel, int frame)

The sample at [frame] of [channel]; 0 outside the buffer.

.. code-block:: dart

   bool setSample(int channel, int frame, double value)

Sets the sample at [frame] of [channel] to [value], in place: every reader
sees it at once, and the buffer's version does not change. False, writing
nothing, outside the buffer.

