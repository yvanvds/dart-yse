dsp.EdgeDetector
================

.. code-block:: dart

   class EdgeDetector extends DspProcessor

Finds the transitions of a signal between zero and non-zero: a rise
(non-zero after zero) and a fall (zero after non-zero). Turns a gate or
a trigger signal into events.

Mirrors the engine's `YSE::DSP::edgeDetector`.

Constructors
------------

.. code-block:: dart

   EdgeDetector()

An edge detector; the sample before the first is 0.

Properties
----------

.. code-block:: dart

   int get rises

Rises in the last process call.

.. code-block:: dart

   int get falls

Falls in the last process call.

.. code-block:: dart

   bool get isHigh

Whether the remembered sample is not 0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, {DspReports? rises, DspReports? falls, int? length})

Finds the rises and falls in [length] samples of [input] (by default
all of it); writes no samples.

[rises] and [falls], when given, get the positions of the rises and of
the falls; the getters [EdgeDetector.rises] and [EdgeDetector.falls]
count them whether or not they are given. Returns the number of
samples taken.

.. code-block:: dart

   int processSample(double input)

Takes one sample, [input]. Returns 1 when [input] is a rise (non-zero
after zero), -1 when it is a fall and 0 otherwise.

.. code-block:: dart

   void setHigh(bool nonZero)

Sets the remembered state, high (non-zero) or not, and clears the reports.

.. code-block:: dart

   void reset()

Sets the remembered sample to 0 and clears the reports.

