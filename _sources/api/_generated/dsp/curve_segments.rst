dsp.CurveSegments
=================

.. code-block:: dart

   class CurveSegments extends DspProcessor

Plays a list of segments back to back, each a target, a time in
milliseconds and a curvature: envelopes, fades and glides that bend.

[setSegments] starts a list from the current value; each segment starts
from the previous target. Mirrors the engine's `YSE::DSP::curveSegments`.

Constructors
------------

.. code-block:: dart

   CurveSegments({int capacity = 128})

Room for [capacity] segments in a list (clamped to 4096).

Properties
----------

.. code-block:: dart

   int get capacity

The most segments a list holds, fixed at construction.

.. code-block:: dart

   CurveShape get shape

.. code-block:: dart

   set shape(CurveShape value)

The curve formula. [CurveShape.power] by default.

.. code-block:: dart

   double get value

The value of the last sample.

.. code-block:: dart

   bool get isActive

Whether a list plays (not paused, not finished).

.. code-block:: dart

   bool get isPaused

Whether a list is paused.

.. code-block:: dart

   int get remaining

Segments not yet finished, the running one included.

.. code-block:: dart

   bool get finished

Whether the list ran out during the last process call.

Methods
-------

.. code-block:: dart

   int setSegments(List<double> targets, List<double> times, {List<double>? curves})

Plays the segments to [targets] over [times] (ms), bent by [curves]
(-1 .. 1; all 0, straight, when left out), from the current value.
The lists must be as long as each other.

Returns how many segments were taken (a list past the [capacity] is
cut); 0, changing nothing, for an empty list or a target that is not
finite.

.. code-block:: dart

   void jump(double value)

Set the value at once and drop the list. Not finite: ignored.

.. code-block:: dart

   void stop()

Hold the value and drop the list.

.. code-block:: dart

   void pause()

Hold the value, keeping the place in the list; resume carries on.

.. code-block:: dart

   void resume()

Carries on with a list [pause] held.

.. code-block:: dart

   void reset()

Back to value 0 with no list; keeps the shape.

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

