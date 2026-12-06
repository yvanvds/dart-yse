dsp.Downsample
==============

.. code-block:: dart

   class Downsample extends DspProcessor

Downsamples a signal: takes an input sample every [period] samples and
holds it in between.

A fractional period takes at uneven distances whose average is exact.
An input sample that is not finite is not taken.

Mirrors the engine's `YSE::DSP::downsample`.

Constructors
------------

.. code-block:: dart

   Downsample()

A downsampler at period 1, taking every sample.

Properties
----------

.. code-block:: dart

   double get period

.. code-block:: dart

   set period(double value)

The samples each take is held, at least 1 (a shorter period is raised to
it); 1 by default. A fractional period takes at uneven distances whose
average is exact. NaN is ignored.

.. code-block:: dart

   double get held

The sample last taken.

Methods
-------

.. code-block:: dart

   void reset()

Sets the held sample to 0 and makes the next sample a take; the period
stays.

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

   int processSignal(DspBlock input, DspBlock output, {required DspBlock period, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [period] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The last period read stays as [period].

