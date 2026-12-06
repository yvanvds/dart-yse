dsp.ZeroCrossing
================

.. code-block:: dart

   class ZeroCrossing extends DspProcessor

Finds the zero crossings of a signal: counts them per 128-sample block
(a rough measure of brightness or pitch), clicks on each, and reports
where they are.

Mirrors the engine's `YSE::DSP::zeroCrossing`.

Constructors
------------

.. code-block:: dart

   ZeroCrossing()

A zero-crossing detector with a click volume of 1.

Properties
----------

.. code-block:: dart

   int get crossings

Crossings in the last process call.

.. code-block:: dart

   double get volume

.. code-block:: dart

   set volume(double value)

The level of the click on each crossing; 1 by default. NaN is 0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, {DspBlock? counts, DspBlock? clicks, DspReports? crossings, int? length})

Finds the crossings in [length] samples of [input] (by default all of
it).

Every output is optional: [counts] gets on every sample the number of
crossings in its 128-sample block, [clicks] the click [volume] on each
crossing and 0 elsewhere, and [crossings] their positions.
[ZeroCrossing.crossings] counts them either way. Every block must hold
at least [length] samples. Returns the number of samples taken.

.. code-block:: dart

   bool processSample(double input)

Takes one sample, [input]. Returns whether [input] is a zero crossing.

.. code-block:: dart

   void reset()

Forgets the previous sample and clears the reports.

