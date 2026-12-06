dsp.SpectralFreqShift
=====================

.. code-block:: dart

   class SpectralFreqShift extends DspProcessor

Shifts every frequency of a short-time spectrum by the same number of
Hz: the frequency-domain frequency shifter behind a patch's
`~fbinshift`. MSP's `fbinshift~`; mirrors the engine's
`YSE::DSP::spectralFreqShift`.

Unlike [SpectralPitchShift] it adds to frequencies rather than
multiplying them, so a harmonic sound stops being harmonic. It takes
whole frames (first bin 0) as the pitch shifter does. Every bin moves by
the shift rounded to whole bins, and the whole frame is turned by an
[angle] that advances frame by frame, so a fractional shift is heard as
such. With no shift a frame comes out as it went in, bit for bit. Out of
range bins fold back, or with [clip] are dropped. Use an overlap of 4
or more for a fractional shift.

Constructors
------------

.. code-block:: dart

   SpectralFreqShift({double frequencyShift = 0, int capacity = _defaultCapacity})

Shifts by [frequencyShift] Hz, for frames of up to [capacity] bins
(clamped to 1 .. 65536).

Properties
----------

.. code-block:: dart

   int get capacity

How many bins the processor keeps.

.. code-block:: dart

   double get frequencyShift

.. code-block:: dart

   set frequencyShift(double value)

The shift in Hz, either sign, from the next frame: added to every
frequency. Not finite counts as 0.

.. code-block:: dart

   bool get clip

.. code-block:: dart

   set clip(bool value)

Whether bins moved out of 0 .. Nyquist are dropped instead of folded back;
off by default.

.. code-block:: dart

   double get angle

The angle the last frame was turned by, in radians.

Methods
-------

.. code-block:: dart

   int processInPlace(StftFrame frame)

One whole frame in place, as [SpectralPitchShift.processInPlace].

.. code-block:: dart

   int processFrame(StftFrame frame, {DspBlock? inReal, DspBlock? inImaginary, required DspBlock outReal, required DspBlock outImaginary})

One whole frame from blocks to blocks, as
[SpectralPitchShift.processFrame].

.. code-block:: dart

   void reset()

Forgets the frames before: the next one is a first frame, its angle 0.

