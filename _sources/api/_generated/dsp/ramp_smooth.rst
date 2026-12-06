dsp.RampSmooth
==============

.. code-block:: dart

   class RampSmooth extends DspProcessor

Linear smoothing: the output ramps to each new input value over a set
number of samples, with separate lengths up and down.

Mirrors the engine's `YSE::DSP::rampSmooth`.

Constructors
------------

.. code-block:: dart

   RampSmooth()

A linear smoother.

Properties
----------

.. code-block:: dart

   double get up

.. code-block:: dart

   set up(double value)

The ramp-up length in samples.

.. code-block:: dart

   double get down

.. code-block:: dart

   set down(double value)

The ramp-down length in samples.

.. code-block:: dart

   double get value

The current output.

Methods
-------

.. code-block:: dart

   void setRamp(double samples)

Both lengths at once.

.. code-block:: dart

   void reset()

Sets the output, and the value it heads for, to 0.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock up, required DspBlock down, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [up] and [down] per sample (one value per sample, which
also updates the matching settings), into [output]. Every block must hold
at least [length] samples, and an output may be an input block (in place).
Returns the number of samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

