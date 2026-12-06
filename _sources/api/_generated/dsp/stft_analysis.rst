dsp.StftAnalysis
================

.. code-block:: dart

   class StftAnalysis extends DspProcessor

The analysis half of a short-time Fourier transform: the last [size]
samples of a stream, windowed and transformed on request. Mirrors the
engine's `YSE::DSP::stftAnalysis`.

[write] takes in samples as they come; [analyse] windows the latest
[size] of them and transforms them, and [spectrum] reads the result.
When to analyse is the caller's business, usually where a [FrameClock]
reports a completed frame; an [Stft] pairs an analysis with an
[StftSynthesis] on one clock, and a frame loop of your own can run
several of each on one. The spectrum holds [bins] bins and is not
scaled.

Constructors
------------

.. code-block:: dart

   StftAnalysis({int size = 512, bool fullSpectrum = false, StftWindow window = StftWindow.hanning})

Frames of [size] samples ([Stft.fitSize]), weighted with [window];
[fullSpectrum] keeps every bin, rather than the [size] / 2 + 1 from
DC to Nyquist.

Properties
----------

.. code-block:: dart

   int get size

The frame size, in samples (fitted as [Stft.fitSize] fits it).

.. code-block:: dart

   int get bins

The bins of the spectrum: [size] / 2 + 1 (DC to Nyquist), or all [size]
with the full spectrum.

.. code-block:: dart

   bool get isFullSpectrum

Whether the spectrum keeps every bin rather than DC to Nyquist.

.. code-block:: dart

   StftWindow get window

.. code-block:: dart

   set window(StftWindow value)

The window the frames are weighted with, from the next [analyse];
[StftWindow.hanning] by default.

Methods
-------

.. code-block:: dart

   int write(DspBlock samples, {int? length})

Takes in [length] samples of [samples] (by default all of it; any
number). Returns the number of samples taken.

.. code-block:: dart

   int spectrum({DspBlock? real, DspBlock? imaginary})

The spectrum of the last [analyse]: writes its first bins into [real]
and [imaginary] (either may be left out), as many as the shorter of
the two holds, and returns [bins]. Without either it only returns
[bins].

.. code-block:: dart

   void analyse()

Windows the latest [size] samples (the stream reads as 0 before its first
sample) and transforms them into the spectrum [spectrum] reads.

.. code-block:: dart

   void reset()

Back to the start: the samples taken in and the spectrum cleared.

