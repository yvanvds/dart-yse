dsp.SpectrumFrame
=================

.. code-block:: dart

   class SpectrumFrame

One spectrum analyser frame (`~spectroscope`).

[bins] holds `fftSize / 2 + 1` values, DC first; bin `j` is
[binFrequency]`(j)` Hz. Before the first frame finishes, [frameNumber]
is 0 and there are no bins ([isEmpty]).

Read from a patcher with [PHandle.readSpectrum], or from a standalone
`dsp.SpectrumAnalyzer` (`package:yse/dsp.dart`).

Constructors
------------

.. code-block:: dart

   SpectrumFrame({required this.mode, required this.fftSize, required this.frameNumber, required this.sampleRate, required this.bins})

A frame of `bins.length` bins.

Properties
----------

.. code-block:: dart

   final SpectrumMode mode

What the bins hold.

.. code-block:: dart

   final int fftSize

The FFT size the frame was taken with.

.. code-block:: dart

   final int frameNumber

Counts the frames the analyser has finished, from 1; 0 before the
first. A sonogram that draws one column per frame can tell from the
jump how many it missed.

.. code-block:: dart

   final int sampleRate

The sample rate the frame was taken at, in Hz.

.. code-block:: dart

   final Float32List bins

One amplitude (or phase, in radians) per bin, DC first.

.. code-block:: dart

   bool get isEmpty

Whether this is the empty frame an analyser reports before its first.

Methods
-------

.. code-block:: dart

   double binFrequency(int bin)

The frequency of bin [bin] in Hz: `bin * sampleRate / fftSize`.

.. code-block:: dart

   String toString()

