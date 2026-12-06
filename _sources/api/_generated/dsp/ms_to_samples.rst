dsp.MsToSamples
===============

.. code-block:: dart

   class MsToSamples extends DspProcessor

Milliseconds to samples per sample, at the live sample rate (read once
per 128 samples). A non-finite result is 0.

Mirrors the engine's `YSE::DSP::msToSamples`.

Constructors
------------

.. code-block:: dart

   MsToSamples()

A milliseconds to samples converter.

Static methods
--------------

.. code-block:: dart

   static double value(double ms, double sampleRate)

One value, without a processor: [ms] in samples at [sampleRate].

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

