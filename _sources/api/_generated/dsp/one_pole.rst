dsp.OnePole
===========

.. code-block:: dart

   class OnePole extends DspProcessor

A single-pole lowpass, 6 dB per octave: gentle smoothing and tone
control.

Mirrors the engine's `YSE::DSP::onePole`.

Constructors
------------

.. code-block:: dart

   OnePole()

A one-pole lowpass.

Properties
----------

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The cutoff, read as [mode] says (in Hz by default). Non-finite: ignored.

.. code-block:: dart

   FrequencyMode get mode

.. code-block:: dart

   set mode(FrequencyMode value)

How [frequency] is read; [FrequencyMode.hz] by default.

Methods
-------

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock frequency, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [frequency] per sample (one value per sample, which
also updates the matching setting), into [output]. Every block must hold
at least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. The frequency is taken from the
first sample of each 128-sample block of `frequency`, as the engine reads
a signal frequency.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

