dsp.SampleCapture
=================

.. code-block:: dart

   class SampleCapture extends DspProcessor

Stores up to [capacity] samples of a signal to read back and inspect:
the most recent ones, or the first since [clear] ([mode]).

Mirrors the engine's `YSE::DSP::sampleCapture`.

Constructors
------------

.. code-block:: dart

   SampleCapture({int capacity = 4096})

A store of [capacity] samples, clamped to 1 .. 1048576.

Static accessors
----------------

.. code-block:: dart

   static const int maxIndices

The most block positions [indices] takes.

Properties
----------

.. code-block:: dart

   List<int> get indices

.. code-block:: dart

   set indices(List<int> positions)

The positions in each 128-sample block whose samples are stored,
ascending; empty (the default) stores every sample.

Setting it takes the first [maxIndices] positions, sorted, duplicates
dropped; an empty list stores every sample again.

.. code-block:: dart

   CaptureMode get mode

.. code-block:: dart

   set mode(CaptureMode value)

Which samples a full store keeps; [CaptureMode.last] by default. Setting
it keeps what is stored.

.. code-block:: dart

   int get size

How many samples are held, at most [capacity].

.. code-block:: dart

   int get capacity

How many samples the store holds when full, fixed at construction.

.. code-block:: dart

   bool get isFull

Whether [size] has reached [capacity]. In [CaptureMode.first] the store
then ignores new samples.

Methods
-------

.. code-block:: dart

   void processSample(double input)

Takes one sample, [input]. Stores it.

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken.
Stores every sample, or those at [indices] of each 128-sample block.

.. code-block:: dart

   double sample(int index)

Held sample [index], 0 the oldest; 0 past [size].

.. code-block:: dart

   Float32List samples()

The held samples, oldest first.

.. code-block:: dart

   void clear()

Empties the store; the capacity, the mode and the indices stay.

