dsp.Fold
========

.. code-block:: dart

   class Fold extends DspProcessor

Keeps a signal inside [low] .. [high]: a sample outside is folded back
from the limits, wrapped around to the other side, or clipped ([mode]).
Driving a sine past the limits in [FoldMode.fold] gives wavefolding.

A sample inside the range passes bit for bit.

Mirrors the engine's `YSE::DSP::fold`.

Constructors
------------

.. code-block:: dart

   Fold()

A folder into 0 .. 1.

Static methods
--------------

.. code-block:: dart

   static double value(double value, double low, double high, {FoldMode mode = FoldMode.fold})

One value, without a processor: [value] limited to [low] .. [high]
(either order, both finite) as [mode] says.

Properties
----------

.. code-block:: dart

   FoldMode get mode

.. code-block:: dart

   set mode(FoldMode value)

What happens to a sample outside the range; [FoldMode.fold] by default.

.. code-block:: dart

   double get low

.. code-block:: dart

   set low(double value)

The lower limit; 0 by default. A limit that is not finite is ignored; the
limits may be in either order.

.. code-block:: dart

   double get high

.. code-block:: dart

   set high(double value)

The upper limit; 1 by default. A limit that is not finite is ignored; the
limits may be in either order.

Methods
-------

.. code-block:: dart

   void setRange(double low, double high)

Sets [low] and [high] in one call; a limit that is not finite is ignored.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock low, required DspBlock high, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [low] and [high] per sample (one value per sample),
into [output]. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written. The last limits read stay as [low] and [high].

