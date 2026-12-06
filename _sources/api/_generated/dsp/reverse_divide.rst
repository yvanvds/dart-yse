dsp.ReverseDivide
=================

.. code-block:: dart

   class ReverseDivide extends DspProcessor

Reversed division, `right / input` per sample: with a right operand of
1 it gives the reciprocal. An input of exactly 0 gives 0 rather than an
infinity.

Mirrors the engine's `YSE::DSP::reverseDivide`.

Constructors
------------

.. code-block:: dart

   ReverseDivide()

A reversed division.

Static methods
--------------

.. code-block:: dart

   static double value(double input, double right)

One sample, without a processor: `right / input`, or 0 when [input] is
0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required double right, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, with [right] fixed for the call, into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock right, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [right] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

