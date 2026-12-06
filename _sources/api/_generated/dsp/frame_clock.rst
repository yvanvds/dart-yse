dsp.FrameClock
==============

.. code-block:: dart

   class FrameClock extends DspProcessor

The schedule of a frame-based process over a sample stream: frames of
[size] samples, one starting every [interval] samples, the first
[offset] samples into the stream. Mirrors the engine's
`YSE::DSP::frameClock`.

Counting the stream's samples from 0, frame `m` covers samples
`offset + m * interval` up to `offset + m * interval + size - 1` and is
complete once its last sample has been taken in; whatever the frame
produces starts at the next sample. The clock knows nothing about
blocks: process a block as a few runs, each ending at the next event
([untilFrame] samples until a frame completes, [advance] to move on by
a run of at most that many), so a frame completes at the same sample
whatever the block size. With an [StftAnalysis] and an [StftSynthesis]
it makes a frame loop of your own:

.. code-block:: dart

   var done = 0;
   while (done < block.length) {
     final run = math.min(clock.untilFrame(), block.length - done);
     // write `run` samples into the analysis, read `run` from the synthesis
     if (clock.advance(run)) { /* analyse, change the bins, synthesise */ }
     done += run;
   }

Constructors
------------

.. code-block:: dart

   FrameClock({int size = 512, int interval = 512, int offset = 0})

Frames of [size] samples (at least 1) every [interval] samples (at
least 1), the first [offset] samples in (modulo the interval).

Properties
----------

.. code-block:: dart

   int get size

The frame size, in samples.

.. code-block:: dart

   int get interval

Samples from the start of one frame to the next.

.. code-block:: dart

   int get offset

.. code-block:: dart

   set offset(int value)

Samples into the stream that the first frame starts, 0 to [interval] - 1;
a new offset is taken modulo the interval, and the stream keeps its place.

.. code-block:: dart

   int get position

Where the next sample falls in its period.

Methods
-------

.. code-block:: dart

   int untilFrame()

Samples until the next frame completes, counting the one that completes
it: 1 to the interval.

.. code-block:: dart

   bool advance(int samples)

Moves on by [samples], at most [untilFrame]. Whether those samples
completed a frame.

.. code-block:: dart

   void reset()

Back to the start of the stream.

