dsp.StftFrame
=============

.. code-block:: dart

   class StftFrame implements Finalizable

A run of bins of one short-time spectrum: what an [Stft] frame callback
gets, and the description the frame-domain processors ([FrameDelta],
[FrameAverage], [SpectralPitchShift], ...) take with their `processFrame`
calls. Mirrors the engine's `YSE::DSP::stftFrame`.

`real.samples[i]` and `imaginary.samples[i]` are bin [firstBin] + `i`,
for `i` from 0 to [count] - 1. Bin `k` is the frequency
`k * sampleRate / size`. The values are those of an unscaled transform:
a sine of amplitude 1 that fits a whole number of cycles in the frame
shows up, under a square window, with a magnitude of [size] / 2; a
window scales that by its mean.

**A frame of your own.** The constructor makes a description for a frame
loop of your own (an [StftAnalysis] and an [StftSynthesis] on a
[FrameClock]) or for the frame classes run outside a callback. Its
native memory is allocated once and freed with the object; change the
fields between calls rather than making a frame per call. A frame class
reads only the fields it documents; [real] and [imaginary] are used only
by the in-place calls of the shifters.

**A callback's frame.** The frame an [Stft.process] callback gets
describes the engine's own spectrum, and is valid only during the
callback: reading it afterwards throws [StateError]. Its fields are
read-only; its bins may be changed in place through [real] and
[imaginary], [DspBlock]s over the engine's memory, which must not be
kept past the callback either (the memory goes with the [Stft]). The
callback gets the same object, and the same two blocks, for every
frame, so it allocates nothing per frame.

Constructors
------------

.. code-block:: dart

   StftFrame({required int count, int firstBin = 0, int? bins, int size = 0, int hop = 0, bool fullSpectrum = false, int index = 0, DspBlock? real, DspBlock? imaginary})

A frame description of [count] bins from [firstBin] on, of a frame of
[bins] bins (by default [firstBin] + [count], a whole frame), [size]
samples transformed every [hop] samples, with [index] frames before
it. [real] and [imaginary] are the bins the in-place calls change;
each must hold at least [count] values.

Properties
----------

.. code-block:: dart

   bool get isCallbackFrame

Whether this is a callback's frame (read-only, valid only during the
callback) rather than one made with the constructor.

.. code-block:: dart

   int get firstBin

.. code-block:: dart

   set firstBin(int value)

The bin `real[0]` holds.

.. code-block:: dart

   int get count

.. code-block:: dart

   set count(int value)

How many bins the run holds.

.. code-block:: dart

   int get bins

.. code-block:: dart

   set bins(int value)

The bins of the whole frame.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The FFT size, in samples.

.. code-block:: dart

   int get hop

.. code-block:: dart

   set hop(int value)

Samples from one frame to the next.

.. code-block:: dart

   bool get fullSpectrum

.. code-block:: dart

   set fullSpectrum(bool value)

Whether [bins] is the whole spectrum ([size] bins) rather than DC to
Nyquist.

.. code-block:: dart

   int get index

.. code-block:: dart

   set index(int value)

The frames completed before this one.

.. code-block:: dart

   DspBlock? get real

.. code-block:: dart

   set real(DspBlock? block)

The real parts of the run's bins, or null when the frame has none. A
callback's frame: a block over the engine's memory, [count] values
long, valid only during the callback.

.. code-block:: dart

   DspBlock? get imaginary

.. code-block:: dart

   set imaginary(DspBlock? block)

The imaginary parts of the run's bins, or null; as [real].

