dsp.StftSynthesis
=================

.. code-block:: dart

   class StftSynthesis extends DspProcessor

The synthesis half of a short-time Fourier transform: a spectrum
transformed back, windowed and overlap-added into an output stream.
Mirrors the engine's `YSE::DSP::stftSynthesis`.

Write a frame's bins with [setBins] (or sum several frames into one with
[addBins]) and call [synthesise]: the frame is transformed back,
weighted with the synthesis window and the overlap-add gain, and added
into the output from the next sample [read] puts out. The bins are 0
again afterwards. In half-spectrum mode the bins above Nyquist are
filled in as the mirror of those below.

**Overlap-add gain.** Each output sample is the sum of the overlapping
frames' windowed samples; the [gain] divides it by the sum of the
analysis window times the synthesis window over those frames at that
sample, and by the size (the inverse transform is not scaled). So an
unchanged spectrum comes back as exactly the input, for any window pair
and overlap whose products do not vanish (a Hann pair at an overlap of
2 as well as 4).

Constructors
------------

.. code-block:: dart

   StftSynthesis({int size = 512, int overlap = 4, bool fullSpectrum = false, StftWindow window = StftWindow.hanning, StftWindow analysisWindow = StftWindow.hanning})

Frames of [size] samples ([Stft.fitSize]), [overlap] times overlapped
([Stft.fitOverlap]), weighted with [window], the overlap-add gain
computed for frames analysed with [analysisWindow].

Properties
----------

.. code-block:: dart

   int get size

The frame size, in samples (fitted as [Stft.fitSize] fits it).

.. code-block:: dart

   int get hop

Samples from one frame to the next: [size] / [overlap].

.. code-block:: dart

   int get overlap

How many times the frames overlap (fitted as [Stft.fitOverlap] fits it).

.. code-block:: dart

   int get bins

The bins of a frame: [size] / 2 + 1 (DC to Nyquist), or all [size] with
the full spectrum.

.. code-block:: dart

   bool get isFullSpectrum

Whether a frame holds every bin rather than DC to Nyquist.

.. code-block:: dart

   StftWindow get window

The synthesis window.

.. code-block:: dart

   StftWindow get analysisWindow

The analysis window the overlap-add gain is computed for.

Methods
-------

.. code-block:: dart

   int setBins(int firstBin, DspBlock real, DspBlock imaginary, {int? count})

Writes [count] bins (by default as many as the shorter of [real] and
[imaginary] holds) from [firstBin] on; those past [bins] are dropped.
Returns the bins written.

.. code-block:: dart

   int addBins(int firstBin, DspBlock real, DspBlock imaginary, {int? count})

As [setBins], adding to the bins instead: frames summed into one.

.. code-block:: dart

   int read(DspBlock output, {int? length})

Puts out the next [length] samples of the output (by default as many
as [output] holds; any number) into [output]. Returns the number of
samples written.

.. code-block:: dart

   void setWindow(StftWindow window, StftWindow analysisWindow)

The synthesis [window] and the [analysisWindow] the overlap-add gain is
computed for, from the next [synthesise].

.. code-block:: dart

   double gain(int position)

The overlap-add gain `position` samples into a frame.

.. code-block:: dart

   void clear()

Sets every bin to 0.

.. code-block:: dart

   void synthesise()

Transforms the bins back and adds the frame into the output from the next
sample on; the bins are 0 afterwards.

.. code-block:: dart

   void reset()

Back to the start: the bins and the output cleared.

