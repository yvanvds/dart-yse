dsp.SampleIndexReader
=====================

.. code-block:: dart

   class SampleIndexReader extends DspProcessor

Reads a [SampleBuffer] at the indexes a signal gives: Max's `index~`.

Mirrors the engine's `YSE::DSP::sampleIndexReader`.

Constructors
------------

.. code-block:: dart

   SampleIndexReader()

An unbound reader of channel 0.

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel read, from 0; 0 by default.

Methods
-------

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   double read(double index)

The channel's sample at [index], truncated and held inside the buffer; 0
for a channel the buffer lacks or an empty buffer.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock indexes, int? length})

Produces [length] samples (by default as many as [indexes] holds), reading
[indexes] per sample (one value per sample), into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written. Sample i of [output] is
the channel at `indexes[i]`, read as [read] does.

.. code-block:: dart

   int processIndex(DspBlock output, {required double index, int? length})

Produces [length] samples (by default as many as [output] holds), with
[index] fixed for the call, into [output]. Every block must hold at least
[length] samples, and an output may be an input block (in place). Returns
the number of samples written. Every sample is the channel at [index],
read as [read] does.

