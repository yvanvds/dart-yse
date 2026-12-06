dsp.Lores
=========

.. code-block:: dart

   class Lores extends DspProcessor

A two-pole resonant lowpass, 12 dB per octave, with a cutoff in Hz and a
resonance from 0 (no peak) to 1: the classic synth filter. Its gain at
0 Hz is exactly 1.

Mirrors the engine's `YSE::DSP::lores`.

Constructors
------------

.. code-block:: dart

   Lores()

A resonant lowpass.

Properties
----------

.. code-block:: dart

   double get cutoff

.. code-block:: dart

   set cutoff(double value)

The cutoff in Hz, as set; the filter reads it clamped to 0 .. half the
sample rate. A cutoff of 0 passes nothing. Non-finite: ignored.

.. code-block:: dart

   double get resonance

.. code-block:: dart

   set resonance(double value)

The resonance, as set: 0 (no peak, the flat Butterworth response) .. 1 (a
sharp, ringing peak at the cutoff). The filter reads it clamped to 0 ..
0.999.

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

   int processSignal(DspBlock input, DspBlock output, {required DspBlock cutoff, required DspBlock resonance, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [cutoff] and [resonance] per sample (one value per
sample, which also updates the matching settings), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

