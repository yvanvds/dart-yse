dsp.FilterBands
===============

.. code-block:: dart

   class FilterBands extends DspProcessor

The state of a filter editor: up to [maxBands] biquad bands, each a
[BandMode] with a frequency (Hz), a linear gain and a Q, or five
coefficients as they are ([BandMode.display]). The model behind the
patcher's `~filtergraph`.

A band index at or past [maxBands] is ignored by the setters and reads
as a default band. A `sampleRate` of 0 (the default) means the live
engine sample rate. A new editor has one band in use: a lowpass at
1000 Hz, gain 1, Q 0.7071 (flat).

Mirrors the engine's `YSE::DSP::filterBands`.

Constructors
------------

.. code-block:: dart

   FilterBands()

A filter editor.

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxBands

The most bands an editor holds.

Properties
----------

.. code-block:: dart

   int get bands

.. code-block:: dart

   set bands(int value)

The bands in use, clamped to 1 .. 24. Bands past the count keep their
settings.

Methods
-------

.. code-block:: dart

   void setCoefficients(int band, List<double> coefficients)

Sets the five coefficients (a0 a1 a2 b1 b2) band [band] uses while it
is a [BandMode.display] band. Ignored when one is not finite.

.. code-block:: dart

   int setCascade(List<double> coefficients)

Makes a cascade, [coefficients] in sets of five, the bands: as many
bands (at most [maxBands]) become [BandMode.display] bands with those
coefficients and the bands in use. Returns the bands set, or 0
(nothing changed) without one complete set or with a value that is not
finite.

.. code-block:: dart

   Float32List coefficients(int band, {double sampleRate = 0})

The five coefficients (a0 a1 a2 b1 b2) of band [band] at [sampleRate].

.. code-block:: dart

   Float32List sections({double sampleRate = 0})

The bands in use at [sampleRate], five values each (a0 a1 a2 b1 b2),
ready for [BiquadCascade.setCoefficients].

.. code-block:: dart

   ({double amplitude, double phase})? responseAt(double hz, {double sampleRate = 0})

The cascade's linear gain and phase (radians, -pi .. pi) at [hz], or
null for a frequency that is not finite or a live sample rate of 0.

.. code-block:: dart

   bool response(FilterResponse curves, {double sampleRate = 0})

Analyses the cascade into [curves]. Returns false when the analysis
fails.

.. code-block:: dart

   BandMode mode(int band)

The mode of band [band]; a new band is a [BandMode.lowpass].

.. code-block:: dart

   void setMode(int band, BandMode mode)

Sets what [mode] reads for `band` to `mode`.

.. code-block:: dart

   void setParameters(int band, {required double frequency, required double gain, required double q})

Frequency, gain and Q at once, each clamped into the band's constraints.

.. code-block:: dart

   double frequency(int band)

The frequency in Hz of band [band], clamped into its constraints.

.. code-block:: dart

   void setFrequency(int band, double hz)

Sets what [frequency] reads for `band` to `hz`.

.. code-block:: dart

   double gain(int band)

The linear gain of band [band], clamped into its constraints.

.. code-block:: dart

   void setGain(int band, double value)

Sets what [gain] reads for `band` to `value`.

.. code-block:: dart

   double q(int band)

The Q, or the slope of a shelf.

.. code-block:: dart

   void setQ(int band, double value)

Sets what [q] reads for `band` to `value`.

.. code-block:: dart

   bool gainEnabled(int band)

Whether a lowpass, highpass, bandpass, bandstop or resonant band reads its
gain (off by default).

.. code-block:: dart

   void setGainEnabled(int band, bool on)

Sets what [gainEnabled] reads for `band` to `on`.

.. code-block:: dart

   bool analog(int band)

Whether a bandpass or peak/notch band uses the matched "imitation analog"
design (off by default).

.. code-block:: dart

   void setAnalog(int band, bool on)

Sets what [analog] reads for `band` to `on`.

.. code-block:: dart

   bool showsHandle(int band)

Whether a host shows a draggable handle on band [band] when it is a
[BandMode.display] band. Stored only.

.. code-block:: dart

   void setShowsHandle(int band, bool on)

Sets what [showsHandle] reads for `band` to `on`.

.. code-block:: dart

   void setConstraints(int band, {required double minFrequency, required double maxFrequency, required double minGain, required double maxGain, required double minQ, required double maxQ})

Bounds on the band's frequency, gain and Q; 0 is none. Clamps the current
values into them.

.. code-block:: dart

   double constraint(int band, int which)

Constraint `which`: 0 .. 5 for the minimum and maximum frequency, gain and
Q (0 for none, and for `which` past 5).

.. code-block:: dart

   void setCoefficient(int band, int index, double value)

Sets coefficient [index] (0 .. 4: a0 a1 a2 b1 b2) of band [band], used
while it is a [BandMode.display] band.

.. code-block:: dart

   void flat(int band)

Flattens a band: a lowpass or highpass gets Q 0.7071 and gain 1, a
bandpass or bandstop is left alone, any other gets gain 1.

.. code-block:: dart

   double bandwidth(int band)

The band's frequency over its Q, in Hz.

