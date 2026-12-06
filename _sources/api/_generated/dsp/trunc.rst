dsp.Trunc
=========

.. code-block:: dart

   class Trunc extends DspProcessor

Drops the fractional part of every sample, toward zero: 1.7 gives 1,
-1.7 gives -1. A non-finite input gives 0.

Mirrors the engine's `YSE::DSP::trunc`.

Constructors
------------

.. code-block:: dart

   Trunc()

A truncation.

Static methods
--------------

.. code-block:: dart

   static double value(double input)

One sample, without a processor: [input] truncated toward zero.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

