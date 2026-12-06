dsp.Slide
=========

.. code-block:: dart

   class Slide extends DspProcessor

A logarithmic slide: the output moves towards the input by a fraction of
the distance each sample, with separate amounts up and down. Envelope
following and portamento.

Mirrors the engine's `YSE::DSP::slide`.

Constructors
------------

.. code-block:: dart

   Slide()

A slide.

Properties
----------

.. code-block:: dart

   double get up

.. code-block:: dart

   set up(double value)

The slide-up amount in samples (used while the input is above the output).

.. code-block:: dart

   double get down

.. code-block:: dart

   set down(double value)

The slide-down amount in samples.

.. code-block:: dart

   double get value

The current output.

Methods
-------

.. code-block:: dart

   void reset()

Sets the output to 0.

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

