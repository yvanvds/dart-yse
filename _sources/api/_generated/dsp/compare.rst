dsp.Compare
===========

.. code-block:: dart

   class Compare extends DspProcessor

Compares a signal with a number or a second signal per sample: exactly
1 where `input op right` holds and 0 where it does not, ready to gate,
count or switch with.

[fuzzy] widens equality. A NaN compares false everywhere, so it gives 0
for every [op] but [CompareOp.notEqual].

Mirrors the engine's `YSE::DSP::compare`.

Constructors
------------

.. code-block:: dart

   Compare({CompareOp op = CompareOp.equal})

A comparison [op], exact.

Static methods
--------------

.. code-block:: dart

   static double value(CompareOp op, double input, double right, {double fuzzy = 0})

One sample, without a processor: 1 when `input op right` holds within
[fuzzy], else 0.

Properties
----------

.. code-block:: dart

   CompareOp get op

.. code-block:: dart

   set op(CompareOp value)

The comparison, read as `input op right`; [CompareOp.equal] by default.

.. code-block:: dart

   double get fuzzy

.. code-block:: dart

   set fuzzy(double value)

The equality tolerance: samples this close count as equal for
[CompareOp.equal], [CompareOp.notEqual], [CompareOp.greaterEqual] and
[CompareOp.lessEqual]; 0 (exact) by default. A negative value is taken as
0.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required double right, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, with [right] fixed for the call, into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock right, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [right] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

