dsp.MultibandCompressor
=======================

.. code-block:: dart

   class MultibandCompressor extends DspProcessor

A multiband compressor: the signal is split into 2 to 5 frequency
bands, each band has a compressor of its own, and the bands are added
back together.

Cascaded third-order crossovers ([crossover]) split the bands so they
add back up flat: with nothing compressed the output is the input with
only a phase shift, and no latency. Per band the signal goes through
the [drive], the band's compressor ([threshold], [ratio], [attack],
[release], [makeup]) and its [level]; the sum gets the [output] gain.
The channels of a band are linked: one gain, from all of them.

The setters may run on another thread than the one processing, as the
engine allows; a Dart processor stays on its isolate, so both run
there. This is the multiband counterpart of the chainable `Compressor`
effect of `package:yse/yse.dart`.

Mirrors the engine's `YSE::DSP::multibandCompressor`.

Constructors
------------

.. code-block:: dart

   MultibandCompressor({int bands = 4, int channels = 2})

A compressor of [bands] bands (clamped to 2 .. 5) over [channels]
channels (1 .. 8), every setting at its default.

Static methods
--------------

.. code-block:: dart

   static double defaultCrossover(int bands, int index)

The default frequency in Hz of crossover [index] for [bands] bands:
1000 for 2 bands; 300, 3000 for 3; 200, 1000, 5000 for 4; 120, 500,
2000, 8000 for 5. 0 out of range.

Properties
----------

.. code-block:: dart

   int get bands

The bands, fixed at construction.

.. code-block:: dart

   int get channels

The channels compressed together, fixed at construction.

.. code-block:: dart

   double get output

.. code-block:: dart

   set output(double value)

The gain on the sum of the bands, in dB, -96 .. 24; 0 by default.

.. code-block:: dart

   CompressorDetector get detector

.. code-block:: dart

   set detector(CompressorDetector value)

The level detector of every band; [CompressorDetector.peak] by default.

.. code-block:: dart

   bool get bypass

.. code-block:: dart

   set bypass(bool value)

Whether the input is sent through unchanged; off by default. The bands
keep running, so switching does not jump.

Methods
-------

.. code-block:: dart

   int process(List<DspBlock?> inputs, List<DspBlock?> outputs, {int? length})

Compresses [length] samples of every channel at once: `inputs[c]`
holds channel c in and `outputs[c]` receives it. A null input, or a
channel past the list, reads as silence; a null output is not
written; channels past [channels] are ignored. An output may be an
input block (in place).

[length] is by default the shortest block given. Every block must
hold at least [length] samples. Returns the number of samples written.

.. code-block:: dart

   double crossover(int index)

The frequency in Hz of crossover [index] (0 .. [bands] - 2), between band
[index] and the next; 0 out of range. The defaults are
[defaultCrossover]'s.

.. code-block:: dart

   void setCrossover(int index, double hz)

Sets what [crossover] reads for `index` to `hz`.

.. code-block:: dart

   double drive(int band)

The gain into the compressor of band [band], in dB, -96 .. 24; 0 by
default and out of range.

.. code-block:: dart

   void setDrive(int band, double db)

Sets what [drive] reads for `band` to `db`.

.. code-block:: dart

   double level(int band)

The level of band [band] after its compressor, in dB, -96 .. 24; 0 by
default and out of range.

.. code-block:: dart

   void setLevel(int band, double db)

Sets what [level] reads for `band` to `db`.

.. code-block:: dart

   double threshold(int band)

The threshold of band [band] in dBFS, clamped to -60 .. 0; -18 by default,
0 out of range.

.. code-block:: dart

   void setThreshold(int band, double db)

Sets what [threshold] reads for `band` to `db`.

.. code-block:: dart

   double ratio(int band)

The ratio of band [band], clamped to 1 .. 20; 4 by default, 1 out of
range.

.. code-block:: dart

   void setRatio(int band, double ratio)

Sets what [ratio] reads for `band` to `ratio`.

.. code-block:: dart

   double attack(int band)

The attack of band [band] in ms, clamped to 0.1 .. 2000; 10 by default, 0
out of range.

.. code-block:: dart

   void setAttack(int band, double ms)

Sets what [attack] reads for `band` to `ms`.

.. code-block:: dart

   double release(int band)

The release of band [band] in ms, clamped to 0.1 .. 2000; 100 by default,
0 out of range.

.. code-block:: dart

   void setRelease(int band, double ms)

Sets what [release] reads for `band` to `ms`.

.. code-block:: dart

   double makeup(int band)

The makeup gain of band [band] in dB, clamped to -24 .. 24; 0 by default
and out of range.

.. code-block:: dart

   void setMakeup(int band, double db)

Sets what [makeup] reads for `band` to `db`.

.. code-block:: dart

   double gainReduction(int band)

The deepest gain reduction of band [band] during the last process call, in
dB (0 or less, before the makeup); 0 out of range.

.. code-block:: dart

   Float32List bandSignal(int band, int channel)

Band [band] of channel [channel] after its compressor and before its
level: the last 128 samples or fewer of the last process call. Empty for a
band or channel out of range.

