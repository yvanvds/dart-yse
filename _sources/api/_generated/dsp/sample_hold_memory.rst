dsp.SampleHoldMemory
====================

.. code-block:: dart

   class SampleHoldMemory extends DspProcessor

Sample and hold with memory: samples an input into a ring of stored
values on one trigger and plays them back on another, so a sequence of
sampled values can loop.

Three signals go in each sample: the input, the sample trigger and the
advance trigger. Mirrors the engine's `YSE::DSP::sampleHoldMemory`.

Constructors
------------

.. code-block:: dart

   SampleHoldMemory({int maxSize = 1000})

A memory of up to [maxSize] values, one of them in use.

Properties
----------

.. code-block:: dart

   int get maxSize

.. code-block:: dart

   set maxSize(int value)

The capacity: the most places [size] may use. Setting it (at least 1)
clears the memory and allocates, so set it off a real-time loop; if the
allocation fails nothing changes.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The number of places in use, 1 .. max size. 1 by default.

.. code-block:: dart

   int get writePosition

The place the next sample is written to.

.. code-block:: dart

   int get readPosition

The place the output reads.

Methods
-------

.. code-block:: dart

   void setSampleLevel(double level)

Sets the level of the sample trigger; 0.5 by default.

.. code-block:: dart

   void setAdvanceLevel(double level)

Sets the level of the advance trigger; 0.5 by default.

.. code-block:: dart

   void setDirection(MemoryDirection direction)

How the read position moves on an advance. [MemoryDirection.forward] by
default.

.. code-block:: dart

   void setMode(SashMode mode)

How the advance trigger is read. [SashMode.level] by default.

.. code-block:: dart

   void seed(int seed)

Seeds the random source of [MemoryDirection.random] and
[MemoryDirection.urn].

.. code-block:: dart

   void load(List<double> values)

Fills the memory with the finite [values] (up to the capacity) and sets
the size to their number.

.. code-block:: dart

   double value(int place)

The stored value at `place` (0 past the capacity).

.. code-block:: dart

   double processSample({required double input, required double sampleTrigger, required double advanceTrigger})

Runs one sample with the given [input], [sampleTrigger] and
[advanceTrigger] and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required DspBlock sampleTrigger, required DspBlock advanceTrigger, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [sampleTrigger] and [advanceTrigger] per sample (one
value per sample), into [output]. Every block must hold at least [length]
samples, and an output may be an input block (in place). Returns the
number of samples written.

