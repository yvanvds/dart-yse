dsp.ArcTangent2
===============

.. code-block:: dart

   class ArcTangent2 extends DspProcessor

The two-argument arc-tangent per sample: the angle of the point (x, y)
in radians, -pi .. pi, `y` first as in `atan2`. The origin, and a NaN on
either side, gives 0.

Mirrors the engine's `YSE::DSP::arcTangent2`.

Constructors
------------

.. code-block:: dart

   ArcTangent2()

An arc-tangent.

Static methods
--------------

.. code-block:: dart

   static double value(double y, double x)

One sample, without a processor: the angle of ([x], [y]).

Methods
-------

.. code-block:: dart

   int process(DspBlock output, {required DspBlock y, required double x, int? length})

Produces [length] samples (by default as many as [y] holds), reading [y]
per sample (one value per sample), with [x] fixed for the call, into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock y, required DspBlock x, int? length})

Produces [length] samples (by default as many as [y] holds), reading [y]
and [x] per sample (one value per sample), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

