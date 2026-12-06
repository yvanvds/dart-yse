dsp.Bitnot
==========

.. code-block:: dart

   class Bitnot extends DspProcessor

Inverts every bit of every sample: in [BitMode.bits] the sign, exponent
and mantissa bits of the float, in [BitMode.integer] `-n - 1`. A
bit-pattern result that is NaN or infinity gives 0.

Mirrors the engine's `YSE::DSP::bitnot`.

Constructors
------------

.. code-block:: dart

   Bitnot({BitMode mode = BitMode.bits})

A bit inverter reading the samples as [mode].

Static methods
--------------

.. code-block:: dart

   static double value(double input, {BitMode mode = BitMode.bits})

One sample, without a processor: [input] with every bit inverted,
read as [mode].

Properties
----------

.. code-block:: dart

   BitMode get mode

.. code-block:: dart

   set mode(BitMode value)

How the samples are read; [BitMode.bits] by default. Only the left half
counts: [BitMode.bitsInteger] acts as [BitMode.bits] and
[BitMode.integerBits] as [BitMode.integer].

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

