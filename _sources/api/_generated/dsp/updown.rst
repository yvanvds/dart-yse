dsp.Updown
==========

.. code-block:: dart

   class Updown extends DspProcessor

A trapezoid envelope driven by a ramp (a `Phasor` output) or a gate,
whose rise and fall take a fixed time ([up], [down]) however fast the
ramp runs.

Mirrors the engine's `YSE::DSP::updown`.

Constructors
------------

.. code-block:: dart

   Updown()

An envelope rising and falling in 10 ms.

Properties
----------

.. code-block:: dart

   double get up

.. code-block:: dart

   set up(double value)

The rise time in milliseconds; 10 by default, below 0 is instant.

.. code-block:: dart

   double get down

.. code-block:: dart

   set down(double value)

The fall time in milliseconds; 10 by default, below 0 is instant.

.. code-block:: dart

   double get level

.. code-block:: dart

   set level(double value)

The output at the top of the trapezoid. 1 by default.

.. code-block:: dart

   double get resetThreshold

.. code-block:: dart

   set resetThreshold(double value)

The jump between two samples that counts as the ramp resetting. 0.5 by
default.

.. code-block:: dart

   double get envelope

The envelope's position, 0..1 (the output is this times the level).

Methods
-------

.. code-block:: dart

   void restart()

Drop the envelope to 0: the next sample starts a new rise.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. The envelope for a ramp or gate input.

