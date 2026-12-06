dsp.Reson
=========

.. code-block:: dart

   class Reson extends DspProcessor

A constant-gain resonant bandpass with a gain, a center frequency in Hz
and a Q: formants, modal synthesis, resonators. The gain at the center
frequency is exactly [gain], whatever the frequency and the Q. A new
reson's [frequency] is 0, which passes nothing: set it first.

Mirrors the engine's `YSE::DSP::reson`.

Constructors
------------

.. code-block:: dart

   Reson()

A resonant bandpass.

Properties
----------

.. code-block:: dart

   double get gain

.. code-block:: dart

   set gain(double value)

The gain at the center frequency, exactly, whatever the frequency and the
Q. Any finite number, negative included.

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The center frequency in Hz, as set; the filter reads it clamped to 0 ..
half the sample rate. Non-finite: ignored.

.. code-block:: dart

   double get q

.. code-block:: dart

   set q(double value)

The Q (the center frequency over the bandwidth), as set; the filter reads
it clamped to 0.01 .. 10000.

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

   int processSignal(DspBlock input, DspBlock output, {required DspBlock gain, required DspBlock frequency, required DspBlock q, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [gain], [frequency] and [q] per sample (one value per
sample, which also updates the matching settings), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

