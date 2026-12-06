dsp.Stft
========

.. code-block:: dart

   class Stft extends DspProcessor

A short-time Fourier transform: a stream cut into overlapping windowed
frames, each transformed, handed to a callback that may change its
bins, transformed back and overlap-added into the output. The engine of
every frequency-domain effect, and what a patch's `~pfft` runs a
subpatch on. Mirrors the engine's `YSE::DSP::stft`.

.. code-block:: dart

   final fx = dsp.Stft(size: 1024, overlap: 4);
   fx.process(input, output, onFrame: (frame) {
     final re = frame.real!.samples, im = frame.imaginary!.samples;
     for (var i = 0; i < frame.count; i++) {
       if (re[i] * re[i] + im[i] * im[i] < 1) re[i] = im[i] = 0; // a gate
     }
   });


**Framing.** Frames of [size] samples (a power of two, 16 to 65536), one
every [hop] = [size] / [overlap] samples, the first [offset] samples in.
A frame is analysed, handed to the callback and synthesised at the exact
sample it completes, so several frames can complete in one call, or
none, and the output does not depend on the block size.

**Latency.** The output lags the input by [latency], the size: with an
unchanged spectrum the output is the input exactly, [size] samples
later.

**The callback** gets an [StftFrame] over the whole spectrum, [bins]
bins (first bin 0), and may change the bins in place. See [process] for
the thread it runs on and what it must not do.

Not wrapped: the engine's `analysis()` and `synthesis()` accessors. For a
frame loop of your own (several inputs or outputs on one clock), run an
[StftAnalysis] and an [StftSynthesis] on a [FrameClock].

Constructors
------------

.. code-block:: dart

   Stft({int size = 512, int overlap = 4, bool fullSpectrum = false, int offset = 0})

Frames of [size] samples ([fitSize]), [overlap] times overlapped
([fitOverlap]), the first [offset] samples in (modulo the hop), Hann
windows on both sides; [fullSpectrum] hands the callback every bin
rather than DC to Nyquist.

Static accessors
----------------

.. code-block:: dart

   static const dynamic defaultSize

The frame size of a default transform.

.. code-block:: dart

   static const dynamic defaultOverlap

The overlap of a default transform.

.. code-block:: dart

   static const dynamic minimumSize

The smallest frame size.

.. code-block:: dart

   static const dynamic maximumSize

The largest frame size.

Static methods
--------------

.. code-block:: dart

   static int fitSize(int size)

A frame size as the transform fits it: the power of two at or above
[size], from [minimumSize] to [maximumSize].

.. code-block:: dart

   static int fitOverlap(int overlap, int size)

An overlap as the transform fits it for frames of [size] (fitted): the
power of two at or above [overlap], from 1 to the size.

.. code-block:: dart

   static double windowValue(StftWindow window, int n, int size)

Sample [n] (modulo [size]) of a periodic [window] of [size] samples:
the shape at `n / size` of a period, the form whose overlapped copies
sum to a constant.

.. code-block:: dart

   static void fillWindow(StftWindow window, DspBlock output, {int? size})

Writes a whole [window] of [size] samples (by default as many as
[output] holds) into [output].

Properties
----------

.. code-block:: dart

   int get size

The frame size, in samples: a power of two, 16 to 65536.

.. code-block:: dart

   int get hop

Samples from one frame to the next: [size] / [overlap].

.. code-block:: dart

   int get overlap

How many times the frames overlap.

.. code-block:: dart

   int get offset

.. code-block:: dart

   set offset(int value)

Samples into the stream that the first frame starts, 0 to [hop] - 1; a new
offset is taken modulo the hop and moves the frames along the stream from
now on.

.. code-block:: dart

   int get bins

The bins of a frame the callback gets: [size] / 2 + 1 (DC to Nyquist), or
all [size] with the full spectrum.

.. code-block:: dart

   bool get isFullSpectrum

Whether a frame holds every bin rather than DC to Nyquist.

.. code-block:: dart

   int get latency

Samples from a sample's input to its output: the size.

.. code-block:: dart

   int get frames

Frames completed since construction or reset.

.. code-block:: dart

   StftWindow get analysisWindow

The analysis window.

.. code-block:: dart

   StftWindow get synthesisWindow

The synthesis window.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length, void Function(StftFrame frame)? onFrame})

Runs [length] samples of [input] (by default all of it) through the
transform, into [output] (which may be [input]); returns the number of
samples written. [onFrame] is called for every frame that completes in
the call, with the frame's spectrum, which it may change in place;
without it every frame passes on unchanged.

**The callback runs on this isolate's thread, synchronously, inside
this call**, once per completed frame, before [process] returns: the
engine calls it from within `yse_dsp_stft_process` on the calling
thread. Its [StftFrame], and the blocks [StftFrame.real] and
[StftFrame.imaginary] over the engine's spectrum, are valid only
during the callback: do not keep them. The callback is the hot path
(a 512-sample, 4-times-overlapped transform calls it 375 times a
second at 48 kHz) and should do its work in place, without awaiting
anything. It must not call [process] or [dispose] on this transform
(both throw [StateError]); other processors, such as the frame
classes and shifters, may run on its frame.

When [onFrame] throws, the rest of the call's frames pass on unchanged
and the error is rethrown once the engine returns.

.. code-block:: dart

   void dispose()

Frees the native transform and its callback. Throws [StateError] from
within its own frame callback.

.. code-block:: dart

   void setWindow(StftWindow analysis, StftWindow synthesis)

The [analysis] and [synthesis] windows, from the next frame; Hann on both
sides by default.

.. code-block:: dart

   void reset()

Back to the start: the input, the output and the frame count cleared.

