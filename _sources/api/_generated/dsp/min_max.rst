dsp.MinMax
==========

.. code-block:: dart

   class MinMax extends DspProcessor

The running minimum and maximum of a signal since the last reset.

Mirrors the engine's `YSE::DSP::minMax`.

Constructors
------------

.. code-block:: dart

   MinMax()

A tracker that has seen no sample.

Properties
----------

.. code-block:: dart

   double get minimum

The smallest sample since the last reset.

.. code-block:: dart

   double get maximum

The largest sample since the last reset.

.. code-block:: dart

   bool get isEmpty

Whether no sample has been tracked since the last reset.

Methods
-------

.. code-block:: dart

   void processSample(double input)

Takes one sample, [input]. Updates [minimum] and [maximum].

.. code-block:: dart

   void processSampleReset(double input, double reset)

Takes one sample with the given [input] and [reset]. Updates [minimum] and
[maximum]; a [reset] that is not 0 (and not NaN) starts over at [input].

.. code-block:: dart

   int process(DspBlock input, {DspBlock? minimum, DspBlock? maximum, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [minimum] and [maximum]. Every output is optional: pass
only the ones you read. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. [minimum] and [maximum] get the minimum and maximum after
each sample.

.. code-block:: dart

   int processReset(DspBlock input, {required DspBlock reset, DspBlock? minimum, DspBlock? maximum, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [reset] per sample (one value per sample), into
[minimum] and [maximum]. Every output is optional: pass only the ones you
read. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written.
Starts over at every sample where [reset] is not 0. [minimum] and
[maximum] get the minimum and maximum after each sample.

.. code-block:: dart

   void reset()

Starts over, with no sample tracked.

