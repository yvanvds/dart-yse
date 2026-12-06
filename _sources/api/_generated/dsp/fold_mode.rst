enum dsp.FoldMode
=================

.. code-block:: dart

   enum FoldMode

What a [Fold] processor does with a sample outside its range.

Values match `YSE::DSP::fold::MODE`.

Values
------

.. _fold_mode.fold:

``fold``

   Reflected back from the limits (the default).

.. _fold_mode.wrap:

``wrap``

   Carried around to the other side.

.. _fold_mode.clip:

``clip``

   Pinned to the nearest limit.

Constructors
------------

.. code-block:: dart

   FoldMode(this.native)

Static methods
--------------

.. code-block:: dart

   static FoldMode fromNative(raw.YseDspFoldMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspFoldMode native

The raw FFI enum value used by the C ABI.

