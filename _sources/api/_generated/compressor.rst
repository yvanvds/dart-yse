Compressor
==========

.. code-block:: dart

   class Compressor extends DspObject

Feed-forward dynamics compressor, stereo-linked by default ([linked]) —
a mix-grade [DspObject] for a channel insert or a send return.

Attach with `Channel.dsp` or [Sound.setDsp]; the inherited [impact]
controls the wet/dry balance and [bypass] the compression. All setters
take effect immediately; the engine ramps the internal gain to keep
moves click-free.

Constructors
------------

.. code-block:: dart

   factory Compressor({int? maxLookahead, int? maxChannels})

Construct a compressor with the engine's default curve.

[maxLookahead] (samples) sizes the lookahead delay line and
[maxChannels] the per-channel state (sidechain filter, lookahead,
unlinked detection). Both are fixed here, so the compressor allocates
nothing afterwards. The engine clamps [maxLookahead] to at most 65536
(default 512) and [maxChannels] to 1..64 (default 8); read the result
back with [maxLookahead] and [maxChannels]. When neither is given the
plain `yse_dsp_compressor_create` is used.

Throws [RangeError] for a negative value and [YseException] if the
engine cannot allocate the compressor.

Properties
----------

.. code-block:: dart

   CompressorDetector get detector

.. code-block:: dart

   set detector(CompressorDetector value)

Level-detector mode (peak vs. RMS).

.. code-block:: dart

   double get threshold

.. code-block:: dart

   set threshold(double db)

Threshold in dB below which no gain reduction is applied.

.. code-block:: dart

   double get ratio

.. code-block:: dart

   set ratio(double value)

Compression ratio (e.g. 4.0 is 4:1). 1.0 is no compression.

.. code-block:: dart

   double get attack

.. code-block:: dart

   set attack(double ms)

Attack time in milliseconds.

.. code-block:: dart

   double get release

.. code-block:: dart

   set release(double ms)

Release time in milliseconds.

.. code-block:: dart

   double get makeup

.. code-block:: dart

   set makeup(double db)

Make-up gain in dB applied after compression.

.. code-block:: dart

   double get gainReductionDb

Read-only meter: the gain reduction (in dB, `<= 0`) applied to the last
processed sample.

.. code-block:: dart

   double get range

.. code-block:: dart

   set range(double db)

Deepest gain reduction of the static curve, in dB. Clamped to 0..120;
120 (the default) is no limit.

.. code-block:: dart

   bool get freeze

.. code-block:: dart

   set freeze(bool on)

Holds the gain where it is while `true`; the detector keeps running.
Default `false`.

.. code-block:: dart

   bool get progressiveRelease

.. code-block:: dart

   set progressiveRelease(bool on)

Speeds the release up with the gain reduction while `true`: 6 dB of
reduction releases twice as fast, 12 dB three times as fast. Default
`false`.

.. code-block:: dart

   double get gainSmoothing

.. code-block:: dart

   set gainSmoothing(double ms)

Time constant of a further smoother on the gain, in ms. Clamped to
0..1000; 0 (the default) is off.

.. code-block:: dart

   bool get gate

.. code-block:: dart

   set gate(bool on)

Noise gate: while `true`, below [gateThreshold] the signal fades out
over the [release] time, and back in over the [attack] time. Default
`false`.

.. code-block:: dart

   double get gateThreshold

.. code-block:: dart

   set gateThreshold(double db)

Level under which the [gate] closes, in dBFS. Clamped to -96..0;
the default is -60.

.. code-block:: dart

   int get lookahead

.. code-block:: dart

   set lookahead(int samples)

Delay of the signal behind the detector, in samples. Clamped to
[maxLookahead]; a negative value is clamped to 0. Takes effect at the
next block, which clears the delay line. Default 0.

.. code-block:: dart

   int get latency

Read-only: how much later than its input the output is, in samples
(the [lookahead]).

.. code-block:: dart

   int get maxLookahead

Read-only: the longest [lookahead], in samples, fixed when the
compressor was created (see the `maxLookahead` constructor argument).

.. code-block:: dart

   int get maxChannels

Read-only: the channels with per-channel state (sidechain filter,
lookahead, unlinked detection), fixed when the compressor was created
(see the `maxChannels` constructor argument).

.. code-block:: dart

   bool get sidechainFilter

.. code-block:: dart

   set sidechainFilter(bool on)

While `true` the detector hears a 12 dB/octave high-pass of its input
(at [sidechainFrequency]), so low frequencies do not drive the gain
down. Default `false`.

.. code-block:: dart

   double get sidechainFrequency

.. code-block:: dart

   set sidechainFrequency(double hz)

Cutoff of the sidechain high-pass, in Hz. Clamped to 10..20000 and
below half the sample rate; the default is 100.

.. code-block:: dart

   bool get linked

.. code-block:: dart

   set linked(bool on)

`true` (the default) shares one detector and gain across every
channel; `false` gives each channel its own.

