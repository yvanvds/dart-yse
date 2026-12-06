dsp.StateVariableFilter
=======================

.. code-block:: dart

   class StateVariableFilter extends DspProcessor

A two-pole state-variable filter that produces a lowpass, a highpass, a
bandpass and a notch output at once, from one center frequency and one
resonance.

Mirrors the engine's `YSE::DSP::stateVariableFilter`.

Constructors
------------

.. code-block:: dart

   StateVariableFilter()

A state-variable filter.

Properties
----------

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The center frequency, read as [mode] says, within 0 .. a quarter of the
sample rate.

.. code-block:: dart

   double get resonance

.. code-block:: dart

   set resonance(double value)

The resonance: 0 (no peak) .. 1 (the sharpest), clamped.

.. code-block:: dart

   FrequencyMode get mode

.. code-block:: dart

   set mode(FrequencyMode value)

How [frequency] is read; [FrequencyMode.hz] by default.

Methods
-------

.. code-block:: dart

   ({double lowpass, double highpass, double bandpass, double notch}) processSample(double input)

Runs one sample, [input], through the filter and returns all four
outputs.

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

.. code-block:: dart

   int process(DspBlock input, {DspBlock? lowpass, DspBlock? highpass, DspBlock? bandpass, DspBlock? notch, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [lowpass], [highpass], [bandpass] and [notch]. Every
output is optional: pass only the ones you read. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock input, {required DspBlock frequency, required DspBlock resonance, DspBlock? lowpass, DspBlock? highpass, DspBlock? bandpass, DspBlock? notch, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [frequency] and [resonance] per sample (one value per
sample, which also updates the matching settings), into [lowpass],
[highpass], [bandpass] and [notch]. Every output is optional: pass only
the ones you read. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written.

