dsp.BiquadCascade
=================

.. code-block:: dart

   class BiquadCascade extends DspProcessor

A cascade of biquad sections in series: the higher-order filters a
[FilterDesign], [FilterBands] or [ZPlane] produces.

Each section computes
`y(n) = a0 x(n) + a1 x(n-1) + a2 x(n-2) - b1 y(n-1) - b2 y(n-2)`
(the feedback coefficients are subtracted), and feeds the next. A new
cascade has no sections in use and passes its input unchanged until
[setCoefficients] is called.

Mirrors the engine's `YSE::DSP::biquadCascade`.

Constructors
------------

.. code-block:: dart

   BiquadCascade({int capacity = 16})

A cascade with room for [capacity] sections (clamped to 1 .. 64).

Properties
----------

.. code-block:: dart

   int get sections

The sections in use: the last [setCoefficients] list's length over five,
at most [capacity].

.. code-block:: dart

   int get capacity

The most sections the cascade holds, fixed at construction.

.. code-block:: dart

   bool get smooth

.. code-block:: dart

   set smooth(bool value)

Smooth coefficient changes (on by default).

.. code-block:: dart

   bool get bypass

.. code-block:: dart

   set bypass(bool value)

Pass the input unchanged while on.

.. code-block:: dart

   bool get zero

.. code-block:: dart

   set zero(bool value)

Output silence while on (unless bypassed).

Methods
-------

.. code-block:: dart

   void setCoefficients(List<double> values)

Sets the sections from [values] in sets of five (a0 a1 a2 b1 b2 per
section): `values.length ~/ 5` sections are used, at most [capacity].
Fewer than five values change nothing.

.. code-block:: dart

   Float32List coefficients(int section)

The five target coefficients (a0 a1 a2 b1 b2) of [section]; all 0 for
a section not in use.

.. code-block:: dart

   void clear()

Sets the coefficients and state of every section to 0.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

