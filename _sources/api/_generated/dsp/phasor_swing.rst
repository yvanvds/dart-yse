dsp.PhasorSwing
===============

.. code-block:: dart

   class PhasorSwing extends DspProcessor

Splits each cycle of a 0 .. 1 ramp (a `Phasor` output) into two full
ramps of unequal length: swing on a phasor clock. [swing] is the share
of the cycle the first ramp takes.

Mirrors the engine's `YSE::DSP::phasorSwing`.

Constructors
------------

.. code-block:: dart

   PhasorSwing()

A swing of 0.5 (two equal ramps).

Properties
----------

.. code-block:: dart

   double get swing

.. code-block:: dart

   set swing(double value)

The share of the cycle the first ramp takes, clamped to 0.15 .. 0.85; 0.5
by default. Reads the last one set, landed or not.

.. code-block:: dart

   bool get syncUpdate

.. code-block:: dart

   set syncUpdate(bool value)

A new swing waits for the input to wrap. Off by default.

Methods
-------

.. code-block:: dart

   double processSample(double phase)

Runs one sample with the given [phase] and returns the output.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

