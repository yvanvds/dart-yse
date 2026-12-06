dsp.ShapeEnvelope
=================

.. code-block:: dart

   class ShapeEnvelope extends DspProcessor

A breakpoint envelope whose length follows the ramp that plays it: one
`Phasor` cycle is one pass through the envelope, however long it takes.

The envelope is an initial value followed by breakpoints, each a target
value, a time in milliseconds to reach it and a curvature. Mirrors the
engine's `YSE::DSP::shapeEnvelope`.

Constructors
------------

.. code-block:: dart

   ShapeEnvelope({int capacity = 256})

Room for [capacity] breakpoints (clamped to 4096).

Properties
----------

.. code-block:: dart

   int get capacity

The most breakpoints, fixed at construction.

.. code-block:: dart

   int get count

The breakpoints of the playing envelope.

.. code-block:: dart

   double get initial

The initial value of the playing envelope.

.. code-block:: dart

   bool get isPending

Whether an envelope waits for the next start (sync update).

.. code-block:: dart

   int get constant

.. code-block:: dart

   set constant(int value)

How many leading segments play at their own times. 0 by default.

.. code-block:: dart

   bool get curved

.. code-block:: dart

   set curved(bool value)

Play segments with their curvature. Off by default.

.. code-block:: dart

   bool get syncUpdate

.. code-block:: dart

   set syncUpdate(bool value)

Hold a new envelope until the next start of the ramp. Off by default.

Methods
-------

.. code-block:: dart

   bool setBreakpoints(double initial, List<double> values, List<double> times, {List<double>? curves})

Sets the envelope: [initial], then breakpoints of [values], [times]
(ms) and [curves] (-1 .. 1; all 0 when left out). The lists must be as
long as each other.

False, changing nothing, when there are more breakpoints than the
[capacity] or a value is not finite.

.. code-block:: dart

   double value(int point)

The value of breakpoint [point]; 0 past the count.

.. code-block:: dart

   double time(int point)

The time (ms) of breakpoint [point]; 0 past the count.

.. code-block:: dart

   double curve(int point)

The curve (-1 .. 1) of breakpoint [point]; 0 past the count.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. The envelope for a ramp input.

