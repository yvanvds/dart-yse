enum dsp.SashMode
=================

.. code-block:: dart

   enum SashMode

How a [SampleHoldMemory] reads its advance trigger
([SampleHoldMemory.setMode]).

Values match `YSE::DSP::sampleHoldMemory::MODE`.

Values
------

.. _sash_mode.level:

``level``

   A rise past the level advances.

.. _sash_mode.indexed:

``indexed``

   The trigger is the read position. (`INDEX` in C++; `index` is taken by
   every Dart enum.)

.. _sash_mode.subdivision:

``subdivision``

   The trigger is a phase across the memory.

Constructors
------------

.. code-block:: dart

   SashMode(this.native)

Static methods
--------------

.. code-block:: dart

   static SashMode fromNative(raw.YseDspSashMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSashMode native

The raw FFI enum value used by the C ABI.

