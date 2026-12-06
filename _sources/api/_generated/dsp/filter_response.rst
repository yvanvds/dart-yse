dsp.FilterResponse
==================

.. code-block:: dart

   class FilterResponse extends DspProcessor

The curves of a cascade of sections: magnitude, phase, phase delay and
group delay at [points] frequencies, and the impulse and step responses.

Every curve is 0 until an analysis runs ([analyse], [analyseDesign] or
[FilterBands.response]).

Mirrors the engine's `YSE::DSP::filterResponse`.

Constructors
------------

.. code-block:: dart

   FilterResponse({int capacity = 512})

Curves of [capacity] points each (clamped to 1 .. 16384), all in use.

Properties
----------

.. code-block:: dart

   int get points

.. code-block:: dart

   set points(int value)

The points the next analysis computes, clamped to 1 .. the capacity.

.. code-block:: dart

   int get capacity

The most points a curve holds, fixed at construction.

.. code-block:: dart

   int get sections

The sections of the last analysis.

Methods
-------

.. code-block:: dart

   bool analyse(List<double> coefficients)

Analyses [coefficients], sections in sets of five (at most 64
sections; an incomplete trailing set is ignored). Returns false,
changing nothing, without one complete set or with a value that is not
finite.

.. code-block:: dart

   bool analyseDouble(List<double> coefficients)

As [analyse], in double precision.

.. code-block:: dart

   bool analyseDesign(FilterDesign design)

Analyses the sections of [design], in double precision. Returns false,
changing nothing, when it has no sections.

.. code-block:: dart

   double frequency(int index)

The frequency of point `index` in radians per sample: pi * index / points.

.. code-block:: dart

   Float32List magnitude()

The magnitude (linear gain) at each point's [frequency]: [points] values.

.. code-block:: dart

   Float32List phase()

The unwrapped phase in radians at each point's [frequency]: [points]
values.

.. code-block:: dart

   Float32List phaseDelay()

The phase delay in samples at each point's [frequency]: [points] values.

.. code-block:: dart

   Float32List groupDelay()

The group delay in samples at each point's [frequency]: [points] values.

.. code-block:: dart

   Float32List impulse()

The first [points] samples of the impulse response.

.. code-block:: dart

   Float32List step()

The first [points] samples of the step response.

