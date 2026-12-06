dsp.SpikeDetector
=================

.. code-block:: dart

   class SpikeDetector extends DspProcessor

Measures the time between the rises of a signal (zero to non-zero), in
milliseconds: tempo from taps, rate from pulses. A rise within
[refractory] of the last reported one is not reported.

Mirrors the engine's `YSE::DSP::spikeDetector`.

Constructors
------------

.. code-block:: dart

   SpikeDetector()

A spike detector without a refractory period.

Properties
----------

.. code-block:: dart

   int get spikes

The reported rises in the last process call.

.. code-block:: dart

   double get lastInterval

The interval of the most recent reported rise in ms, from any call.

.. code-block:: dart

   double get refractory

.. code-block:: dart

   set refractory(double value)

The refractory period in ms: a rise sooner than this after the last
reported one is not reported; 0 by default. Negative or NaN is 0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, {DspReports? spikes, int? length})

Finds the reported rises in [length] samples of [input] (by default
all of it); writes no samples.

[spikes], when given, gets their positions, and as the values their
intervals in ms. [SpikeDetector.spikes] counts them either way.
Returns the number of samples taken.

.. code-block:: dart

   bool processSample(double input)

Takes one sample, [input]. Returns whether [input] is a reported rise; its
interval is then [lastInterval].

.. code-block:: dart

   void restart()

Starts the refractory period again from the next sample.

.. code-block:: dart

   void reset()

Forgets the past rises and clears the reports.

