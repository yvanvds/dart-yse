dsp.SpectralPitchShift
======================

.. code-block:: dart

   class SpectralPitchShift extends DspProcessor

Transposes a short-time spectrum by moving its peaks: the
frequency-domain pitch shifter behind a patch's `~gizmo`. MSP's
`gizmo~`, after Laroche and Dolson's peak shifting; mirrors the engine's
`YSE::DSP::spectralPitchShift`.

It takes whole frames (first bin 0) in cartesian form: in place on an
[Stft] callback's frame ([processInPlace]), or from input to output
blocks ([processFrame]). Each peak's region of bins moves to the bin
nearest its transposed frequency ([ratio] times the peak's true
frequency, plus [frequencyShift] Hz), its phase advanced to match, the
bins of a region locked to the peak. With [ratio] 1 and no frequency
shift a frame comes out as it went in, bit for bit. A bin moved out of
0 .. Nyquist is folded back as it would alias, or with [clip] dropped.
Use an overlap of 4 or more for a clean shift.

Constructors
------------

.. code-block:: dart

   SpectralPitchShift({double ratio = 1, int capacity = _defaultCapacity})

Transposes by [ratio], keeping state for [capacity] bins (clamped to
1 .. 65536).

Static accessors
----------------

.. code-block:: dart

   static const dynamic maximumRatio

The highest [ratio]: four octaves up.

Properties
----------

.. code-block:: dart

   int get capacity

How many bins the processor keeps state for.

.. code-block:: dart

   double get ratio

.. code-block:: dart

   set ratio(double value)

The pitch ratio, from the next frame: 2 an octave up, 0.5 an octave down,
1 (the default) unchanged. Held to 0 .. 16 (four octaves up); not finite
counts as 1.

.. code-block:: dart

   double get frequencyShift

.. code-block:: dart

   set frequencyShift(double value)

A shift in Hz added to every transposed peak, either sign, from the next
frame. Not finite counts as 0; 0 by default.

.. code-block:: dart

   bool get clip

.. code-block:: dart

   set clip(bool value)

Whether bins moved out of 0 .. Nyquist are dropped instead of folded back;
off by default.

Methods
-------

.. code-block:: dart

   int processInPlace(StftFrame frame)

One whole frame, in place on [StftFrame.real] and
[StftFrame.imaginary] (an [Stft] callback's frame, or one of your own
with both set). Returns the frame's count.

.. code-block:: dart

   int processFrame(StftFrame frame, {DspBlock? inReal, DspBlock? inImaginary, required DspBlock outReal, required DspBlock outImaginary})

One whole frame from [inReal] and [inImaginary] (either may be left
out: all 0) into [outReal] and [outImaginary] (which may be the
inputs), [StftFrame.count] values each; the frame's own bins are not
used. Returns the count.

.. code-block:: dart

   void reset()

Forgets the frames before: the next one is a first frame.

