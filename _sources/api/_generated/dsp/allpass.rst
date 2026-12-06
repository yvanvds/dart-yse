dsp.Allpass
===========

.. code-block:: dart

   class Allpass extends DspProcessor

A Schroeder allpass: a delay line with a feedforward and a feedback path
of opposite gain, for reverb diffusers and phase smearing. Every
frequency passes at gain 1; only the phase changes.

Mirrors the engine's `YSE::DSP::allpass`.

Constructors
------------

.. code-block:: dart

   Allpass({double maximumDelay = 10, int highestSampleRate = 0})

An allpass whose delay can reach [maximumDelay] milliseconds (clamped
to 0 .. 60000), with memory for sample rates up to
[highestSampleRate] (0 means 192000). Both are fixed here, so the
filter allocates nothing afterwards.

Properties
----------

.. code-block:: dart

   double get delay

.. code-block:: dart

   set delay(double value)

The delay in milliseconds, clamped to one sample .. the maximum delay. A
fractional delay is interpolated.

.. code-block:: dart

   double get gain

.. code-block:: dart

   set gain(double value)

The gain of the feedforward and feedback paths, clamped to -1 .. 1. A gain
of 0 is a plain delay.

.. code-block:: dart

   double get maximumDelay

The maximum delay in milliseconds, fixed at construction.

.. code-block:: dart

   double get capacity

The longest delay in ms at the live sample rate.

.. code-block:: dart

   double get delaySamples

The delay in samples the filter reads at the live sample rate.

Methods
-------

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock delay, required DspBlock gain, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [delay] and [gain] per sample (one value per sample,
which also updates the matching settings), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written. `delay` in ms.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

