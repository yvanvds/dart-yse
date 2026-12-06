dsp.BlRect
==========

.. code-block:: dart

   class BlRect extends DspProcessor

An antialiased pulse wave between -1 and 1 with a variable width:
a square wave at width 0.5, thinner pulses towards 0 or 1, and
pulse-width modulation when the width is swept. The width is wrapped
into 0 .. 1; at 0 the output is a constant -1.

Mirrors the engine's `YSE::DSP::blRect`.

Constructors
------------

.. code-block:: dart

   BlRect()

A square wave at phase 0.

Properties
----------

.. code-block:: dart

   double get width

.. code-block:: dart

   set width(double value)

The pulse width used while none is passed per sample. 0.5 by default.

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
per-sample frequency at the set width.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, required DspBlock width, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] and [width] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written. A
per-sample frequency and width.

.. code-block:: dart

   int processSync(DspBlock output, {required DspBlock frequency, required DspBlock width, required DspBlock sync, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency], [width] and [sync] per sample (one value per sample),
into [output]. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written.

