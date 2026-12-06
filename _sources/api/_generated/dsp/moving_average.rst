dsp.MovingAverage
=================

.. code-block:: dart

   class MovingAverage extends DspProcessor

The average of a signal over its last [length] samples, as a signal:
envelope following and level detection. [mode] averages the samples,
their magnitudes or their squares (RMS).

Besides the window it keeps an accumulation of every sample since the
last [take], for a reading over a longer, irregular span.

Mirrors the engine's `YSE::DSP::movingAverage`.

Constructors
------------

.. code-block:: dart

   MovingAverage({int capacity = 100})

A silent average whose window can reach [capacity] samples (clamped to
1 .. 1048576), starting at the full capacity in
[AverageMode.bipolar].

Properties
----------

.. code-block:: dart

   double get value

The average of the window that ends on the last sample taken.

.. code-block:: dart

   int get length

.. code-block:: dart

   set length(int value)

The window in samples, clamped to 1 .. the capacity.

.. code-block:: dart

   int get capacity

The longest window in samples, fixed at construction.

.. code-block:: dart

   AverageMode get mode

.. code-block:: dart

   set mode(AverageMode value)

What is averaged; [AverageMode.bipolar] by default.

.. code-block:: dart

   double get accumulated

The average, in the current mode, of every sample since the last [take],
without starting over; 0 when there is none.

.. code-block:: dart

   double get accumulatedSamples

The number of samples since the last [take].

Methods
-------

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

   int accumulate(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken. Feeds
the samples to the accumulation only: they count toward the next [take],
but the window and [value] do not see them.

.. code-block:: dart

   double take()

Returns [accumulated] and starts a new accumulation.

.. code-block:: dart

   void reset()

Back to silence: forgets every sample, the accumulation too. The length,
the mode and the capacity stay.

