dsp.Zigzag
==========

.. code-block:: dart

   class Zigzag extends DspProcessor

A list of points, each a value and a time in milliseconds (its delta,
the time a forward ramp takes to reach it), played as straight ramps
forward or backward at any [speed], looped, and edited while it plays.

Mirrors the engine's `YSE::DSP::zigzag`.

Constructors
------------

.. code-block:: dart

   Zigzag({int capacity = 2048})

Room for [capacity] points (clamped to 65536).

Properties
----------

.. code-block:: dart

   int get capacity

The most points the list holds, fixed at construction.

.. code-block:: dart

   int get size

How many points the list holds.

.. code-block:: dart

   double get bangDelta

.. code-block:: dart

   set bangDelta(double value)

The time a bang takes to reach its point. 0 ms by default.

.. code-block:: dart

   double get speed

.. code-block:: dart

   set speed(double value)

The play rate: 1 as written, negative backward, 0 holds. Not finite:
ignored.

.. code-block:: dart

   ZigzagLoop get loopMode

.. code-block:: dart

   set loopMode(ZigzagLoop value)

What happens at the end of the range. [ZigzagLoop.off] by default.

.. code-block:: dart

   ZigzagMode get mode

.. code-block:: dart

   set mode(ZigzagMode value)

What a bang and an input signal do. [ZigzagMode.start] by default.

.. code-block:: dart

   double get value

The value of the last sample.

.. code-block:: dart

   int get index

The point the running ramp heads for, else the point last reached.

.. code-block:: dart

   bool get isActive

Whether a ramp runs.

.. code-block:: dart

   int get ends

How many times play reached the end of the range (and stopped, looped or
turned) during the last process call.

.. code-block:: dart

   bool get finished

Whether play reached the end of the range during the last process call
([ends] is not 0).

Methods
-------

.. code-block:: dart

   int setLine(List<double> values, List<double> deltas)

Replaces the list with points of [values] and [deltas] (ms), and
stops. The lists must be as long as each other.

Returns how many points were taken; 0, changing nothing, when a value
is not finite.

.. code-block:: dart

   int line(List<double> values, List<double> deltas)

[setLine], then [play] when points were taken.

.. code-block:: dart

   bool append(double value, {double ms = 0, bool trigger = false})

Adds a point of [value] and delta [ms] at the end; with [trigger],
ramps to it over [ms]. False when the list is full or the value is not
finite.

.. code-block:: dart

   double pointValue(int index)

The value of point [index]; 0 past the end.

.. code-block:: dart

   double pointDelta(int index)

The delta (ms) of point [index], the time to ramp to it; 0 past the end.

.. code-block:: dart

   void clear()

Empty the list and stop.

.. code-block:: dart

   bool insert(int index, double value, double ms)

Inserts a point before [index] (at the end past it). False when the list
is full or the value is not finite.

.. code-block:: dart

   bool remove(int index)

Removes point [index]. False past the end.

.. code-block:: dart

   bool setPoint(int index, double value, double ms)

Sets the value and delta (ms) of point [index] without playing. False past
the end or when the value is not finite.

.. code-block:: dart

   void play()

Start the list from the start of the range (the end, playing backward).

.. code-block:: dart

   void bang()

Jump or step as the mode says.

.. code-block:: dart

   void jump(int index, double ms)

Ramp to point `index` (clamped to the list) over `ms`, and play on.

.. code-block:: dart

   void jumpStart(double ms)

Ramps to the start of the range over [ms], and plays on.

.. code-block:: dart

   void jumpEnd(double ms)

Ramps to the end of the range over [ms], and plays on.

.. code-block:: dart

   void skip(int points, double ms)

Jump `points` on from the current index (back when negative).

.. code-block:: dart

   void next(double ms)

Ramps to the next point over [ms], and plays on.

.. code-block:: dart

   void prev(double ms)

Ramps to the previous point over [ms], and plays on.

.. code-block:: dart

   void stop()

Hold the output where it is.

.. code-block:: dart

   void hold(double value)

Set the output at once and stop. Not finite: ignored.

.. code-block:: dart

   void setStart(int index)

The first point of the range. 0 by default.

.. code-block:: dart

   void setEnd(int index)

The last point of the range; negative (the default) for the last point of
the list.

.. code-block:: dart

   void bound(int first, int last)

Sets the range: [first] as [setStart], [last] as [setEnd].

.. code-block:: dart

   void reset()

Back to the state after construction, keeping the capacity.

.. code-block:: dart

   int process(DspBlock output, {DspBlock? indexOut, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [indexOut]. [indexOut] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. [indexOut]
gets the point the running ramp heads for, or the point last reached once
play stops.

.. code-block:: dart

   int processSignal(DspBlock output, {DspBlock? input, DspBlock? speed, DspBlock? indexOut, int? length})

Produces [length] samples (by default as many as [output] holds), reading
[input] and [speed] per sample (one value per sample), into [output] and
[indexOut]. [indexOut] is optional: pass it only to read it. [input] and
[speed] are optional: leave them out for none. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. [input] is an index in
[ZigzagMode.start] and a trigger in the other modes; [speed] is read at
the first sample of every 128-sample block. [indexOut] gets the point the
running ramp heads for, the point last reached once play stops, or the
input index in [ZigzagMode.start].

