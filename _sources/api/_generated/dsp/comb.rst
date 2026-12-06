dsp.Comb
========

.. code-block:: dart

   class Comb extends DspProcessor

A comb filter with a feedforward and a feedback path, each with its own
delay: flanging, Karplus-Strong strings, resonators.

Each sample is `y(n) = a x(n) + b x(n - F) + c y(n - B)`, with `a` the
[gain], `b` the [feedforward] gain, `c` the [feedback] gain, and `F` and
`B` the [feedforwardDelay] and [feedbackDelay] in samples. With `c` 0
it is a feedforward comb; with `b` 0 a feedback comb whose peaks ring at
multiples of `1 / B` and decay by `c` per echo. [setDelay] sets both
delays, as Max's `comb~`; [processTeeth] reads them apart, as `teeth~`.

The delays are in ms, follow the live sample rate and are read with
linear interpolation. Every delay and gain starts at 0, so a new comb
is silent until a gain is set. A setting that is not finite is ignored.

Mirrors the engine's `YSE::DSP::comb`.

Constructors
------------

.. code-block:: dart

   Comb({double maximumDelay = 10, int highestSampleRate = 192000})

A silent comb whose delays reach [maximumDelay] ms (clamped to 0 ..
60000; not finite: the default) at sample rates up to
[highestSampleRate]. Allocates both delay lines.

Properties
----------

.. code-block:: dart

   double get feedforwardDelay

.. code-block:: dart

   set feedforwardDelay(double value)

The delay of the feedforward path in ms, clamped to one sample ..
[capacity] when used; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get feedbackDelay

.. code-block:: dart

   set feedbackDelay(double value)

The delay of the feedback path in ms, clamped to one sample .. [capacity]
when used; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get gain

.. code-block:: dart

   set gain(double value)

The gain `a` of the direct input; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get feedforward

.. code-block:: dart

   set feedforward(double value)

The gain `b` of the delayed input; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get feedback

.. code-block:: dart

   set feedback(double value)

The gain `c` of the delayed output, clamped to -1 .. 1; 0 by default. At 1
or -1 the comb rings until [clear]. Not finite: ignored.

.. code-block:: dart

   double get maximumDelay

The maximum delay in ms, fixed at construction.

.. code-block:: dart

   double get capacity

The longest delay in ms at the live sample rate: [maximumDelay], or less
above the sample rate the memory was sized for.

.. code-block:: dart

   double get feedforwardSamples

The feedforward delay in samples at the live sample rate, after clamping.

.. code-block:: dart

   double get feedbackSamples

The feedback delay in samples at the live sample rate, after clamping.

Methods
-------

.. code-block:: dart

   void setDelay(double ms)

Sets [feedforwardDelay] and [feedbackDelay] to [ms], as Max's `comb~` has
one delay for both.

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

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

   int processSignals(DspBlock input, DspBlock output, {required DspBlock delay, required DspBlock gain, required DspBlock feedforward, required DspBlock feedback, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [delay], [gain], [feedforward] and [feedback] per
sample (one value per sample), into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. Both delays come from [delay] (ms),
as Max's `comb~` reads them. The signals also set the settings: the last
values read stay.

.. code-block:: dart

   int processTeeth(DspBlock input, DspBlock output, {required DspBlock feedforwardDelay, required DspBlock feedbackDelay, required DspBlock gain, required DspBlock feedforward, required DspBlock feedback, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [feedforwardDelay], [feedbackDelay], [gain],
[feedforward] and [feedback] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The two delays (ms) read apart, as Max's `teeth~` reads them. The signals
also set the settings: the last values read stay.

