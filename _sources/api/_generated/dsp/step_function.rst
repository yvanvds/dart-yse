dsp.StepFunction
================

.. code-block:: dart

   class StepFunction extends DspProcessor

A breakpoint function whose segments are timed by the cycles of an
input ramp: each cycle of a `Phasor` plays one segment, from one value of
the pattern ([setPattern]) to the next. Stepped modulation and pitch
sequences.

Mirrors the engine's `YSE::DSP::stepFunction`.

Constructors
------------

.. code-block:: dart

   StepFunction()

A step function with an empty pattern (output 0).

Properties
----------

.. code-block:: dart

   int get length

The number of values in the pattern in use (not a waiting one).

.. code-block:: dart

   int get lastStep

The step of the last sample processed.

Methods
-------

.. code-block:: dart

   void setBreakpoints(List<double> list, {bool curves = false, double? initial})

Sets the values (and curves) from [list] in line format: `value time`
pairs, or `value time curve` triples with [curves]. [initial], when
given, is a value that comes first.

.. code-block:: dart

   void setPattern(List<double> values)

Sets the breakpoint values, at most 64; the curves are kept. An empty list
clears them.

.. code-block:: dart

   void setCurvePattern(List<double> curves)

Sets one curve per step, -1 .. 1 (0 linear); steps past the list are
linear.

.. code-block:: dart

   void setSyncUpdate(StepFunctionSync mode)

When a new pattern takes effect. [StepFunctionSync.immediate] by default.

.. code-block:: dart

   void step(int n)

Play step `n` (wrapped into the pattern) from the next sample on.

.. code-block:: dart

   void reset()

Back to step 0; a waiting pattern takes effect.

.. code-block:: dart

   double processSample(double phase)

Runs one sample with the given [phase] and returns the output.

.. code-block:: dart

   double processSampleSignal(double phase, double step)

Runs one sample with the given [phase] and [step] and returns the output.
Takes the step from [step] (rounded down, wrapped into the pattern)
instead of counting the wraps of [phase].

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock phase, required DspBlock step, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] and [step] per sample (one value per sample), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written. Takes the step
from [step] (rounded down, wrapped into the pattern) instead of counting
the wraps of [phase].

