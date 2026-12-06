enum dsp.StashRange
===================

.. code-block:: dart

   enum StashRange

How a [SignalStash] reads an index outside its memory
([SignalStash.setRange]).

Values match `YSE::DSP::signalStash::RANGE`.

Values
------

.. _stash_range.zero:

``zero``

   Reads 0; a write is dropped.

.. _stash_range.extend:

``extend``

   Reads the first or the last place.

.. _stash_range.wrap:

``wrap``

   Wraps into the size: with size 128, 130 is place 2.

.. _stash_range.keep:

``keep``

   Changes nothing: the output keeps its value and a write is dropped.

Constructors
------------

.. code-block:: dart

   StashRange(this.native)

Static methods
--------------

.. code-block:: dart

   static StashRange fromNative(raw.YseDspStashRange native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStashRange native

The raw FFI enum value used by the C ABI.

