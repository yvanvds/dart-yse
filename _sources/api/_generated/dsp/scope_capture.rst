dsp.ScopeCapture
================

.. code-block:: dart

   class ScopeCapture extends DspProcessor

Captures the traces of an oscilloscope: of one signal ([process]),
each point the minimum and maximum of [period] samples, or of an X/Y
pair ([processXy]). The capture owns the numbers; the reader draws.

A trace is [size] points; it starts at once or on a [trigger], after a
[delay]. [acquire] and [held] are the reader side: they copy a finished
trace into a [ScopeTrace], the value class a patcher's `~scope` reads
into, and never wait for the capture.

Mirrors the engine's `YSE::DSP::scopeCapture`.

Constructors
------------

.. code-block:: dart

   ScopeCapture({int capacity = 8192})

A capture of up to [capacity] points a trace, clamped to 2 .. 8192.

Properties
----------

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The points a trace has, clamped to 2 .. [capacity]; 128 (or the capacity
when that is smaller) by default. A change drops the trace being captured.

.. code-block:: dart

   int get period

.. code-block:: dart

   set period(int value)

The samples a point stands for, clamped to 2 .. 8192; 256 by default. A
change drops the trace being captured.

.. code-block:: dart

   double get delay

.. code-block:: dart

   set delay(double value)

The wait between the end of a trace and the trigger, in ms; 0 by default.
Below 0 is 0; NaN is ignored.

.. code-block:: dart

   ScopeTrigger get trigger

.. code-block:: dart

   set trigger(ScopeTrigger value)

When a new trace starts after the delay; [ScopeTrigger.none] by default.

.. code-block:: dart

   double get level

.. code-block:: dart

   set level(double value)

The level [ScopeTrigger.up] and [ScopeTrigger.down] watch for. NaN is
ignored.

.. code-block:: dart

   int get capacity

The most points a trace has, fixed at construction.

.. code-block:: dart

   int get traces

How many traces have finished.

Methods
-------

.. code-block:: dart

   ScopeTrace acquire()

Reader side: takes the newest finished trace (or keeps the one held
when none is newer) and returns it; an empty trace
([ScopeTrace.isEmpty]) before the first.

.. code-block:: dart

   ScopeTrace held()

Reader side: the trace the last [acquire] took, without taking a
newer one.

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken.
Captures the samples as waveform points.

.. code-block:: dart

   int processXy({required DspBlock x, required DspBlock y, int? length})

Takes [length] samples of [x] and [y] (by default as many as [x] holds).
Every block must hold at least [length] samples. Returns the number of
samples taken. Captures [x] and [y] as X/Y points.

.. code-block:: dart

   void restart()

Drops the trace being captured; the next one starts from the trigger,
without the delay. Finished traces stay.

