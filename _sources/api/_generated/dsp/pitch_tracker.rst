dsp.PitchTracker
================

.. code-block:: dart

   class PitchTracker extends DspProcessor

Estimates the pitch of a monophonic signal (YIN), with its peak
amplitude and its note onsets.

Every [period] samples the last [size] samples are analysed. An
analysis whose peak is below [threshold] reports nothing; one that finds
a pitch between [minFrequency] and [maxFrequency] sets [frequency]. An
analysis describes a buffer, so it lags the input by [latency] samples.

Mirrors the engine's `YSE::DSP::pitchTracker`.

Constructors
------------

.. code-block:: dart

   PitchTracker()

A tracker of 40 .. 4000 Hz, with a buffer of 2048 samples analysed
every 512.

Properties
----------

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The analysis buffer in samples, rounded down to a power of two within 128
.. 4096; 2048 by default. The lowest pitch a size finds is the sample rate
over `size / 2 - 1`.

.. code-block:: dart

   int get period

.. code-block:: dart

   set period(int value)

The time between analyses in samples, within 16 .. 4096; 512 by default.

.. code-block:: dart

   double get minFrequency

.. code-block:: dart

   set minFrequency(double value)

The lowest pitch reported, in Hz; 40 by default. A value at or below 0, or
not finite, is ignored.

.. code-block:: dart

   double get maxFrequency

.. code-block:: dart

   set maxFrequency(double value)

The highest pitch reported, in Hz; 4000 by default. A value at or below 0,
or not finite, is ignored.

.. code-block:: dart

   double get threshold

.. code-block:: dart

   set threshold(double value)

The gate: an analysis whose peak amplitude is below this reports nothing;
0.01 by default. Below 0 is 0.

.. code-block:: dart

   double get tolerance

.. code-block:: dart

   set tolerance(double value)

How strict the analysis is about what counts as periodic, 0 .. 1 (lower is
stricter); 0.15 by default.

.. code-block:: dart

   double get onsetAmplitude

.. code-block:: dart

   set onsetAmplitude(double value)

The peak amplitude whose crossing from below is an onset; 0.1 by default,
0 turns amplitude onsets off.

.. code-block:: dart

   double get onsetPitch

.. code-block:: dart

   set onsetPitch(double value)

The distance in semitones from the current note's pitch that is an onset;
1 by default, 0 turns pitch onsets off.

.. code-block:: dart

   int get onsetPeriod

.. code-block:: dart

   set onsetPeriod(int value)

The shortest time between two onsets in samples; 2048 by default.

.. code-block:: dart

   int get analyses

The analyses the last process call ran.

.. code-block:: dart

   int get reports

The analyses of the last process call that passed the gate ([threshold]).

.. code-block:: dart

   int get pitches

The analyses of the last process call that found a pitch.

.. code-block:: dart

   int get onsets

The onsets the last process call found.

.. code-block:: dart

   double get frequency

The pitch of the last analysis that found one, in Hz; 0 before any.

.. code-block:: dart

   double get clarity

How periodic the last pitch found was: 0 .. 1, 1 the clearest.

.. code-block:: dart

   double get amplitude

The peak amplitude of the last analysis that passed the gate; 0 before
any.

.. code-block:: dart

   bool get isVoiced

Whether the last analysis found a pitch.

.. code-block:: dart

   double get onsetFrequency

The pitch at the last onset in Hz; 0 when it had none.

.. code-block:: dart

   double get onsetPeak

The peak amplitude at the last onset.

.. code-block:: dart

   int get latency

How far the centre of the analysis buffer lies behind the sample that
completes it: [size] / 2 samples.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken. An
analysis runs every [period] samples; [analyses] then says how many ran in
this call.

.. code-block:: dart

   void reset()

Starts over: silence in the history, the next analysis a whole period
away, no values, no current note. The settings stay.

