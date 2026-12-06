dsp.AmpToDb
===========

.. code-block:: dart

   class AmpToDb extends DspProcessor

A linear amplitude to decibels full scale per sample,
`20 * log10(|amplitude|)`: 1 is 0 dB, 0.5 about -6 dB. Silence (and NaN)
gives [floor].

Mirrors the engine's `YSE::DSP::ampToDb`.

Constructors
------------

.. code-block:: dart

   AmpToDb()

An amplitude to decibel converter.

Static accessors
----------------

.. code-block:: dart

   static const double floor

The decibel value of silence, and the lowest one given: -999.

Static methods
--------------

.. code-block:: dart

   static double value(double amplitude)

One sample, without a processor: [amplitude] in dBFS.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

