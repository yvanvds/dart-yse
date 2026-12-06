dsp.Direction
=============

.. code-block:: dart

   class Direction extends DspProcessor

The sign of the first difference: 1 where a sample is above the one
before it, -1 where it is below, 0 where they are equal. Tells a rising
signal from a falling one.

Mirrors the engine's `YSE::DSP::direction`.

Constructors
------------

.. code-block:: dart

   Direction()

A direction detector; the sample before the first is 0.

Properties
----------

.. code-block:: dart

   double get previous

.. code-block:: dart

   set previous(double value)

The remembered sample the next input is compared with: the last
input, or the value set since.

Methods
-------

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.
Returns 1 when [input] is above the previous input, -1 when below it and 0
otherwise.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   void reset()

Sets the remembered sample to 0.

