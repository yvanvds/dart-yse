dsp.TrapezoidShape
==================

.. code-block:: dart

   class TrapezoidShape extends DspProcessor

A trapezoid read by a 0 .. 1 phase (a [Phasor] output): it rises from
[lo] to [hi] until the ramp-up point, holds [hi] until the ramp-down
point, then falls back to [lo]. The defaults 0.1 and 0.9 give a
trapezoid, 0.5 and 0.5 a triangle.

Mirrors the engine's `YSE::DSP::trapezoidShape`.

Constructors
------------

.. code-block:: dart

   TrapezoidShape()

A trapezoid shaper with the range 0 .. 1, wrapping its phase.

Static methods
--------------

.. code-block:: dart

   static double value(double phase, {double up = 0.1, double down = 0.9, double lo = 0, double hi = 1, bool wrap = true})

One sample of the shape, without a processor: the trapezoid at [phase]
with its ramp-up point at [up] and its ramp-down point at [down],
scaled into [lo] .. [hi], the phase wrapped into 0 .. 1 when [wrap]
and clipped otherwise.

Properties
----------

.. code-block:: dart

   double get lo

The low end of the output range; 0 by default (see [setRange]).

.. code-block:: dart

   double get hi

The high end of the output range; 1 by default (see [setRange]).

.. code-block:: dart

   bool get wrap

.. code-block:: dart

   set wrap(bool value)

Whether the phase is wrapped into 0 .. 1 (the default) rather than
clipped.

Methods
-------

.. code-block:: dart

   void setRange(double lo, double hi)

The output range, 0 .. 1 by default. A non-finite value keeps the old one.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, required double up, required double down, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), with [up] and [down] fixed for
the call, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock phase, required DspBlock up, required DspBlock down, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase], [up] and [down] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

