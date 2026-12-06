dsp.SampleDelay
===============

.. code-block:: dart

   class SampleDelay extends DspProcessor

A delay counted in samples, from none at all (the input passes
unchanged) up to the memory: alignment, short delays, Karplus-Strong.
Max's `delay~`.

Each sample is written before it is read, so nothing can feed the
output back into the input within a block; use a [Comb] or a
[DelayLine] for feedback. [delay] sets the delay in samples (it does
not follow the sample rate), [setDelayMs] in ms (it does). With a
[ramp] a new delay crossfades from the old one instead of jumping.

Mirrors the engine's `YSE::DSP::sampleDelay`.

Constructors
------------

.. code-block:: dart

   SampleDelay({int memory = 512})

A silent delay holding up to [memory] samples (clamped to 11520000, a
minute at 192 kHz). Allocates the line; the delay and the ramp start
at 0.

Properties
----------

.. code-block:: dart

   int get memory

The memory in samples, fixed at construction: the longest [maximumDelay].

.. code-block:: dart

   int get maximumDelay

.. code-block:: dart

   set maximumDelay(int value)

The longest delay in samples, clamped to 0 .. [memory]; the memory by
default. Setting it clears the line.

.. code-block:: dart

   double get delay

.. code-block:: dart

   set delay(double value)

The delay as last set: in samples, or in ms after [setDelayMs]
([isDelayMs]). Setting it sets the delay in whole samples (a fraction is
dropped), clamped to 0 .. [maximumDelay] when used; 0 by default. Not
finite: ignored.

.. code-block:: dart

   bool get isDelayMs

Whether the delay was last set in ms ([setDelayMs]).

.. code-block:: dart

   int get delaySamples

The delay in whole samples the next block heads for, at the live sample
rate and after clamping.

.. code-block:: dart

   double get ramp

.. code-block:: dart

   set ramp(double value)

The crossfade time in ms for a change of delay; 0 (the default) jumps.
Below 0 or not finite: ignored.

.. code-block:: dart

   bool get isRamping

Whether a crossfade is under way.

Methods
-------

.. code-block:: dart

   void setDelayMs(double ms)

Sets the delay in ms, converted at the live sample rate at the start of
every block and rounded to the nearest sample. Not finite: ignored.

.. code-block:: dart

   void clear()

Silences the line.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock delay, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [delay] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The delay in samples comes from [delay], interpolated between whole
samples and clamped to 0 .. [maximumDelay]. It bypasses the ramp and
leaves [delay] alone.

