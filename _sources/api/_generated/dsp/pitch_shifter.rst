dsp.PitchShifter
================

.. code-block:: dart

   class PitchShifter extends DspProcessor

Shifts the pitch of a signal by a [ratio] or in [cents], in real time,
keeping its duration. MSP's `pitchshift~`.

[quality] picks the algorithm: a granular dual delay line
([PitchQuality.basic], [PitchQuality.good]) for low latency, or a phase
vocoder ([PitchQuality.better], [PitchQuality.best]) for a steadier
tone at more latency. [latency] says how late the output is. Formants
move with the pitch: a voice shifted up sounds smaller.

Mirrors the engine's `YSE::DSP::pitchShifter`.

Constructors
------------

.. code-block:: dart

   PitchShifter({PitchQuality quality = PitchQuality.basic})

A shifter at ratio 1 in [quality]. Allocates every engine it may use.

Static accessors
----------------

.. code-block:: dart

   static const double minimumRatio

The lowest [ratio]: two octaves down.

.. code-block:: dart

   static const double maximumRatio

The highest [ratio]: two octaves up.

Static methods
--------------

.. code-block:: dart

   static double centsToRatio(double cents)

The ratio [cents] make, `2^(cents / 1200)`, held to [minimumRatio] ..
[maximumRatio]; 1 for a value that is not finite.

Properties
----------

.. code-block:: dart

   double get ratio

.. code-block:: dart

   set ratio(double value)

The pitch ratio: 2 an octave up, 0.5 an octave down, 1 (the default)
unchanged. Held to 0.25 .. 4; not finite: ignored.

.. code-block:: dart

   double get cents

.. code-block:: dart

   set cents(double value)

The shift in cents: 100 a semitone up, -1200 an octave down. Setting it
sets [ratio] to [centsToRatio] of it.

.. code-block:: dart

   bool get usesCents

.. code-block:: dart

   set usesCents(bool value)

Whether [processShift] reads its shift in cents rather than as a ratio
(the default).

.. code-block:: dart

   PitchQuality get quality

.. code-block:: dart

   set quality(PitchQuality value)

The algorithm; [PitchQuality.basic] by default. A change starts afresh:
silence for [latency] samples.

.. code-block:: dart

   bool get constantLatency

.. code-block:: dart

   set constantLatency(bool value)

Whether the granular qualities keep the latency of the farthest ratio for
every ratio, rather than the least the ratio needs (the default). The
phase vocoder's latency is constant either way.

.. code-block:: dart

   bool get isEnabled

.. code-block:: dart

   set isEnabled(bool value)

Whether the shifter shifts (the default) rather than pass the input
straight through, with no delay. Turning it on starts afresh.

.. code-block:: dart

   int get latency

Samples from the input to the output: in the granular qualities the delay
at the centre of a grain that starts now, in the phase vocoder the frame
size, 0 when not [isEnabled].

Methods
-------

.. code-block:: dart

   void reset()

Silences the delay line and the phase vocoder, and starts the grains and
frames afresh.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processShift(DspBlock input, DspBlock output, {required DspBlock shift, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [shift] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The shift comes from [shift], a ratio or, with [usesCents], cents: a grain
takes the value at the sample it starts, a frame at the sample it
completes. [ratio] is the last finite value read.

