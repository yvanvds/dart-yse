dsp.PolarToCart
===============

.. code-block:: dart

   class PolarToCart extends DspProcessor

Polar to Cartesian per sample: a magnitude and a phase (radians) to
`re = magnitude * cos(phase)` and `im = magnitude * sin(phase)`, the
inverse of [CartToPolar]. A non-finite result is 0.

Mirrors the engine's `YSE::DSP::polarToCart`.

Constructors
------------

.. code-block:: dart

   PolarToCart()

A polar to Cartesian converter.

Static methods
--------------

.. code-block:: dart

   static ({double re, double im}) value(double magnitude, double phase)

One point, without a processor: the real and imaginary parts of
([magnitude], [phase]).

Methods
-------

.. code-block:: dart

   int process({required DspBlock magnitude, required double phase, DspBlock? re, DspBlock? im, int? length})

Produces [length] samples (by default as many as [magnitude] holds),
reading [magnitude] per sample (one value per sample), with [phase] fixed
for the call, into [re] and [im]. Every output is optional: pass only the
ones you read. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written.

.. code-block:: dart

   int processSignal({required DspBlock magnitude, required DspBlock phase, DspBlock? re, DspBlock? im, int? length})

Produces [length] samples (by default as many as [magnitude] holds),
reading [magnitude] and [phase] per sample (one value per sample), into
[re] and [im]. Every output is optional: pass only the ones you read.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

