dsp.Normalize
=============

.. code-block:: dart

   class Normalize extends DspProcessor

Normalizes a signal in real time: scales every sample by the target
[amplitude] over the largest input magnitude so far, the [peak]. MSP's
`normalize~`.

Each sample first updates the peak and is then scaled, so the output
never exceeds the amplitude in magnitude and the sample that sets a new
peak comes out at exactly the amplitude. The peak only rises: a quieter
passage after a loud one stays quiet, until [reset].

Mirrors the engine's `YSE::DSP::normalize`.

Constructors
------------

.. code-block:: dart

   Normalize()

A normalizer to amplitude 1, its peak at the minimum.

Properties
----------

.. code-block:: dart

   double get amplitude

.. code-block:: dart

   set amplitude(double value)

The amplitude the peak is scaled to; 1 by default. A negative one inverts
the signal. Not finite: ignored.

.. code-block:: dart

   double get peak

.. code-block:: dart

   set peak(double value)

The largest input magnitude so far, at least 0.000001. Setting it sets the
peak to the magnitude of the value (0 starts over, as [reset]); a higher
input raises it again. Not finite: ignored.

Methods
-------

.. code-block:: dart

   void reset()

Sets the peak back to its minimum, as after construction. The amplitude
stays.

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

   int processSignal(DspBlock input, DspBlock output, {required DspBlock amplitude, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [amplitude] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The amplitude comes from [amplitude]; the last value read stays as the
setting.

