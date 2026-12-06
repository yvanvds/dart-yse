dsp.ZPlane
==========

.. code-block:: dart

   class ZPlane extends DspProcessor

Second-order sections read and edited as poles and zeroes: the model
behind the patcher's `~zplane`.

Up to [maxSections] sections, each a0 a1 a2 b1 b2. Section `s` owns
zeroes and poles `2s` and `2s + 1`, and its gain is its a0. Setters
ignore values that are not finite and indices out of range; nothing
depends on the sample rate. A new plane has one section in use,
1 0 0 0 0 (the input unchanged).

Mirrors the engine's `YSE::DSP::zPlane`.

Constructors
------------

.. code-block:: dart

   ZPlane()

A z-plane editor.

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxSections

The most sections a plane holds.

Properties
----------

.. code-block:: dart

   int get sections

.. code-block:: dart

   set sections(int value)

The sections in use, clamped to 1 .. 24. Sections past the count keep
their coefficients.

.. code-block:: dart

   int get order

.. code-block:: dart

   set order(int value)

The number of poles, rounded up to whole sections (2 .. 48). Twice the
sections in use.

.. code-block:: dart

   bool get constrainPoles

.. code-block:: dart

   set constrainPoles(bool value)

Whether [movePole] keeps poles inside the unit circle (within a radius of
0.9999); off by default. Coefficients set directly are kept as they are.

Methods
-------

.. code-block:: dart

   void setCoefficients(int section, List<double> coefficients)

Sets the coefficients (a0 a1 a2 b1 b2) of [section]. Ignored when one
is not finite.

.. code-block:: dart

   int setCascade(List<double> coefficients)

Makes a cascade, [coefficients] in sets of five, the sections: as many
sections (at most [maxSections]) are set and become the sections in
use. Returns the sections set, or 0 (nothing changed) without one
complete set or with a value that is not finite.

.. code-block:: dart

   Float32List section(int section)

The coefficients (a0 a1 a2 b1 b2) of [section]; 1 0 0 0 0 past the
last section.

.. code-block:: dart

   ({double real, double imaginary}) zero(int index)

Zero [index] (0 .. [order] - 1), in double precision; 0 past the
order.

.. code-block:: dart

   ({double real, double imaginary}) pole(int index)

Pole [index] (0 .. [order] - 1), in double precision; 0 past the
order.

.. code-block:: dart

   bool moveZero(int index, double real, double imaginary)

Moves zero [index] to [real] + i [imaginary], keeping the coefficients
real (a conjugate partner follows). Returns false, changing nothing,
for an index past the [order] or a value that is not finite.

.. code-block:: dart

   bool movePole(int index, double real, double imaginary)

Moves pole [index], as [moveZero] moves a zero; within a radius of
0.9999 while [constrainPoles] is on.

.. code-block:: dart

   void setCoefficient(int section, int index, double value)

Coefficient `index` (0 .. 4: a0 a1 a2 b1 b2) of `section`.

.. code-block:: dart

   Float32List coefficients()

The sections in use, five values each (a0 a1 a2 b1 b2), ready for
[BiquadCascade.setCoefficients].

.. code-block:: dart

   bool hasFiniteZeroes(int section)

Whether `section` has two finite zeroes (its a0 is not 0).

.. code-block:: dart

   double gain(int section)

The gain of `section`, its a0.

.. code-block:: dart

   Float32List zeroes()

The zeroes of the sections in use as real / imaginary pairs, four values
(two zeroes) per section.

.. code-block:: dart

   Float32List poles()

The poles of the sections in use as real / imaginary pairs, four values
(two poles) per section.

.. code-block:: dart

   Float32List gains()

The gain (a0) of each section in use, one value per section.

