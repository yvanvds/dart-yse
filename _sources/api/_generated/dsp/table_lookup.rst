dsp.TableLookup
===============

.. code-block:: dart

   class TableLookup extends DspProcessor

A [SampleBuffer] as a table at signal rate, read by index, stepped by
triggers or drawn at random in proportion to its values: Max's
`table`, at signal rate.

Mirrors the engine's `YSE::DSP::tableLookup`.

Constructors
------------

.. code-block:: dart

   TableLookup()

An unbound lookup of channel 0, [TableMode.lookup], no interpolation,
0 outside the table.

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel of the buffer the table is, from 0; 0 by default.

.. code-block:: dart

   TableInterp get interp

.. code-block:: dart

   set interp(TableInterp value)

How the table is read between two entries; [TableInterp.none] by default.

.. code-block:: dart

   TableExtend get extend

.. code-block:: dart

   set extend(TableExtend value)

What the table reads outside its length; [TableExtend.zero] by default.

.. code-block:: dart

   TableMode get mode

.. code-block:: dart

   set mode(TableMode value)

What the input is: an index, or triggers that step or draw the position;
[TableMode.lookup] by default.

.. code-block:: dart

   TableTrigger get trigger

.. code-block:: dart

   set trigger(TableTrigger value)

What counts as a trigger in [TableMode.increment] and [TableMode.random];
[TableTrigger.rising] by default.

.. code-block:: dart

   bool get hasInputMap

Whether an input map ([setInputMap]) is set.

.. code-block:: dart

   bool get hasOutputScale

Whether an output scale ([setOutputScale]) is set.

.. code-block:: dart

   int get range

.. code-block:: dart

   set range(int value)

The value range the output scale maps from; below 1 is 1. 128 by default.

.. code-block:: dart

   bool get signedRange

.. code-block:: dart

   set signedRange(bool value)

Whether the value range is -range .. range rather than 0 .. range - 1; off
by default.

.. code-block:: dart

   double get position

The position, as a table index.

Methods
-------

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   void setInputMap(double lo, double hi)

Scale the input range `lo` .. `hi` to the table's length; equal ends, or
one not finite, clear it.

.. code-block:: dart

   void clearInputMap()

Clears the input map: the input is a table index again.

.. code-block:: dart

   void setOutputScale(double lo, double hi)

Scale the table's value range to `lo` .. `hi`; equal ends, or one not
finite, clear it.

.. code-block:: dart

   void clearOutputScale()

Clears the output scale: the table's values come out as they are.

.. code-block:: dart

   void seed(int seed)

Restart the random draws.

.. code-block:: dart

   void setValue(double value)

A number for the input while no signal drives it: the position in
[TableMode.lookup], a trigger test in [TableMode.increment] and
[TableMode.random]. Reads the bound buffer.

.. code-block:: dart

   void goTo(double index)

Where the next [next] or [prev] goes from, read itself rather than stepped
to.

.. code-block:: dart

   void next()

Step the position one entry up (past the end to the start).

.. code-block:: dart

   void prev()

Step the position one entry down (below 0 to the end).

.. code-block:: dart

   void draw()

Make the position an entry drawn at random, in proportion to its value.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. In [TableMode.lookup] [input] is an index per sample; in
the other modes it holds triggers.

.. code-block:: dart

   int processPosition(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
With no input signal: every sample is the table at the [position].

.. code-block:: dart

   double read(double index)

One sample: the table at [index] (no input map) through the interpolation,
the out-of-range rule and the output scale.

