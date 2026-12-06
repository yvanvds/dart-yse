dsp.Accumulator
===============

.. code-block:: dart

   class Accumulator extends DspProcessor

A running sum: each output sample is the sum of every input sample so
far, the current one included.

Integrates a signal: a constant input becomes a ramp, a stream of 1s
counts samples, and a frequency over the sample rate becomes a phase.
The sum is kept in double precision, so a long accumulation of small
values does not drift; nothing wraps or limits it. [reset], [sum] and a
reset signal ([processReset]) start it over.

Mirrors the engine's `YSE::DSP::accumulator`.

Constructors
------------

.. code-block:: dart

   Accumulator({double initial = 0})

An accumulator whose sum starts at [initial].

Properties
----------

.. code-block:: dart

   double get sum

.. code-block:: dart

   set sum(double value)

The sum, kept in double precision: the last sample output, or the
value set since. Setting it makes the next output that value plus
that sample's input.

Methods
-------

.. code-block:: dart

   void reset()

Sets the sum to 0.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   double processSampleReset(double input, double reset)

Runs one sample with the given [input] and [reset] and returns the output.
A [reset] that is not 0 sets the sum to 0 first, so the output is [input].

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processReset(DspBlock input, DspBlock output, {required DspBlock reset, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [reset] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The sum is set to 0 before every sample where [reset] is not 0.

