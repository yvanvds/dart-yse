dsp.FrameAverage
================

.. code-block:: dart

   class FrameAverage extends DspProcessor

The running average of every bin over the last [frameCount] frames: a
smoothing in time, bin by bin. MSP's `frameaverage~`; mirrors the
engine's `YSE::DSP::frameAverage`.

Every bin starts at 0, so the first frames come out scaled down, the
first by 1 / [frameCount], and reach the average once that many frames
are in. A run begins a new frame when its [StftFrame.index] differs from
the run before or its first bin is not past the one before. The block
call cuts a stream into frames of [frameSize] samples across blocks (a
[StreamingFft]'s output), or, with [frameSize] 0, of one 128-sample
block each. Capacity and non-finite input as [FrameDelta].

Constructors
------------

.. code-block:: dart

   FrameAverage({int maxFrames = 4, int capacity = _defaultCapacity})

Room to average up to [maxFrames] frames (clamped to 1 .. 256) of
[capacity] bins (clamped to 1 .. 65536); [frameCount] starts at
[maxFrames].

Properties
----------

.. code-block:: dart

   int get capacity

How many bins the processor keeps.

.. code-block:: dart

   int get maxFrames

The most frames [frameCount] can be set to.

.. code-block:: dart

   int get frameCount

.. code-block:: dart

   set frameCount(int value)

The frames averaged, clamped to 1 .. [maxFrames]. A change clears.

.. code-block:: dart

   int get frameSize

.. code-block:: dart

   set frameSize(int value)

The block call's frame length in samples; 0 makes every 128-sample block a
frame.

Methods
-------

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock input, DspBlock output)

One run of bins, as [FrameDelta.processFrame].

.. code-block:: dart

   void clear()

Sets every stored frame to 0: the next frames come out scaled down again,
as at the start. The block call's place in its frame is kept.

.. code-block:: dart

   double value(int bin)

The average of bin `bin` after the last frame; 0 past the capacity.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

