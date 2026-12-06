dsp.PlotData
============

.. code-block:: dart

   class PlotData extends DspProcessor

The data and axes of a 2-D plot of [plots] subplots: values a host
sets ([setValues]) or signal frames it collects ([process]), and the
axes they are drawn on. Nothing reaches the reader until [publish].

[acquire] and [held] are the reader side: they copy a published frame
into a [PlotFrame], the value class a patcher's `~plot` reads into, and
never wait for the writer.

Mirrors the engine's `YSE::DSP::plotData`.

Constructors
------------

.. code-block:: dart

   PlotData({int plots = 1, int capacity = 4096})

A plot of [plots] subplots (1 .. 16), each storing up to [capacity]
values (1 .. 4096). Publishes the first frame.

Properties
----------

.. code-block:: dart

   int get plots

The subplots, fixed at construction.

.. code-block:: dart

   int get capacity

The most values a subplot stores, fixed at construction.

.. code-block:: dart

   int get points

.. code-block:: dart

   set points(int value)

The values each subplot shows, clamped to 1 .. [capacity]; 4 (or the
capacity when that is smaller) by default.

.. code-block:: dart

   int get frameSize

.. code-block:: dart

   set frameSize(int value)

The samples a signal frame ([process]) takes in; 0 (the default) is
[points].

.. code-block:: dart

   double get frameRate

.. code-block:: dart

   set frameRate(double value)

The signal frames a second, 0.1 .. 1000; 15 by default. NaN is ignored.

.. code-block:: dart

   int get frames

How many frames have been published.

Methods
-------

.. code-block:: dart

   bool setValues(int plot, List<double> values, {int from = 0})

Writes [values] into subplot [plot] from point [from] on. False,
changing nothing, for a plot past [plots].

.. code-block:: dart

   PlotAxis domain(int plot)

The horizontal axis of subplot [plot]; the default (0 .. 1, linear)
outside the plot.

.. code-block:: dart

   PlotAxis range(int plot)

The vertical axis of subplot [plot]; the default (-1 .. 1, linear)
outside the plot.

.. code-block:: dart

   int process(int plot, DspBlock input, {int? length})

Collects [length] samples of [input] (by default all of it) into the
signal frames of subplot [plot]: every [frameSize] samples, at
[frameRate], become its values. Returns the number of samples taken,
0 for a plot past [plots].

.. code-block:: dart

   int processBuffer(int plot, SampleReader reader, int samples)

Runs [samples] samples of subplot [plot]'s frame clock, reading its
region ([setRegion]) of the buffer [reader] reads into its values
when a frame is due. The buffer is read afresh every 128-sample block.
An empty or unbound buffer, or a channel it lacks, reads 0. Returns
[samples], or 0 for a plot past [plots].

.. code-block:: dart

   PlotFrame acquire()

Reader side: takes the newest published frame (or keeps the one held
when none is newer) and returns it.

.. code-block:: dart

   PlotFrame held()

Reader side: the frame the last [acquire] took, without taking a
newer one.

.. code-block:: dart

   double value(int plot, int index)

Stored value [index] of subplot [plot], unfiltered; 0 outside the plot.

.. code-block:: dart

   void setDomain(int plot, {required double start, required double end, required PlotScale scale})

Sets the horizontal axis of subplot [plot]; NaN leaves an end as it is.

.. code-block:: dart

   void setRange(int plot, {required double start, required double end, required PlotScale scale})

Sets the vertical axis of subplot [plot]; NaN leaves an end as it is.

.. code-block:: dart

   double xOrigin(int plot)

Where the vertical axis of subplot [plot] crosses the horizontal one.

.. code-block:: dart

   void setXOrigin(int plot, double value)

Sets what [xOrigin] reads for `plot` to `value`.

.. code-block:: dart

   double yOrigin(int plot)

Where the horizontal axis of subplot [plot] crosses the vertical one.

.. code-block:: dart

   void setYOrigin(int plot, double value)

Sets what [yOrigin] reads for `plot` to `value`.

.. code-block:: dart

   PlotFilter filter(int plot)

Whether subplot [plot] shows its values as they are or in decibels;
[PlotFilter.none] by default.

.. code-block:: dart

   void setFilter(int plot, PlotFilter filter)

Sets what [filter] reads for `plot` to `filter`.

.. code-block:: dart

   void setRegion(int plot, int channel, double startMs, double endMs)

Sets the part of a sample buffer subplot [plot] shows: [channel] from
[startMs], up to [endMs] when that is past the start, else to the end of
the buffer, at the buffer's own rate.

.. code-block:: dart

   int regionChannel(int plot)

The buffer channel subplot [plot] shows ([setRegion]).

.. code-block:: dart

   double regionStart(int plot)

Where in the buffer subplot [plot] starts, in ms ([setRegion]).

.. code-block:: dart

   double regionEnd(int plot)

Where in the buffer subplot [plot] ends, in ms ([setRegion]).

.. code-block:: dart

   void restart(int plot)

Drops the signal frame of subplot [plot] being collected.

.. code-block:: dart

   bool publish()

Publishes the subplots for [acquire] when anything changed since the last
publish; returns whether it did.

