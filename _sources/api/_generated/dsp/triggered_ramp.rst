dsp.TriggeredRamp
=================

.. code-block:: dart

   class TriggeredRamp extends DspProcessor

A one-shot ramp from [start] to [end] over [duration] milliseconds,
started sample-accurately when a trigger signal goes from 0 to non-zero.

Mirrors the engine's `YSE::DSP::triggeredRamp`.

Constructors
------------

.. code-block:: dart

   TriggeredRamp()

A ramp from 0 to 1 over 100 ms.

Properties
----------

.. code-block:: dart

   double get duration

.. code-block:: dart

   set duration(double value)

The ramp's length in milliseconds. 100 by default.

.. code-block:: dart

   double get start

.. code-block:: dart

   set start(double value)

The value the ramp starts from; 0 by default.

.. code-block:: dart

   double get end

.. code-block:: dart

   set end(double value)

The value the ramp ends on; 1 by default.

.. code-block:: dart

   double get curve

.. code-block:: dart

   set curve(double value)

Curvature, -1 to 1 (clamped); 0 is linear.

.. code-block:: dart

   RampDurationMode get mode

.. code-block:: dart

   set mode(RampDurationMode value)

When the duration is read. [RampDurationMode.atStart] by default.

.. code-block:: dart

   bool get resetToZero

.. code-block:: dart

   set resetToZero(bool value)

Output 0 once the ramp has ended and before the first trigger. Off by
default.

.. code-block:: dart

   bool get retrigger

.. code-block:: dart

   set retrigger(bool value)

A trigger restarts a running ramp. Off by default.

.. code-block:: dart

   bool get isRunning

Whether a ramp runs.

.. code-block:: dart

   double get phase

The phase of the current or last ramp, 0..1.

Methods
-------

.. code-block:: dart

   int process(DspBlock output, {required DspBlock trigger, int? length})

Produces [length] samples (by default as many as [trigger] holds), reading
[trigger] per sample (one value per sample), into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written. The ramp for a trigger
signal, at the set duration, start and end.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock trigger, required DspBlock duration, required DspBlock start, required DspBlock end, int? length})

Produces [length] samples (by default as many as [trigger] holds), reading
[trigger], [duration], [start] and [end] per sample (one value per
sample), into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. The ramp with a per-sample duration (ms), start and end.

