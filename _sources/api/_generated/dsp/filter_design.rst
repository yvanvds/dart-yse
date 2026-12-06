dsp.FilterDesign
================

.. code-block:: dart

   class FilterDesign extends DspProcessor

Butterworth and Chebyshev filters of any order, designed into
second-order sections for a [BiquadCascade].

Set the specification ([response], [topology], [order], [frequency],
...), call [design], then read the result as sections
([coefficients]), as zeroes, poles and gain, or as a transfer function
([numerator], [denominator]). A new design is a Butterworth lowpass of
order 2 at 1000 Hz (band edges 1000 and 2000 Hz), 1 dB ripple, 40 dB
attenuation, at the engine's sample rate; nothing is designed until
[design] runs.

Mirrors the engine's `YSE::DSP::filterDesign`.

Constructors
------------

.. code-block:: dart

   FilterDesign()

A filter design.

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxOrder

The most poles a design has.

.. code-block:: dart

   static const dynamic maxSections

The most sections a design has.

Static methods
--------------

.. code-block:: dart

   static ({Float64List zeroes, Float64List poles, bool valid}) sectionRoots(List<double> coefficients)

The zeroes and poles of one section, [coefficients] (a0 a1 a2 b1 b2):
two real / imaginary pairs each, a complex pair upper half first, a
real pair the larger first. No design needed.

[valid] is false when a0 is 0 or a coefficient is not finite; the
zeroes then read 0 (the poles are still computed, as 0 for a
coefficient that is not finite).

.. code-block:: dart

   static Float32List sectionFromRoots(double gain, List<double> zeroes, List<double> poles)

The section (a0 a1 a2 b1 b2) with [gain], [zeroes] and [poles] (two
real / imaginary pairs each, as [sectionRoots] gives them): its
inverse. Each pair should be two real roots or a conjugate pair; of any
other pair the real parts are taken.

Properties
----------

.. code-block:: dart

   double get frequency

.. code-block:: dart

   set frequency(double value)

The cutoff, or the lower band edge of a bandpass or bandstop, in
[units].

.. code-block:: dart

   double get secondFrequency

The upper band edge of a bandpass or bandstop, in [units]. Set it with
[setFrequencies].

.. code-block:: dart

   DesignResponse get response

.. code-block:: dart

   set response(DesignResponse value)

The shape of the response; [DesignResponse.lowpass] by default.

.. code-block:: dart

   DesignTopology get topology

.. code-block:: dart

   set topology(DesignTopology value)

The family of the prototype; [DesignTopology.butterworth] by default.

.. code-block:: dart

   int get order

.. code-block:: dart

   set order(int value)

The number of poles asked for, clamped to 1 .. 32; 2 by default. A
bandpass or bandstop of odd order gets one more pole (see [poleCount]).

.. code-block:: dart

   DesignUnits get units

.. code-block:: dart

   set units(DesignUnits value)

How the frequencies are read; [DesignUnits.hertz] by default.

.. code-block:: dart

   double get sampleRate

.. code-block:: dart

   set sampleRate(double value)

The rate hertz are read against; 0 (the default) is the engine's sample
rate when the design runs.

.. code-block:: dart

   double get passbandRipple

.. code-block:: dart

   set passbandRipple(double value)

Chebyshev type 1 passband ripple, in dB.

.. code-block:: dart

   double get stopbandAttenuation

.. code-block:: dart

   set stopbandAttenuation(double value)

Chebyshev type 2 stopband attenuation, in dB.

.. code-block:: dart

   int get sections

The sections of the last design: 0 before the first and after a failed
one.

.. code-block:: dart

   int get poleCount

The poles of the last design, which has as many zeroes.

.. code-block:: dart

   double get gain

The overall gain of the last design.

Methods
-------

.. code-block:: dart

   bool design()

Designs the filter from the current settings. Returns false when the
frequencies cannot be designed; the design then has no sections and no
poles.

.. code-block:: dart

   Float32List section(int index)

The five coefficients (a0 a1 a2 b1 b2) of section [index] of the last
design; all 0 past the last section.

.. code-block:: dart

   void setFrequencies(double first, double second)

Both band edges, in either order. A non-finite value leaves that edge.

.. code-block:: dart

   Float32List coefficients()

The sections of the last design, five values each (a0 a1 a2 b1 b2), ready
for [BiquadCascade.setCoefficients]. Empty before the first design and
after a failed one.

.. code-block:: dart

   Float64List coefficientsDouble()

As [coefficients], in double precision.

.. code-block:: dart

   Float64List zeroes()

The zeroes of the last design as real / imaginary pairs (two values per
zero).

.. code-block:: dart

   Float64List poles()

The poles of the last design as real / imaginary pairs (two values per
pole).

.. code-block:: dart

   Float64List numerator()

The transfer function's numerator: the coefficients of z^0 .. z^-n for the
n poles of the last design, n + 1 values (a single 0 before a design and
after a failed one).

.. code-block:: dart

   Float64List denominator()

The transfer function's denominator, as [numerator]; its first value is 1
after a design (0 before one).

