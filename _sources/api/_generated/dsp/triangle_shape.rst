dsp.TriangleShape
=================

.. code-block:: dart

   class TriangleShape extends DspProcessor

A triangle with a movable peak, read by a 0 .. 1 phase (a [Phasor]
output): LFO shapes and envelopes.

For a phase `x` and a peak position `p` it rises in a line from [lo] at
`x = 0` to [hi] at `x = p`, then falls back to [lo] at `x = 1`. A peak of
0 is a falling sawtooth, 1 a rising one. Mirrors the engine's
`YSE::DSP::triangleShape`.

Constructors
------------

.. code-block:: dart

   TriangleShape()

A triangle shaper with the range -1 .. 1.

Static methods
--------------

.. code-block:: dart

   static double value(double phase, double peak, {double lo = -1, double hi = 1})

One sample of the shape, without a processor: the triangle at [phase]
with its peak at [peak], scaled into [lo] .. [hi].

Properties
----------

.. code-block:: dart

   double get lo

The low end of the output range; -1 by default (see [setRange]).

.. code-block:: dart

   double get hi

The high end of the output range; 1 by default (see [setRange]).

Methods
-------

.. code-block:: dart

   void setRange(double lo, double hi)

The output range, -1 .. 1 by default. A non-finite value keeps the old
one.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, required double peak, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), with [peak] fixed for the call,
into [output]. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock phase, required DspBlock peak, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] and [peak] per sample (one value per sample), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written.

