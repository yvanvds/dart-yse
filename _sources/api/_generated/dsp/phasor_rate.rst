dsp.PhasorRate
==============

.. code-block:: dart

   class PhasorRate extends DspProcessor

Time-scales a 0 .. 1 ramp (a `Phasor` output): a faster or slower ramp
that stays in phase with it. The output runs at the input's speed
divided by [multiplier]: 0.25 gives four output ramps per input ramp.

Mirrors the engine's `YSE::DSP::phasorRate`.

Constructors
------------

.. code-block:: dart

   PhasorRate()

A rate scaler with multiplier 1.

Properties
----------

.. code-block:: dart

   double get multiplier

.. code-block:: dart

   set multiplier(double value)

The cycle-length multiplier; 0 or a value that is not finite is ignored. 1
by default.

.. code-block:: dart

   RateSync get sync

.. code-block:: dart

   set sync(RateSync value)

How the output is kept in phase. [RateSync.off] by default.

.. code-block:: dart

   bool get oneshot

.. code-block:: dart

   set oneshot(bool value)

Stop at the end of the current output ramp. Off by default.

.. code-block:: dart

   bool get isStopped

Whether a oneshot ramp has ended and holds.

Methods
-------

.. code-block:: dart

   void jump(double value)

The next sample is `value` and the ramp continues from it.

.. code-block:: dart

   void jumpAt(double value, double at)

The output is `value` on the sample where the input passes `at` (0..1).

.. code-block:: dart

   void reset()

On the next input wrap, restart the wrap count and jump in phase.

.. code-block:: dart

   double processSample(double phase)

Runs one sample with the given [phase] and returns the output.

.. code-block:: dart

   double processSampleSignal(double phase, double multiplier)

Runs one sample with the given [phase] and [multiplier] and returns the
output. One sample at `multiplier` (0 or not finite: the last valid one).

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock phase, required DspBlock multiplier, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] and [multiplier] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. The
multiplier read per sample.

