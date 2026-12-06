dsp.Click
=========

.. code-block:: dart

   class Click extends DspProcessor

An impulse generator: a single-sample impulse, or a short stored
waveform ([setWaveform]), each time it is triggered, and silence
otherwise. An excitation for filters and resonators.

Mirrors the engine's `YSE::DSP::click`.

Constructors
------------

.. code-block:: dart

   Click()

A unit-impulse generator.

Properties
----------

.. code-block:: dart

   int get length

How many samples the waveform has: 1 .. 256.

Methods
-------

.. code-block:: dart

   void setWaveform(List<double> values)

Copies [values] as the waveform, at most 256 of them (the rest is
dropped). An empty list goes back to the unit impulse.

.. code-block:: dart

   double value(int index)

Sample `index` of the waveform, or 0 past its end.

.. code-block:: dart

   void trigger(double scale)

Play the waveform, times `scale`, from the start of the next process call.

.. code-block:: dart

   void reset()

Stop playing and forget a pending trigger. The waveform stays.

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Plays only what [trigger] starts.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock triggers, int? length})

Produces [length] samples (by default as many as [triggers] holds),
reading [triggers] per sample (one value per sample), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written. A block also
triggered at every 0 to non-zero step of `triggers`.

