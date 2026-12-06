dsp.BlSaw
=========

.. code-block:: dart

   class BlSaw extends DspProcessor

An antialiased sawtooth, rising from -1 to 1 once per cycle: the bright
waveform of subtractive synthesis. The jump is smoothed with polyBLEP,
so high pitches do not alias.

The sync calls reset the phase whenever a sync signal rises across
[syncThreshold] (hard sync). Mirrors the engine's `YSE::DSP::blSaw`.

Constructors
------------

.. code-block:: dart

   BlSaw()

A sawtooth at phase 0.

Properties
----------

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

The level a sync signal must rise across to reset the phase. 0.5 by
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

   int processSignal(DspBlock output, {required DspBlock frequency, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

.. code-block:: dart

   int processSync(DspBlock output, {required DspBlock frequency, required DspBlock sync, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] and [sync] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

