dsp.FrequencyShifter
====================

.. code-block:: dart

   class FrequencyShifter extends DspProcessor

A single-sideband frequency shifter: moves every frequency of a signal
up or down by the same number of Hz ([shift]). Max's `freqshift~`.

Unlike a pitch shift, harmonics no longer sit at whole multiples of the
fundamental: small shifts give a slow beating or phasing, larger ones
inharmonic, metallic sounds. Each call gives both sidebands: `up`, the
input shifted up, and `down`, shifted down.

Mirrors the engine's `YSE::DSP::frequencyShifter`.

Constructors
------------

.. code-block:: dart

   FrequencyShifter()

A shifter at 0 Hz, which passes the input (through allpasses) to both
outputs.

Properties
----------

.. code-block:: dart

   double get shift

.. code-block:: dart

   set shift(double value)

The shift in Hz, 0 by default; a negative shift swaps the outputs. The
last one set or read by [processShift]. Not finite: ignored.

.. code-block:: dart

   double get phase

The oscillator phase the next sample uses, in 0 .. 1.

Methods
-------

.. code-block:: dart

   ({double up, double down}) processSample(double input)

Runs one sample, [input], through the shifter and returns both
outputs.

.. code-block:: dart

   void clear()

Sets the filter state to 0; the phase runs on.

.. code-block:: dart

   void resetPhase(double phase)

Sets the oscillator phase, in cycles, wrapped into 0 .. 1; at 0 the next
output sample of both outputs is the input through the allpasses.

.. code-block:: dart

   int process(DspBlock input, {DspBlock? up, DspBlock? down, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [up] and [down]. Every output is optional: pass only the
ones you read. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written. [up] gets the input shifted up by [shift], [down] shifted down.

.. code-block:: dart

   int processShift(DspBlock input, {required DspBlock shift, DspBlock? up, DspBlock? down, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [shift] per sample (one value per sample), into [up]
and [down]. Every output is optional: pass only the ones you read. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written. The shift in Hz
comes from [shift]; the last finite value read stays as the setting. [up]
gets the input shifted up, [down] shifted down.

