dsp.SchmittTrigger
==================

.. code-block:: dart

   class SchmittTrigger extends DspProcessor

A threshold with hysteresis: the output goes to 1 when the input rises
above [high] and back to 0 when it falls below [low], so a noisy signal
near one threshold does not chatter.

Mirrors the engine's `YSE::DSP::schmittTrigger`.

Constructors
------------

.. code-block:: dart

   SchmittTrigger()

A Schmitt trigger with both thresholds at 0, its output 0.

Properties
----------

.. code-block:: dart

   double get low

.. code-block:: dart

   set low(double value)

The low (reset) threshold: the output goes to 0 when the input falls below
it; 0 by default. NaN is ignored.

.. code-block:: dart

   double get high

.. code-block:: dart

   set high(double value)

The high (set) threshold: the output goes to 1 when the input rises above
it; 0 by default. NaN is ignored.

.. code-block:: dart

   bool get isOn

Whether the output is 1.

Methods
-------

.. code-block:: dart

   void setOn(bool on)

Sets the output state.

.. code-block:: dart

   void reset()

Sets the output to 0.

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
written. The last thresholds read stay as [low] and [high].

