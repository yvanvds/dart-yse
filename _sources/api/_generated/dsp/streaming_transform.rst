dsp.StreamingTransform
======================

.. code-block:: dart

   abstract class StreamingTransform extends DspProcessor

The shared part of [StreamingFft] and [StreamingInverseFft]: a complex
Fourier transform of successive frames of a stream, put out as a
stream. Mirrors the engine's `YSE::DSP::streamingTransform`.

**Framing.** Frames of [size] samples (a power of two, 16 to 65536), one
every [interval] samples (a power of two, at least the size), the first
[offset] samples into the stream, on a [FrameClock]'s schedule. The real
and imaginary inputs are taken in at positions 0 .. [size] - 1 of each
period; with an interval above the size, the samples after them are
not used.

**Output.** The sample after a frame's last one, the frame is
transformed and put out over the next [size] samples: sample `k` of the
output period is bin `k` (or, inverse, time sample `k`), the real part
on `realOut`, the imaginary part on `imaginaryOut`, and `syncOut` is
`k`. Outside an output period all three are 0. So the output lags the
input by [latency], one frame. The transform runs at the exact sample its
frame completes, so the output does not depend on the block size.

**Scaling.** Neither direction scales: a frame put through a
[StreamingFft] and then a [StreamingInverseFft] comes back [size] times
larger (and two frames later).

Static accessors
----------------

.. code-block:: dart

   static const dynamic defaultSize

The frame size of a default transform.

.. code-block:: dart

   static const dynamic minimumSize

The smallest frame size.

.. code-block:: dart

   static const dynamic maximumSize

The largest frame size.

.. code-block:: dart

   static const dynamic maximumInterval

The largest interval.

Static methods
--------------

.. code-block:: dart

   static int fitSize(int size)

A frame size as the transforms fit it: the power of two at or above
[size], from [minimumSize] to [maximumSize].

.. code-block:: dart

   static int fitInterval(int interval, int size)

An interval as the transforms fit it for frames of [size] (already
fitted): the power of two at or above [interval], from [size] to
[maximumInterval]; 0 means the size.

Properties
----------

.. code-block:: dart

   int get size

The frame size, in samples: a power of two, 16 to 65536.

.. code-block:: dart

   int get interval

Samples from the start of one frame to the next: a power of two, at least
the size.

.. code-block:: dart

   int get offset

.. code-block:: dart

   set offset(int value)

Samples into the stream that the first frame starts, 0 to [interval] - 1
(MSP's phase); a new offset is taken modulo the interval and moves the
frames along the stream from now on.

.. code-block:: dart

   int get latency

Samples from a frame's first input to its first output: the size.

Methods
-------

.. code-block:: dart

   void reset()

Back to the start: the frame and the output cleared, the next sample is
sample 0 of the stream.

.. code-block:: dart

   int process({required DspBlock real, DspBlock? imaginary, required DspBlock realOut, DspBlock? imaginaryOut, DspBlock? syncOut, int? length})

Produces [length] samples (by default as many as [real] holds), reading
[real] and [imaginary] per sample (one value per sample), into [realOut],
[imaginaryOut] and [syncOut]. [imaginaryOut] and [syncOut] are optional:
pass only the ones you read. [imaginary] is optional: leave it out for
none. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written.

