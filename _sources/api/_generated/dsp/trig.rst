dsp.Trig
========

.. code-block:: dart

   class Trig extends DspProcessor

A trigonometric or hyperbolic [function] of every sample, in radians.

No NaN or infinity leaves the processor: input outside a function's
domain is clamped to its edge first.

Mirrors the engine's `YSE::DSP::trig`.

Constructors
------------

.. code-block:: dart

   Trig({TrigFunction function = TrigFunction.cos})

A processor applying [function].

Static methods
--------------

.. code-block:: dart

   static double value(TrigFunction function, double input)

One sample, without a processor: [function] of [input].

Properties
----------

.. code-block:: dart

   TrigFunction get function

.. code-block:: dart

   set function(TrigFunction value)

The function; [TrigFunction.cos] by default.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

