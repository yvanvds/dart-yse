dsp.Crossover
=============

.. code-block:: dart

   class Crossover extends DspProcessor

A third-order crossover: splits a signal into a lowpass and a highpass
band at one cutoff, 18 dB per octave each, that add back up to a flat
response.

Mirrors the engine's `YSE::DSP::crossover`.

Constructors
------------

.. code-block:: dart

   Crossover()

A crossover.

Properties
----------

.. code-block:: dart

   double get cutoff

.. code-block:: dart

   set cutoff(double value)

The crossover frequency in Hz, clamped to 0 .. 0.49 times the sample rate.
At the cutoff each band is 3 dB down.

Methods
-------

.. code-block:: dart

   ({double lowpass, double highpass}) processSample(double input)

Runs one sample, [input], through the crossover and returns both bands.

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

.. code-block:: dart

   int process(DspBlock input, {DspBlock? lowpass, DspBlock? highpass, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [lowpass] and [highpass]. Every output is optional: pass
only the ones you read. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, {required DspBlock cutoff, DspBlock? lowpass, DspBlock? highpass, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [cutoff] per sample (one value per sample, which also
updates the matching setting), into [lowpass] and [highpass]. Every output
is optional: pass only the ones you read. Every block must hold at least
[length] samples, and an output may be an input block (in place). Returns
the number of samples written.

