dsp.Degrade
===========

.. code-block:: dart

   class Degrade extends DspProcessor

A bitcrusher: holds the input at a fraction of the sample rate
([ratio]) and quantizes it to a number of [bits].

The defaults, ratio 1 and 24 bits, take every sample and quantize with
steps of 2^-23 only. An input sample that is not finite is not taken, so
a stray NaN cannot latch the output.

Mirrors the engine's `YSE::DSP::degrade`.

Constructors
------------

.. code-block:: dart

   Degrade()

A bitcrusher at ratio 1 and 24 bits.

Properties
----------

.. code-block:: dart

   double get ratio

.. code-block:: dart

   set ratio(double value)

The fraction of the sample rate at which the input is taken, clamped to 0
.. 1: 1 (the default) takes every sample, 0.5 every second one, 0 holds
the last one for good. NaN is ignored.

.. code-block:: dart

   int get bits

.. code-block:: dart

   set bits(int value)

The bits the output is quantized to, clamped to 1 .. 24; 24 by default.
With b bits the output is `floor(held * q) / q` for `q = 2^(b - 1)`;
nothing is clipped.

.. code-block:: dart

   double get held

The sample last taken, before quantization.

Methods
-------

.. code-block:: dart

   void reset()

Sets the held sample to 0 and makes the next sample a take; the settings
stay.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock ratio, required DspBlock bits, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [ratio] and [bits] per sample (one value per sample),
into [output]. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written. The last values read stay as [ratio] and [bits]; a fractional
number of bits is truncated.

