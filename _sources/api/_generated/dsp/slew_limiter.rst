dsp.SlewLimiter
===============

.. code-block:: dart

   class SlewLimiter extends DspProcessor

Limits how fast a signal may change: the output follows the input, but
moves by at most [maximum] and at least [minimum] per sample.

Mirrors the engine's `YSE::DSP::slewLimiter`.

Constructors
------------

.. code-block:: dart

   SlewLimiter()

A slew limiter.

Properties
----------

.. code-block:: dart

   double get minimum

.. code-block:: dart

   set minimum(double value)

The smallest change per sample (the steepest fall when negative).

.. code-block:: dart

   double get maximum

.. code-block:: dart

   set maximum(double value)

The largest change per sample (the steepest rise when positive).

.. code-block:: dart

   double get value

.. code-block:: dart

   set value(double value)

The current output. Setting it sets the output the next change starts
from; non-finite: ignored.

Methods
-------

.. code-block:: dart

   void reset()

Sets the output to 0.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock minimum, required DspBlock maximum, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [minimum] and [maximum] per sample (one value per
sample, which also updates the matching settings), into [output]. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written.

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

