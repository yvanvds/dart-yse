dsp.TransferLookup
==================

.. code-block:: dart

   class TransferLookup extends DspProcessor

A [SampleBuffer] as a transfer function: an input in -1 .. 1 reads the
table from [offset] to [size], for waveshaping. Max's `lookup~`.

Mirrors the engine's `YSE::DSP::transferLookup`.

Constructors
------------

.. code-block:: dart

   TransferLookup()

An unbound lookup of channel 0, a table of 512 frames.

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel of the buffer the transfer function is, from 0; 0 by default.

.. code-block:: dart

   int get offset

.. code-block:: dart

   set offset(int value)

The frame an input of -1 reads; below 0 is 0. 0 by default.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The frame the table ends before, from the start of the buffer; below 0 is
0. 512 by default.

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

   double read(double x)

The transfer function at input [x] (-1 .. 1); 0 outside it or without a
table.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processValue(DspBlock output, {required double x, int? length})

Produces [length] samples (by default as many as [output] holds), with [x]
fixed for the call, into [output]. Every block must hold at least [length]
samples, and an output may be an input block (in place). Returns the
number of samples written.

