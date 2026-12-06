enum dsp.MemoryDirection
========================

.. code-block:: dart

   enum MemoryDirection

How the read position of a [SampleHoldMemory] or [SignalStash] moves on
an advance.

Values match `YSE::DSP::sampleHoldMemory::DIRECTION` and
`YSE::DSP::signalStash::DIRECTION`.

Values
------

.. _memory_direction.forward:

``forward``

   One place on.

.. _memory_direction.reverse:

``reverse``

   One place back.

.. _memory_direction.random:

``random``

   Any place, with replacement.

.. _memory_direction.urn:

``urn``

   Each place once per round, in random order.

Constructors
------------

.. code-block:: dart

   MemoryDirection(this.native)

Static methods
--------------

.. code-block:: dart

   static MemoryDirection fromNative(raw.YseDspMemoryDirection native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspMemoryDirection native

The raw FFI enum value used by the C ABI.

