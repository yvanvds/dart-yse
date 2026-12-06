dsp.DbToAmp
===========

.. code-block:: dart

   class DbToAmp extends DspProcessor

Decibels full scale to a linear amplitude per sample, `10^(db / 20)`:
0 dB is 1. [AmpToDb.floor] or below (and NaN) gives 0.

Mirrors the engine's `YSE::DSP::dbToAmp`.

Constructors
------------

.. code-block:: dart

   DbToAmp()

A decibel to amplitude converter.

Static methods
--------------

.. code-block:: dart

   static double value(double db)

One sample, without a processor: [db] as an amplitude.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

