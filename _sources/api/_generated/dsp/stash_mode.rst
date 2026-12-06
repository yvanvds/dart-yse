enum dsp.StashMode
==================

.. code-block:: dart

   enum StashMode

Where a [SignalStash] recording goes, or what its output reads.

Values match `YSE::DSP::signalStash::MODE`.

Values
------

.. _stash_mode.next:

``next``

   The write or read position.

.. _stash_mode.indexed:

``indexed``

   The place an index names. (`INDEX` in C++; `index` is taken by every
   Dart enum.)

.. _stash_mode.normalized:

``normalized``

   An index as a 0 .. 1 share of the size.

Constructors
------------

.. code-block:: dart

   StashMode(this.native)

Static methods
--------------

.. code-block:: dart

   static StashMode fromNative(raw.YseDspStashMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStashMode native

The raw FFI enum value used by the C ABI.

