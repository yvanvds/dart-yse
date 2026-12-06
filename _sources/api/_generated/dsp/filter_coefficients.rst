dsp.FilterCoefficients
======================

.. code-block:: dart

   class FilterCoefficients extends DspProcessor

Signal-rate biquad coefficients: a generator with no audio input that
writes the five coefficients (a0 a1 a2 b1 b2) of its design as five
signals, for a biquad you run yourself. Also computes one design on
demand ([compute]).

Starts as a lowpass at 1000 Hz, gain 1. Mirrors the engine's
`YSE::DSP::filterCoefficients`.

Constructors
------------

.. code-block:: dart

   FilterCoefficients()

A coefficient generator.

Static methods
--------------

.. code-block:: dart

   static Float32List compute(FilterType type, {required double frequency, double gain = 1, required double q, required double sampleRate})

The five coefficients (a0 a1 a2 b1 b2) of [type] at [frequency] Hz,
linear [gain] and [q], at [sampleRate]. No processor needed. A
setting that is not finite, or a sample rate not above 0, gives all 0.

.. code-block:: dart

   static Float32List computeMatched(FilterType type, {required double frequency, double gain = 1, required double q, required double sampleRate})

As [compute], with the matched "imitation analog" design for
[FilterType.bandpass], [FilterType.gainBandpass] and
[FilterType.peakNotch]; the other types are [compute]'s.

Properties
----------

.. code-block:: dart

   Float32List get coefficients

The five coefficients (a0 a1 a2 b1 b2) for the current settings at the
live sample rate.

.. code-block:: dart

   FilterType get type

.. code-block:: dart

   set type(FilterType value)

The design; [FilterType.lowpass] by default.

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The frequency in Hz of the design; 1000 by default.

.. code-block:: dart

   double get gain

.. code-block:: dart

   set gain(double value)

The linear gain of the design; 1 by default.

.. code-block:: dart

   double get q

.. code-block:: dart

   set q(double value)

The Q, or the slope of a shelf.

.. code-block:: dart

   int get resampling

.. code-block:: dart

   set resampling(int value)

Compute on one sample in `factor` and hold between (clamped to 1 .. 4096).

Methods
-------

.. code-block:: dart

   int process({DspBlock? a0, DspBlock? a1, DspBlock? a2, DspBlock? b1, DspBlock? b2, required int length})

Produces [length] samples, into [a0], [a1], [a2], [b1] and [b2]. Every
output is optional: pass only the ones you read. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. `length` samples of each
coefficient at the current settings.

.. code-block:: dart

   int processSignal({required DspBlock frequency, required DspBlock gain, required DspBlock q, DspBlock? a0, DspBlock? a1, DspBlock? a2, DspBlock? b1, DspBlock? b2, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency], [gain] and [q] per sample (one value per sample,
which also updates the matching settings), into [a0], [a1], [a2], [b1] and
[b2]. Every output is optional: pass only the ones you read. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written. The frequency, gain and
Q read per sample from three arrays of `length` samples; all three are
required.

