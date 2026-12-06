dsp.Stutter
===========

.. code-block:: dart

   class Stutter extends DspProcessor

Records its input all the time and, on a trigger, copies the last
[size] samples into a fragment its outputs replay at the phases they
are given: stutter and glitch effects. Max's `stutter~`.

Mirrors the engine's `YSE::DSP::stutter`.

Constructors
------------

.. code-block:: dart

   Stutter({int capacity = 88200, int outputs = 1})

A stutter with a record buffer of [capacity] samples (1 .. 4194304)
and [outputs] outputs and phases (1 .. 30), both held in range.
Allocates the record buffer.

Properties
----------

.. code-block:: dart

   int get capacity

The samples the record buffer holds, fixed at construction.

.. code-block:: dart

   int get outputs

The outputs (and phases), fixed at construction.

.. code-block:: dart

   int get maxSize

.. code-block:: dart

   set maxSize(int value)

The largest size, at most the capacity. The capacity.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The samples a trigger copies, at most the max size.

.. code-block:: dart

   bool get positive

.. code-block:: dart

   set positive(bool value)

Whether a trigger is a positive edge (the default) rather than a negative
one.

.. code-block:: dart

   int get copyRate

.. code-block:: dart

   set copyRate(int value)

Samples copied per engine block after a trigger; 0 copies at once.

.. code-block:: dart

   double get ampVariation

.. code-block:: dart

   set ampVariation(double value)

The random gain variation, 0 .. 1. 0 by default.

.. code-block:: dart

   double get dropoutChance

.. code-block:: dart

   set dropoutChance(double value)

The chance in percent that a trigger silences the outputs. 0 by default.

.. code-block:: dart

   double get repeatChance

.. code-block:: dart

   set repeatChance(double value)

The chance in percent that a trigger keeps the fragment it has. 0 by
default.

.. code-block:: dart

   int get length

The fragment's length: the size at the last trigger that copied.

.. code-block:: dart

   bool get droppedOut

Whether the last trigger dropped the outputs out.

.. code-block:: dart

   double get gain

The gain the last trigger drew.

.. code-block:: dart

   bool get copying

Whether a copy spread over blocks still runs.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, List<DspBlock?> outputs, {DspBlock? trigger, List<DspBlock?> phases = const [], int? length})

Records [length] samples of [input] (by default all of it), tests
[trigger] for edges (none without it), and plays output k at the
phases of `phases[k]` (0 .. 1 over the fragment; a null entry, or one
past the list, reads phase 0) into `outputs[k]`. Returns the number of
samples written.

.. code-block:: dart

   int processPhase(DspBlock input, List<DspBlock?> outputs, {DspBlock? trigger, DspBlock? phase, int? length})

[process] with one [phase] for every output (phase 0 without it).

.. code-block:: dart

   int copyTo(SampleWriter writer, {int channel = 0, int frame = 0})

Writes the fragment into [channel] from [frame] through [writer]
(Max's `setbuf`). Returns how many samples were written.

.. code-block:: dart

   void seed(int seed)

Restarts the random draws of the gain, the dropouts and the repeats from
[seed].

.. code-block:: dart

   void trigger()

Copy at the first sample of the next block (Max's bang).

.. code-block:: dart

   void clear()

Zero the record buffer and the fragment, stop a copy.

.. code-block:: dart

   Float32List fragment()

The fragment the last trigger copied, [length] samples.

