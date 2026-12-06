dsp.Round
=========

.. code-block:: dart

   class Round extends DspProcessor

Rounds every sample to a multiple of [step]: 1 to whole numbers, 0.5 to
halves, 12 to octaves of semitones. A step of 0 passes the signal
through. No NaN or infinity leaves the processor.

Mirrors the engine's `YSE::DSP::round`.

Constructors
------------

.. code-block:: dart

   Round({double step = 1, bool nearest = true})

A rounder to multiples of [step], to the nearest one when [nearest]
and down otherwise.

Static methods
--------------

.. code-block:: dart

   static double value(double input, double step, {bool nearest = true})

One sample, without a processor: [input] rounded to a multiple of
[step], the nearest one or the one below.

Properties
----------

.. code-block:: dart

   double get step

.. code-block:: dart

   set step(double value)

The step the samples are rounded to a multiple of; its sign is ignored,
and 0 passes the signal through.

.. code-block:: dart

   bool get nearest

.. code-block:: dart

   set nearest(bool value)

Whether a sample rounds to the nearest multiple (halfway away from zero)
rather than down.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. Rounds against [step].

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock step, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [step] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Rounds against [step] sample by sample; the [step] property keeps the step
that was set.

