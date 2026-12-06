dsp.SampleReader
================

.. code-block:: dart

   class SampleReader extends DspProcessor

One claim to read a [SampleBuffer] on a processing loop, Max's
`buffer~` read side: every call takes the buffer's current storage,
reads it and lets it go before it returns, allocating nothing and taking
no lock. Separate calls may see different storage when the buffer
changes between them; one call never sees half a change.

The reader holds a share of the buffer it reads ([setBuffer]), so the
buffer lives while the reader does. Unbound, it reads silence. It is
also what [PlotData.processBuffer] takes.

Mirrors the engine's `YSE::DSP::sampleBufferReader`.

Constructors
------------

.. code-block:: dart

   factory SampleReader([SampleBuffer? buffer])

A reader of [buffer], or an unbound one.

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

   void setBuffer(SampleBuffer? buffer)

Reads [buffer] from the next call on; null unbinds, and an unbound reader
reads silence. The reader takes a share of the buffer of its own, so it
goes on reading it after every [SampleBuffer] handle on it is disposed,
and lets go of it at the next [setBuffer] or at [dispose]. Allocates and
locks: call it off a real-time loop.

.. code-block:: dart

   double at(int channel, int frame)

The sample at [frame] of [channel]; 0 outside the buffer.

.. code-block:: dart

   double linear(int channel, double position)

[channel] at a fractional frame [position], linearly interpolated; 0
outside the buffer.

.. code-block:: dart

   double cubic(int channel, double position)

[channel] at a fractional frame [position], through the 4-point cubic the
players read with, the position held inside the buffer.

