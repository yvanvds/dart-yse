dsp.PhaseWrap
=============

.. code-block:: dart

   class PhaseWrap extends DspProcessor

Wraps every sample, an angle in radians, into -pi .. pi by whole turns:
for a phase difference or an accumulated phase. A non-finite input
gives 0.

Mirrors the engine's `YSE::DSP::phaseWrap`.

Constructors
------------

.. code-block:: dart

   PhaseWrap()

A phase wrapper.

Static methods
--------------

.. code-block:: dart

   static double value(double input)

One sample, without a processor: [input] wrapped into -pi .. pi.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

