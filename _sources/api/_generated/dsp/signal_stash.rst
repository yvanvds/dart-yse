dsp.SignalStash
===============

.. code-block:: dart

   class SignalStash extends DspProcessor

Stores signal values into a memory of places and recalls them: a sample
and hold that reads from a memory, an interpolating lookup table, or an
audio-rate step sequencer.

Four signals go in each sample: the input, the sample trigger, the
advance trigger and the write index. Mirrors the engine's
`YSE::DSP::signalStash`.

Constructors
------------

.. code-block:: dart

   SignalStash({int maxSize = 1000})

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

The place the next recording is written to.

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

   void setSampleTriggerMode(StashTrigger mode)

Sets when the sample trigger fires; [StashTrigger.ascending] by default.

.. code-block:: dart

   void setAdvanceTriggerMode(StashTrigger mode)

Sets when the advance trigger fires; [StashTrigger.ascending] by default.

.. code-block:: dart

   void setDirection(MemoryDirection direction)

How the read position moves on an advance. [MemoryDirection.forward] by
default.

.. code-block:: dart

   void setMode(StashMode mode)

Sets what the output reads; [StashMode.next] by default.

.. code-block:: dart

   void setWriteMode(StashMode mode)

Sets where a recording goes; [StashMode.next] by default.

.. code-block:: dart

   void setRange(StashRange range)

How an index outside the memory is read. [StashRange.wrap] by default.

.. code-block:: dart

   void setInterpolation(StashInterpolation interpolation)

How an index between places is read. [StashInterpolation.truncate] by
default.

.. code-block:: dart

   void setDuration(int samples)

Samples a new output lasts; 0 (the default) holds it.

.. code-block:: dart

   void seed(int seed)

Seeds the random source of [MemoryDirection.random] and
[MemoryDirection.urn].

.. code-block:: dart

   void load(List<double> values)

Fills the memory with the finite [values] (up to the capacity) and sets
the size to their number.

.. code-block:: dart

   void write(double value)

Write a finite `value` at the write position, which stays.

.. code-block:: dart

   void setWritePosition(double index)

Set the write position to `index`, read as the write mode says.

.. code-block:: dart

   void advanceWrite()

Move the write position one place on, wrapping.

.. code-block:: dart

   void advance()

Move the read position as the direction says and start a duration.

.. code-block:: dart

   void capture()

Record the next sample's input whatever the sample trigger does.

.. code-block:: dart

   double value(int place)

The stored value at `place` (0 past the capacity).

.. code-block:: dart

   double processSample({required double input, required double sampleTrigger, required double advanceTrigger, required double writeIndex})

Runs one sample with the given [input], [sampleTrigger], [advanceTrigger]
and [writeIndex] and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required DspBlock sampleTrigger, required DspBlock advanceTrigger, required DspBlock writeIndex, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [sampleTrigger], [advanceTrigger] and [writeIndex] per
sample (one value per sample), into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written.

