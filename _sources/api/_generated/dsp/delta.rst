dsp.Delta
=========

.. code-block:: dart

   class Delta extends DspProcessor

The first difference, `x[n] - x[n - 1]`: a ramp becomes its slope, a
step a one-sample impulse. On a [Phasor] the wrap shows as one large
negative sample, a way to find the start of each cycle.

The sample before the first is 0, so the first output is the first
input.

Mirrors the engine's `YSE::DSP::delta`.

Constructors
------------

.. code-block:: dart

   Delta()

A first difference.

Properties
----------

.. code-block:: dart

   double get previous

.. code-block:: dart

   set previous(double value)

The remembered sample: the last input, or the value set since. Setting
it makes the next output that sample's input minus the value.

Methods
-------

.. code-block:: dart

   void reset()

Sets the remembered sample to 0, as after construction.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

