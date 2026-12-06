dsp.PhasorWhere
===============

.. code-block:: dart

   class PhasorWhere extends DspProcessor

Reports, in milliseconds, how long ago a 0 .. 1 ramp (a `Phasor`
output) last started its cycle and how long it will take to finish it:
time-aware events inside a cycle.

Mirrors the engine's `YSE::DSP::phasorWhere`.

Constructors
------------

.. code-block:: dart

   PhasorWhere()

A cycle timer.

Methods
-------

.. code-block:: dart

   ({double elapsed, double remaining}) processSample(double phase)

Runs one sample of [phase] and returns the time elapsed in the cycle
and the time left of it, in milliseconds.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, DspBlock? remainingOut, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output] and
[remainingOut]. [remainingOut] is optional: pass it only to read it. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written. The output is the
time elapsed in the cycle in milliseconds; [remainingOut] gets the time
left of it.

