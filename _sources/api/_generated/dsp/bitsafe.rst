dsp.Bitsafe
===========

.. code-block:: dart

   class Bitsafe extends DspProcessor

Replaces NaN and infinite samples with 0 and passes every other sample
through bit for bit: the guard at the end of a feedback path, where one
NaN otherwise stays for good. Process in place to clean a block.

Mirrors the engine's `YSE::DSP::bitsafe`.

Constructors
------------

.. code-block:: dart

   Bitsafe()

A NaN guard.

Static methods
--------------

.. code-block:: dart

   static double value(double input)

One sample, without a processor: 0 for NaN or infinity, else [input].

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. NaN and infinity become 0; every other sample passes bit
for bit.

