dsp.PulseTrain
==============

.. code-block:: dart

   class PulseTrain extends DspProcessor

A rectangular pulse train between 0 and 1 with its period in
milliseconds: clocks, gates and rhythmic modulation. Each period is one
cycle; the output is 1 for the first [width] of it, counted from the
[phase] offset.

Mirrors the engine's `YSE::DSP::pulseTrain`.

Constructors
------------

.. code-block:: dart

   PulseTrain()

A pulse train of one pulse per second, half on.

Properties
----------

.. code-block:: dart

   double get interval

.. code-block:: dart

   set interval(double value)

The period in ms; 0 or less stops the train. 1000 by default.

.. code-block:: dart

   double get width

.. code-block:: dart

   set width(double value)

The part of the period at 1, 0..1. 0.5 by default.

.. code-block:: dart

   double get phase

.. code-block:: dart

   set phase(double value)

The onset delay as a fraction of the period, wrapped into 0..1. 0 by
default.

.. code-block:: dart

   bool get deferInterval

.. code-block:: dart

   set deferInterval(bool value)

Whether an interval change waits for the start of the next cycle; off by
default.

Methods
-------

.. code-block:: dart

   void trigger()

Start the on part at the first sample of the next process call.

.. code-block:: dart

   void reset()

Back to the state after construction; keeps the settings.

.. code-block:: dart

   int process(DspBlock output, {DspBlock? onsets, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [onsets]. [onsets] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. [onsets]
gets 1 at every onset sample and 0 elsewhere: a sample at 1 after one at
0, or the first sample after [trigger].

.. code-block:: dart

   int processInterval(DspBlock output, {required DspBlock interval, DspBlock? onsets, int? length})

Produces [length] samples (by default as many as [interval] holds),
reading [interval] per sample (one value per sample), into [output] and
[onsets]. [onsets] is optional: pass it only to read it. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written. A per-sample interval in
ms, at the set width and phase.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock interval, required DspBlock width, required DspBlock phase, DspBlock? onsets, int? length})

Produces [length] samples (by default as many as [interval] holds),
reading [interval], [width] and [phase] per sample (one value per sample),
into [output] and [onsets]. [onsets] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. A
per-sample interval, width and phase.

