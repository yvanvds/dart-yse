dsp.PhaseShift
==============

.. code-block:: dart

   class PhaseShift extends DspProcessor

A second-order allpass with a center frequency in Hz and a Q: phaser
stages and phase distortion. The phase turns from 0 at 0 Hz through
-180 degrees at the center frequency to -360 degrees at half the sample
rate.

Mirrors the engine's `YSE::DSP::phaseShift`.

Constructors
------------

.. code-block:: dart

   PhaseShift()

A second-order allpass at 1000 Hz, Q 1.

Properties
----------

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The center frequency in Hz, where the phase has turned by 180 degrees;
1000 by default.

.. code-block:: dart

   double get q

.. code-block:: dart

   set q(double value)

The Q: the higher, the narrower the band over which the phase turns; 1 by
default.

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

   int processSignal(DspBlock input, DspBlock output, {required DspBlock frequency, required DspBlock q, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [frequency] and [q] per sample (one value per sample,
which also updates the matching settings), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

