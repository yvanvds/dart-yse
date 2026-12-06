dsp.LoudnessMeter
=================

.. code-block:: dart

   class LoudnessMeter extends DspProcessor

A loudness meter after ITU-R BS.1770-4 and EBU R 128: the momentary,
short-term and integrated loudness of one or more channels in LUFS,
their loudness range in LU, and their sample and true peaks.

Every channel is K-weighted (a high shelf and a high-pass) and weighted
([weight]); the integrated loudness is gated. [interval] makes it count
reporting periods ([reports]).

Mirrors the engine's `YSE::DSP::loudnessMeter`.

Constructors
------------

.. code-block:: dart

   LoudnessMeter({int channels = 1})

A meter of [channels] channels (clamped to 1 .. 64), every weight 1.

Static accessors
----------------

.. code-block:: dart

   static const double silence

The reading of silence in LUFS and dBFS, and of an integrated loudness
with no block past the gates: -200.

Static methods
--------------

.. code-block:: dart

   static Float64List shelf(double sampleRate)

The K-weighting high shelf at [sampleRate], as the biquad coefficients
b0 b1 b2 a1 a2.

.. code-block:: dart

   static Float64List highPass(double sampleRate)

The K-weighting high-pass at [sampleRate], as [shelf].

Properties
----------

.. code-block:: dart

   int get channels

The channels measured, fixed at construction.

.. code-block:: dart

   int get reports

The interval periods ([interval]) that ended in the last process call.

.. code-block:: dart

   double get momentary

The momentary loudness (the last 400 ms) in LUFS.

.. code-block:: dart

   double get shortTerm

The short-term loudness (the last 3 s) in LUFS.

.. code-block:: dart

   double get maxMomentary

The highest momentary loudness since the last reset, in LUFS.

.. code-block:: dart

   double get maxShortTerm

The highest short-term loudness since the last reset, in LUFS.

.. code-block:: dart

   double get integrated

The gated integrated loudness since the last reset, in LUFS; -200 while no
block has passed the gates.

.. code-block:: dart

   double get loudnessRange

The loudness range in LU since the last reset.

.. code-block:: dart

   int get gatedBlocks

The 400 ms blocks above the absolute gate since the last reset.

.. code-block:: dart

   double get interval

.. code-block:: dart

   set interval(double value)

The reporting interval in ms ([reports]); 0 (the default), a negative
value or NaN turns it off.

Methods
-------

.. code-block:: dart

   int processChannels(List<DspBlock?> channels, {int? length})

Measures [length] samples of every channel at once: `channels[c]`
holds channel c. A null entry, or a channel past the list, reads as
silence; entries past [LoudnessMeter.channels] are ignored.

[length] is by default the shortest block given. Every block must hold
at least [length] samples. Returns the number of samples taken.

.. code-block:: dart

   double weight(int channel)

The weight of [channel] (from 0); 1 by default. A weight below 0 or not
finite, or a channel out of range, is ignored when setting; out of range
reads 0.

.. code-block:: dart

   void setWeight(int channel, double value)

Sets what [weight] reads for `channel` to `value`.

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken.
Measures [input] as channel 0; every other channel reads as silence.

.. code-block:: dart

   double peak(int channel)

The sample peak in dBFS of [channel] counted from 1, or with 0 (or a
channel out of range) the highest of all channels.

.. code-block:: dart

   double truePeak(int channel)

The true peak in dBTP of [channel] counted from 1, or with 0 (or a channel
out of range) the highest of all channels.

.. code-block:: dart

   void reset()

Starts over: clears the windows, the integrated loudness, the loudness
range, the maxima and the peaks. The weights, the interval and the filter
memory stay.

