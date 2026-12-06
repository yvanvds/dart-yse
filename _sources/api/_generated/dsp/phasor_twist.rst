dsp.PhasorTwist
===============

.. code-block:: dart

   class PhasorTwist extends DspProcessor

Bends a linear 0 .. 1 ramp (a `Phasor` output) into an exponential
curve: accelerating or decelerating clocks and curved envelopes.

Mirrors the engine's `YSE::DSP::phasorTwist`.

Constructors
------------

.. code-block:: dart

   PhasorTwist()

A twist with curve 0 (the ramp unchanged).

Properties
----------

.. code-block:: dart

   double get curve

.. code-block:: dart

   set curve(double value)

The curvature, -1 .. 1; 0 (linear) by default. Reads the last one set,
landed or not.

.. code-block:: dart

   bool get shapeMode

.. code-block:: dart

   set shapeMode(bool value)

Falling ramps are bent like rising ones. On by default.

.. code-block:: dart

   bool get syncUpdate

.. code-block:: dart

   set syncUpdate(bool value)

A new curve waits for the ramp to wrap or turn. Off by default.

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

