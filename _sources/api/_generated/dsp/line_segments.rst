dsp.LineSegments
================

.. code-block:: dart

   class LineSegments extends DspProcessor

Plays a list of straight segments back to back, each a target and a time
in milliseconds: envelopes, fades and glides. The class behind `~line`.

Mirrors the engine's `YSE::DSP::lineSegments`.

Constructors
------------

.. code-block:: dart

   LineSegments({int capacity = 128})

Room for [capacity] segments in a list (clamped to 4096).

Properties
----------

.. code-block:: dart

   int get capacity

The most segments a list holds, fixed at construction.

.. code-block:: dart

   double get value

The value of the last sample (or of the last jump).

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

Whether the list ran out (or a [setTarget] jumped) during the last process
call.

Methods
-------

.. code-block:: dart

   int setSegments(List<double> targets, List<double> times)

Plays the segments to [targets] over [times] (ms), from the current
value. The lists must be as long as each other.

Returns how many segments were taken (a list past the [capacity] is
cut); 0, changing nothing, for an empty list or a target that is not
finite.

.. code-block:: dart

   void setTarget(double target, double ms)

One segment to `target` over `ms`; a time of 0 jumps at once and counts as
a finished list in the next process call.

.. code-block:: dart

   void jump(double value)

Set the value at once and drop the list, without counting as finished.

.. code-block:: dart

   void stop()

Holds the value and drops the list.

.. code-block:: dart

   void pause()

Holds the value, keeping the place in the list; [resume] carries on.

.. code-block:: dart

   void resume()

Carries on with a list [pause] held.

.. code-block:: dart

   void reset()

Back to value 0 with no list.

.. code-block:: dart

   int process(DspBlock output, {DspBlock? activity, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [activity]. [activity] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. [activity]
gets 1 while a list heads for a target, else 0.

