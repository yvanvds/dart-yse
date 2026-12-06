dsp.Snowfall
============

.. code-block:: dart

   class Snowfall extends DspProcessor

A particle of one to four values (its dimensions), each moving at its
own speed while an input ramp runs: one voice of a cloud of overlapping
events, each started by its own `Phasor`.

A particle starts when the input rises above 0 or wraps, and ends when
it goes to 0 or below, at a wrap, or at a boundary in
[SnowfallBoundary.end] mode. Each dimension has an output. Mirrors the
engine's `YSE::DSP::snowfall`.

Constructors
------------

.. code-block:: dart

   Snowfall({int dimensions = 1})

A particle of [dimensions] values (clamped to 1 .. 4).

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxDimensions

The most dimensions, and outputs.

Properties
----------

.. code-block:: dart

   int get dimensions

.. code-block:: dart

   set dimensions(int value)

The number of values (dimensions) of the particle, and of outputs, 1 .. 4
(clamped).

.. code-block:: dart

   bool get isAlive

Whether a particle moves.

Methods
-------

.. code-block:: dart

   Float32List processSample(double ramp)

Runs one sample of [ramp] and returns the output of each dimension
([dimensions] values).

.. code-block:: dart

   int process(DspBlock ramp, List<DspBlock?> outputs, {int? length})

Runs [length] samples of [ramp] (by default all of it): `outputs[d]`
receives dimension `d`. A null entry is skipped, an entry past the
[dimensions] gets zeroes, and at most [maxDimensions] entries are
read. Every block must hold at least [length] samples. Returns the
number of samples written.

.. code-block:: dart

   void setDirection(int dimension, double value)

Sets the starting velocity of [dimension] in units per second.

.. code-block:: dart

   void setDirectionDeviation(int dimension, double value)

Sets the random deviation, either way, of the starting velocity of
[dimension].

.. code-block:: dart

   void setEnergyRamp(int dimension, double value)

Sets how much the input ramp speeds [dimension] up: 0 (the default) moves
at a constant speed, 1 twice as fast at the end of the ramp as at its
start.

.. code-block:: dart

   void setInitial(int dimension, double value)

Sets the starting value of [dimension].

.. code-block:: dart

   void setInitialDeviation(int dimension, double value)

Sets the random deviation, either way, of the starting value of
[dimension].

.. code-block:: dart

   void setMinimum(int dimension, double value)

Sets the lower boundary of [dimension] (the bounds may be in either
order).

.. code-block:: dart

   void setMaximum(int dimension, double value)

Sets the upper boundary of [dimension] (the bounds may be in either
order).

.. code-block:: dart

   void setScaleMinimum(int dimension, double value)

Sets the output the lower boundary of [dimension] maps to; 0 by default.

.. code-block:: dart

   void setScaleMaximum(int dimension, double value)

Sets the output the upper boundary of [dimension] maps to; 1 by default.

.. code-block:: dart

   void setSquish(int dimension, double value)

Sets the factor a bounce multiplies the velocity of [dimension] by; 1 by
default.

.. code-block:: dart

   void setWanderProbability(int dimension, double value)

Sets the probability, 0 .. 1, that [dimension] reverses at an update.

.. code-block:: dart

   void setEndValue(int dimension, double value)

Sets the output of [dimension] once a particle ends, in
[SnowfallEnd.endValue] mode; 0 by default.

.. code-block:: dart

   void setInterval(double ms)

Sets the time between trajectory updates in ms; 0 or less makes none.

.. code-block:: dart

   void setIntervalDeviation(double ms)

Sets the random deviation, either way, of the time between updates, drawn
for each update.

.. code-block:: dart

   void setBoundaryMode(SnowfallBoundary mode)

Sets what a dimension does at a boundary; [SnowfallBoundary.bounce] by
default.

.. code-block:: dart

   void setEndMode(SnowfallEnd mode)

Sets the output once a particle ends; [SnowfallEnd.endValue] by default.

.. code-block:: dart

   void setStartMode(SnowfallStart mode)

Sets where a particle starts; [SnowfallStart.initial] by default.

.. code-block:: dart

   void seed(int seed)

Seed the random source; a seed repeats a run exactly.

.. code-block:: dart

   double value(int dimension)

The value of [dimension] before scaling; 0 past the dimensions.

.. code-block:: dart

   double velocity(int dimension)

The velocity of [dimension] in units per second; 0 past the dimensions.

