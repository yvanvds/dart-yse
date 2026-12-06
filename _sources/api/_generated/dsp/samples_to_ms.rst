dsp.SamplesToMs
===============

.. code-block:: dart

   class SamplesToMs extends DspProcessor

Samples to milliseconds per sample, at the live sample rate (read once
per 128 samples). A non-finite result is 0.

Mirrors the engine's `YSE::DSP::samplesToMs`.

Constructors
------------

.. code-block:: dart

   SamplesToMs()

A samples to milliseconds converter.

Static methods
--------------

.. code-block:: dart

   static double value(double samples, double sampleRate)

One value, without a processor: [samples] in milliseconds at
[sampleRate]; 0 for a rate of 0 or below.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

