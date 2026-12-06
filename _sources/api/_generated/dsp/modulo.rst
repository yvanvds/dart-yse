dsp.Modulo
==========

.. code-block:: dart

   class Modulo extends DspProcessor

The floating remainder of `input / divisor` per sample, as C's `fmod`:
the remainder has the sign of the input (`-5.5 % 2` is -1.5). A divisor
of 0 gives 0.

Mirrors the engine's `YSE::DSP::modulo`.

Constructors
------------

.. code-block:: dart

   Modulo()

A remainder.

Static methods
--------------

.. code-block:: dart

   static double value(double input, double divisor)

One sample, without a processor: the remainder of `input / divisor`,
or 0 when [divisor] is 0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required double divisor, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, with [divisor] fixed for the call, into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock divisor, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [divisor] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

