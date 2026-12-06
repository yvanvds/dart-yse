dsp.StepCounter
===============

.. code-block:: dart

   class StepCounter extends DspProcessor

Counts the jumps in a signal (the resets of a `Phasor`, the impulses of
a `Click`) through a sequence of counts ([setSequence]), and sends an
impulse each time a count is reached: durations in beats from a steady
clock.

Mirrors the engine's `YSE::DSP::stepCounter`.

Constructors
------------

.. code-block:: dart

   StepCounter()

A step counter with an empty sequence.

Properties
----------

.. code-block:: dart

   int get length

The number of counts in the sequence in use (not a waiting one).

Methods
-------

.. code-block:: dart

   ({double output, double count, double step}) processSample(double input)

Runs one sample of [input] and returns the output (1 on an impulse,
else 0), the count of the step playing and its index in the sequence.

.. code-block:: dart

   void setSequence(List<double> counts)

Sets the counts, each rounded to a whole number of at least 1, at most 64.
An empty list clears them.

.. code-block:: dart

   void setDirection(StepCounterDirection direction)

Which jumps count. [StepCounterDirection.both] by default.

.. code-block:: dart

   void setStartMode(bool on)

Whether the first jump after a start or a reset gives an impulse (the
default) rather than being the first counted.

.. code-block:: dart

   void setSyncUpdate(StepCounterSync mode)

When a new sequence takes effect. [StepCounterSync.immediate] by default.

.. code-block:: dart

   void setThreshold(double value)

The smallest difference between two samples that is a jump. 0.75 by
default.

.. code-block:: dart

   void reset()

The count and the step back to 0, waiting for a first jump.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {DspBlock? countsOut, DspBlock? stepsOut, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output], [countsOut] and [stepsOut]. [countsOut] and
[stepsOut] are optional: pass only the ones you read. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written. The output is 1 on an
impulse, else 0. [countsOut] gets the count of the step playing and
[stepsOut] its index in the sequence.

