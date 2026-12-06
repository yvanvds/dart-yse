dsp.Retune
==========

.. code-block:: dart

   class Retune extends DspProcessor

Detects the pitch of a monophonic signal and shifts it toward the
nearest enabled note of a [Tuning], or toward a pitch given per sample
([processLock]): autotune. MSP's `retune~`.

A pitch tracker analyses the input every [period] samples
([frequency]); the deviation from the nearest note beyond [threshold]
cents is corrected by [amount] percent ([correction]), followed through
a [slur] glide, by a pitch shifter in [quality]. Sibilant input
([sibilance] above [bypass]) passes uncorrected.

Mirrors the engine's `YSE::DSP::retune`.

Constructors
------------

.. code-block:: dart

   Retune({PitchQuality quality = PitchQuality.basic})

A corrector shifting in [quality], its tuning a new [Tuning]'s (the
chromatic scale on C). Allocates every engine it may use.

Properties
----------

.. code-block:: dart

   double get amount

.. code-block:: dart

   set amount(double value)

How much of the deviation is corrected, in percent: 0 none, 100 (the
default) onto the note. Held to 0 .. 100; not finite: ignored.

.. code-block:: dart

   double get threshold

.. code-block:: dart

   set threshold(double value)

The deviation in cents, either way, left uncorrected; 0 by default. Below
0 is 0; not finite: ignored.

.. code-block:: dart

   double get ambience

.. code-block:: dart

   set ambience(double value)

How periodic a sound must be to count as pitched, the pitch tracker's
tolerance, 0 .. 1; 0.3 by default. Higher passes noisier sound as pitched.

.. code-block:: dart

   double get slur

.. code-block:: dart

   set slur(double value)

The time constant in ms of the glide the applied correction follows
[correction] with; 0 (the default) applies it at once. Below 0 is 0; not
finite: ignored.

.. code-block:: dart

   double get bypass

.. code-block:: dart

   set bypass(double value)

The [sibilance] in percent above which the input passes uncorrected; 100
(never) by default. Not finite: ignored.

.. code-block:: dart

   int get period

.. code-block:: dart

   set period(int value)

The time between analyses in samples, held to 16 .. 4096; 256 by default,
and setting 0 restores it.

.. code-block:: dart

   PitchQuality get quality

.. code-block:: dart

   set quality(PitchQuality value)

The shifter's algorithm; [PitchQuality.basic] by default. A change starts
the shifter afresh.

.. code-block:: dart

   bool get isEnabled

.. code-block:: dart

   set isEnabled(bool value)

Whether the input is retuned (the default) rather than passed straight
through, with no delay.

.. code-block:: dart

   bool get pitchDetection

.. code-block:: dart

   set pitchDetection(bool value)

Whether the process calls' `pitch` output carries the detected pitch
rather than zeros (the default), also while not retuning.

.. code-block:: dart

   double get trackerMinFrequency

.. code-block:: dart

   set trackerMinFrequency(double value)

The lowest pitch the tracker reports, in Hz.

.. code-block:: dart

   double get trackerMaxFrequency

.. code-block:: dart

   set trackerMaxFrequency(double value)

The highest pitch the tracker reports, in Hz.

.. code-block:: dart

   int get trackerSize

.. code-block:: dart

   set trackerSize(int value)

The tracker's analysis buffer in samples, as [PitchTracker.size]; 2048 by
default.

.. code-block:: dart

   double get trackerThreshold

.. code-block:: dart

   set trackerThreshold(double value)

The tracker's gate: an analysis whose peak amplitude is below it finds no
pitch.

.. code-block:: dart

   int get trackerLatency

The tracker's latency: half its size, in samples. A new pitch is heard
about this late.

.. code-block:: dart

   int get latency

Samples from the input to the output: the shifter's latency, which moves
with the correction in the granular qualities.

.. code-block:: dart

   double get frequency

The pitch of the last analysis in Hz; 0 when it found none.

.. code-block:: dart

   double get sibilance

The zero crossings, in percent of the samples.

.. code-block:: dart

   double get correction

The correction of the last 16-sample chunk in cents, before the detune.

.. code-block:: dart

   double get applied

The correction the shifter got at the last sample, in cents, after the
[slur] glide and before the detune.

Methods
-------

.. code-block:: dart

   void setTuning(Tuning tuning)

Copies [tuning] in as the notes to correct toward. A plain copy of a
few hundred bytes, so it may run between blocks; later changes to
[tuning] need another call.

.. code-block:: dart

   Tuning copyTuning({Tuning? into})

Copies the notes corrected toward into [into], or into a new [Tuning]
(which you dispose), and returns it.

.. code-block:: dart

   void reset()

Starts over: the tracker's history and the shifter silent, no pitch, no
correction. The settings stay.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {DspBlock? pitch, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output] and [pitch]. [pitch] is optional: pass it only to
read it. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Corrects toward the tuning. [pitch] gets the detected pitch in Hz per
sample, with [pitchDetection] on.

.. code-block:: dart

   int processLock(DspBlock input, DspBlock output, {required DspBlock lock, required DspBlock detune, DspBlock? pitch, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [lock] and [detune] per sample (one value per sample),
into [output] and [pitch]. [pitch] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. Where
[lock] holds a frequency above 0 (Hz), that frequency is the target
instead of the tuning; [detune] (cents) is added to the correction. A
value that is not finite counts as 0. [pitch] gets the detected pitch in
Hz per sample, with [pitchDetection] on.

