dsp.FirFilter
=============

.. code-block:: dart

   class FirFilter extends DspProcessor

A FIR filter whose taps are read from a [SampleBuffer] at the start of
every block: convolution with a short kernel the host or a patch can
change while it runs. Max's `buffir~`.

Mirrors the engine's `YSE::DSP::firFilter`.

Constructors
------------

.. code-block:: dart

   FirFilter()

An unbound filter of no taps (silence until [size] is set).

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel of the buffer the taps are read from, from 0; 0 by default.

.. code-block:: dart

   int get offset

.. code-block:: dart

   set offset(int value)

The frame of the first tap; below 0 is 0. 0 by default.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The number of taps, 0 .. 4096 (held there); 0 (the default) outputs
silence.

.. code-block:: dart

   int get taps

The taps the last block used: the size cut at the end of the buffer.

Methods
-------

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads the taps from [buffer], at the start of every block, from the next
call on; null unbinds, and an unbound filter outputs silence. The filter
takes a share of the buffer of its own, so it goes on reading it after
every [SampleBuffer] handle on it is disposed, and lets go of it at the
next [setBuffer] or at [dispose]. Allocates and locks: call it off a
real-time loop.

.. code-block:: dart

   void clear()

Set the input history to 0.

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

