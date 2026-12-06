dsp.BlTri
=========

.. code-block:: dart

   class BlTri extends DspProcessor

An antialiased triangle between -1 and 1 with a variable duty cycle: a
symmetric triangle at 0.5, skewed towards a falling or a rising sawtooth
towards 0.05 or 0.95 (the duty is held within that range).

Mirrors the engine's `YSE::DSP::blTri`.

Constructors
------------

.. code-block:: dart

   BlTri()

A triangle at phase 0.

Properties
----------

.. code-block:: dart

   double get duty

.. code-block:: dart

   set duty(double value)

The duty cycle used while none is passed per sample. 0.5 by default.

.. code-block:: dart

   double get phase

.. code-block:: dart

   set phase(double value)

The phase the next sample will have, in 0 .. 1. Setting it jumps there
now, wrapped into 0 .. 1.

.. code-block:: dart

   double get syncThreshold

.. code-block:: dart

   set syncThreshold(double value)

The level a sync signal must rise across to reset the phase; 0.5 by
default.

Methods
-------

.. code-block:: dart

   int process(DspBlock output, {required double frequency, int? length})

Produces [length] samples (by default as many as [output] holds), with
[frequency] fixed for the call, into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written.

.. code-block:: dart

   int processFrequency(DspBlock output, {required DspBlock frequency, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. A
per-sample frequency at the set duty.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, required DspBlock duty, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] and [duty] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written. A
per-sample frequency and duty.

.. code-block:: dart

   int processSync(DspBlock output, {required DspBlock frequency, required DspBlock duty, required DspBlock sync, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency], [duty] and [sync] per sample (one value per sample),
into [output]. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written.

