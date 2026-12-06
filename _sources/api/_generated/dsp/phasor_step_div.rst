dsp.PhasorStepDiv
=================

.. code-block:: dart

   class PhasorStepDiv extends DspProcessor

A fresh 0 .. 1 ramp for each step of a stepped function: per-step
envelopes in a sequence. Driven by an input ramp ([process]) or free
running in milliseconds ([processFree]).

Mirrors the engine's `YSE::DSP::phasorStepDiv`.

Constructors
------------

.. code-block:: dart

   PhasorStepDiv()

A step divider with no pattern.

Properties
----------

.. code-block:: dart

   int get patternLength

The number of steps in the last pattern set, landed or not.

.. code-block:: dart

   bool get loop

.. code-block:: dart

   set loop(bool value)

Free running: start again at the end of the sequence. Off by default.

.. code-block:: dart

   bool get syncUpdate

.. code-block:: dart

   set syncUpdate(bool value)

A new pattern waits for a wrap, or for a free-running sequence to end or
restart. Off by default.

.. code-block:: dart

   bool get isRunning

Free running: whether a sequence plays.

Methods
-------

.. code-block:: dart

   void setBreakpoints(List<double> list, {bool curves = false})

Sets the step times from [list] in line format: `value time` pairs, or
`value time curve` triples with [curves]. An incomplete last group is
dropped.

.. code-block:: dart

   ({double output, double index}) processSample(double phase)

Runs one sample of [phase] and returns the output and the number of
the step playing.

.. code-block:: dart

   ({double output, double index}) processFreeSample()

Runs one free-running sample and returns the output and the number of
the step playing.

.. code-block:: dart

   void setPattern(List<double> times)

Sets the step times as they are. An empty list clears them.

.. code-block:: dart

   void setOnsets(List<double> offsets)

Sets the step times from the moments the steps end. An empty list clears
them.

.. code-block:: dart

   double time(int index)

Time [index] of the last pattern set; 0 past the end.

.. code-block:: dart

   void start()

Free running: play from the first step, from the next sample on.

.. code-block:: dart

   void step(int n)

Free running: play from the start of step `n` (clamped).

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, DspBlock? indexOut, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output] and [indexOut].
[indexOut] is optional: pass it only to read it. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. Driven by the [phase] ramp.
[indexOut] gets the number of the step playing.

.. code-block:: dart

   int processFree(DspBlock output, {DspBlock? indexOut, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [indexOut]. [indexOut] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. Free
running, in milliseconds. A length that is not a multiple of 128 ends with
per-sample steps, identical to a block's. [indexOut] gets the number of
the step playing.

