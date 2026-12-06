dsp.FrameSnapshot
=================

.. code-block:: dart

   class FrameSnapshot extends DspProcessor

Keeps the last whole frame of a stream of frames, to be read as values:
a spectrum captured as data. MSP's `framesnap~`; mirrors the engine's
`YSE::DSP::frameSnapshot`.

A run begins a new frame when its [StftFrame.index] differs from the
run before or its first bin is not past the one before. A frame is
complete when its runs have covered bins 0 to `bins - 1` in order; it
then becomes the one [values] reads, and [frames] counts it. A frame
whose runs leave a gap is dropped. Bins past [capacity] are not kept;
a value that is not finite is kept as 0.

Constructors
------------

.. code-block:: dart

   FrameSnapshot({int capacity = _defaultCapacity})

Room for frames of [capacity] bins (clamped to 1 .. 65536).

Properties
----------

.. code-block:: dart

   int get capacity

How many bins of a frame the processor keeps.

.. code-block:: dart

   int get frames

Whole frames taken since construction or clear.

.. code-block:: dart

   int get bins

The bins of the last whole frame, kept or not; 0 before the first.

Methods
-------

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock input)

One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
from [input]. Returns the count.

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken. Each
128-sample block (and a shorter last one) is one whole frame, which
[values] then reads.

.. code-block:: dart

   double value(int bin)

Bin `bin` of the last whole frame; 0 past its size.

.. code-block:: dart

   Float32List values()

The values of the last whole frame, bin k at k: its bins, at most
[capacity] of them; empty before the first.

.. code-block:: dart

   void clear()

Forgets every frame: [frames] and [values] are empty, and a frame being
taken is dropped.

