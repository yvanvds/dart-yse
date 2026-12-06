dsp.FrameAccumulate
===================

.. code-block:: dart

   class FrameAccumulate extends DspProcessor

A running sum of every bin over successive frames: `out = previous +
in`, bin by bin, the running phase of a phase vocoder given successive
phase deviations. MSP's `frameaccum~`, the counterpart of
[FrameDelta]; mirrors the engine's `YSE::DSP::frameAccumulate`.

Every bin starts at 0, so a [FrameAccumulate] after a [FrameDelta]
gives the frames back. With [wrap] on, every sum is wrapped into
-pi .. pi and kept wrapped, so a phase that keeps advancing loses no
precision. Runs of bins, the capacity and non-finite input as
[FrameDelta].

Constructors
------------

.. code-block:: dart

   FrameAccumulate({int capacity = _defaultCapacity, bool wrap = false})

Room for frames of [capacity] bins (clamped to 1 .. 65536), the sums
wrapped into -pi .. pi when [wrap] is set.

Properties
----------

.. code-block:: dart

   int get capacity

How many bins the processor keeps.

.. code-block:: dart

   bool get wrap

.. code-block:: dart

   set wrap(bool value)

Whether the sums are wrapped into -pi .. pi, from the next run on.

Methods
-------

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock input, DspBlock output)

One run of bins, as [FrameDelta.processFrame].

.. code-block:: dart

   void clear()

Sets every sum to 0.

.. code-block:: dart

   double value(int bin)

The sum of bin `bin` after the last frame; 0 past the capacity.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. Each 128-sample block (and a shorter last one) is one
whole frame: sample i added to the sum of sample i of the blocks before.

