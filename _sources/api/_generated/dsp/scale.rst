dsp.Scale
=========

.. code-block:: dart

   class Scale extends DspProcessor

Maps a signal from [inLow] .. [inHigh] onto [outLow] .. [outHigh],
linearly or along a curve ([exponent], [mode]).

In [ScaleMode.modern] the input is normalized to `n` and the output is
`outLow + (outHigh - outLow) * n^exponent`. The defaults map 0 .. 1 onto
0 .. 1 in a straight line, passing the signal unchanged.

Not the music scale of `package:yse/yse.dart`: import this library with
the prefix `dsp` and this is `dsp.Scale`. Mirrors the engine's
`YSE::DSP::scale`.

Constructors
------------

.. code-block:: dart

   Scale()

A mapping of 0 .. 1 onto 0 .. 1.

Static methods
--------------

.. code-block:: dart

   static double value(double value, {double inLow = 0, double inHigh = 1, double outLow = 0, double outHigh = 1, double exponent = 1, ScaleMode mode = ScaleMode.modern})

One value, without a processor: [value] mapped as [mode] says.

Properties
----------

.. code-block:: dart

   ScaleMode get mode

.. code-block:: dart

   set mode(ScaleMode value)

The mapping formula; [ScaleMode.modern] by default.

.. code-block:: dart

   double get inLow

.. code-block:: dart

   set inLow(double value)

The input value that maps to [outLow]; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get inHigh

.. code-block:: dart

   set inHigh(double value)

The input value that maps to [outHigh]; 1 by default. Not finite: ignored.

.. code-block:: dart

   double get outLow

.. code-block:: dart

   set outLow(double value)

The output for [inLow]; 0 by default. Not finite: ignored.

.. code-block:: dart

   double get outHigh

.. code-block:: dart

   set outHigh(double value)

The output for [inHigh]; 1 by default. Not finite: ignored.

.. code-block:: dart

   double get exponent

.. code-block:: dart

   set exponent(double value)

The curve: a power in [ScaleMode.modern] and [ScaleMode.modernInverse], a
base in [ScaleMode.classic]; 1 (a straight line) by default. Not finite:
ignored.

Methods
-------

.. code-block:: dart

   void setInRange(double low, double high)

Sets [inLow] and [inHigh] in one call.

.. code-block:: dart

   void setOutRange(double low, double high)

Sets [outLow] and [outHigh] in one call.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock inLow, required DspBlock inHigh, required DspBlock outLow, required DspBlock outHigh, required DspBlock exponent, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [inLow], [inHigh], [outLow], [outHigh] and [exponent]
per sample (one value per sample), into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. Reads every setting per sample; the
last values read stay as the settings.

