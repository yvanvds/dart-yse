dsp.Limiter
===========

.. code-block:: dart

   class Limiter extends DspProcessor

A brickwall lookahead peak limiter: no output sample exceeds the
[threshold], and the gain comes down before a peak arrives instead of
after. MSP's `limi~`.

The input is delayed by the [lookahead] while the gain is worked out
from the undelayed input, so it ramps down over the lookahead and
reaches the gain a peak needs as that peak leaves the delay; the output
is [latency] samples late. The channels are linked: one gain, from the
loudest channel, for all of them, so their balance does not move. The
gain recovers over the [release] time, as [mode] says.

Mirrors the engine's `YSE::DSP::lookaheadLimiter`.

Constructors
------------

.. code-block:: dart

   Limiter({int channels = 1, int maxLookahead = 512})

A limiter of [channels] channels (1 .. 64) with a delay line of
[maxLookahead] samples (at most 65536). Threshold 0 dB, release 100
ms, preamp and postamp 0 dB, [LimiterMode.exponential]. Allocates the
delay line.

Properties
----------

.. code-block:: dart

   int get channels

The channels limited together, fixed at construction.

.. code-block:: dart

   int get maxLookahead

The longest [lookahead] in samples, fixed at construction.

.. code-block:: dart

   int get lookahead

.. code-block:: dart

   set lookahead(int value)

The lookahead in samples, at most [maxLookahead]; 100 (or the maximum when
that is smaller) by default. A change clears the limiter.

.. code-block:: dart

   int get latency

How much later than its input the output is, in samples: the [lookahead].

.. code-block:: dart

   double get threshold

.. code-block:: dart

   set threshold(double value)

The level no output sample exceeds before the [postamp], in dB; 0 (full
scale) by default. Not finite: ignored.

.. code-block:: dart

   double get release

.. code-block:: dart

   set release(double value)

How long the gain takes to recover, in ms, 0 .. 60000; 100 by default. Not
finite: ignored.

.. code-block:: dart

   double get preamp

.. code-block:: dart

   set preamp(double value)

The gain before the limiter, in dB; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get postamp

.. code-block:: dart

   set postamp(double value)

The gain after the limiter, in dB; 0 by default. Not finite: ignored.

.. code-block:: dart

   LimiterMode get mode

.. code-block:: dart

   set mode(LimiterMode value)

How the gain recovers after a peak; [LimiterMode.exponential] by default.

.. code-block:: dart

   bool get dcBlock

.. code-block:: dart

   set dcBlock(bool value)

Whether each channel goes through a 5 Hz high-pass before the preamp; off
by default.

.. code-block:: dart

   bool get bypass

.. code-block:: dart

   set bypass(bool value)

Whether the delayed input is sent through untouched; off by default. The
delay stays and the gain keeps being computed, so switching does not jump.

.. code-block:: dart

   double get gain

The gain applied to the last sample (1: no limiting).

.. code-block:: dart

   double get gainReduction

The deepest gain reduction during the last process call, in dB (0 or
less).

Methods
-------

.. code-block:: dart

   int processFrame(DspBlock input, DspBlock output)

One frame: one sample per channel, [channels] of them, from [input]
into [output]. Returns the number of channels. Throws [RangeError]
when a block holds fewer than [channels] samples.

.. code-block:: dart

   int processChannels(List<DspBlock?> inputs, List<DspBlock?> outputs, {int? length})

Limits [length] samples of every channel at once: `inputs[c]` holds
channel c in and `outputs[c]` receives it. A null input, or a channel
past the list, reads as silence; a null output is not written;
channels past [channels] are ignored. An output may be an input block
(in place).

[length] is by default the shortest block given. Every block must
hold at least [length] samples. Returns the number of samples written.

.. code-block:: dart

   void clear()

Empties the delay line and the DC block, returns the gain to 1 and the
gain reduction to 0. The settings stay.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.
Limits channel 0; the other channels read 0.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. Limits channel 0; the other channels read silence.

