dsp.DspBlock
============

.. code-block:: dart

   class DspBlock implements Finalizable

A block of samples in native memory: what a [DspProcessor] reads its
input from and writes its output to.

Allocate a block once and reuse it for every call; a chain of
processors can pass one block from each to the next, or process in
place (the same block as input and output). [samples] is a
[Float32List] view of the same memory, so filling it and reading the
result copy nothing.

The memory is freed when both the block and every [samples] view of it
are unreachable: a view you keep stays valid after the block itself is
dropped. There is no `dispose`.

Constructors
------------

.. code-block:: dart

   factory DspBlock(int length)

A block of [length] samples, all 0.

.. code-block:: dart

   factory DspBlock.fromList(List<double> values)

A block holding a copy of [values].

Static methods
--------------

.. code-block:: dart

   static int span(int? length, DspBlock first)

Internal: the span of a process call, [length] or else the length of
[first]. Throws [RangeError] when it is negative or past the end of
[first].

.. code-block:: dart

   static void check(int length, DspBlock block, String name)

Internal: throws [RangeError] when [block] is shorter than [length].

.. code-block:: dart

   static Pointer<Float> optional(int length, DspBlock? block, String name)

Internal: the native address of [block], or null; checks its length
like [check].

Properties
----------

.. code-block:: dart

   final Float32List samples

The samples, as a view of the native memory. Writes go straight to the
memory a processor reads.

.. code-block:: dart

   int get length

The number of samples.

.. code-block:: dart

   Pointer<Float> get pointer

Internal: the native address.

Methods
-------

.. code-block:: dart

   void fill(double value)

Sets every sample to [value].

.. code-block:: dart

   void clear()

Sets every sample to 0.

