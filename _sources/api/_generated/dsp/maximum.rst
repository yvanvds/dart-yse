dsp.Maximum
===========

.. code-block:: dart

   class Maximum extends DspProcessor

The larger of a signal and a number or a second signal, per sample:
against a number it clamps the signal from below (against 0, a
half-wave rectifier). Where one side is NaN the other is the result.

Mirrors the engine's `YSE::DSP::maximum`.

Constructors
------------

.. code-block:: dart

   Maximum()

A maximum.

Static methods
--------------

.. code-block:: dart

   static double value(double input, double right)

One sample, without a processor: the larger of [input] and [right].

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

