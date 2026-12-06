dsp.CartToPolar
===============

.. code-block:: dart

   class CartToPolar extends DspProcessor

Cartesian to polar per sample: a real / imaginary pair to a magnitude
(`hypot(re, im)`) and a phase (`atan2(im, re)`, -pi .. pi). On the two
outputs of a Hilbert transform it gives the envelope and the
instantaneous phase. A non-finite result is 0.

Mirrors the engine's `YSE::DSP::cartToPolar`.

Constructors
------------

.. code-block:: dart

   CartToPolar()

A Cartesian to polar converter.

Static methods
--------------

.. code-block:: dart

   static ({double magnitude, double phase}) value(double re, double im)

One point, without a processor: the magnitude and phase of ([re],
[im]).

Methods
-------

.. code-block:: dart

   int process({required DspBlock re, required double im, DspBlock? magnitude, DspBlock? phase, int? length})

Produces [length] samples (by default as many as [re] holds), reading [re]
per sample (one value per sample), with [im] fixed for the call, into
[magnitude] and [phase]. Every output is optional: pass only the ones you
read. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written.

.. code-block:: dart

   int processSignal({required DspBlock re, required DspBlock im, DspBlock? magnitude, DspBlock? phase, int? length})

Produces [length] samples (by default as many as [re] holds), reading [re]
and [im] per sample (one value per sample), into [magnitude] and [phase].
Every output is optional: pass only the ones you read. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

