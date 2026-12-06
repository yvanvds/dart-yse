enum dsp.BitwiseOp
==================

.. code-block:: dart

   enum BitwiseOp

The operation of a [Bitwise] processor.

Values match `YSE::DSP::bitwise::OP`.

Values
------

.. _bitwise_op.and:

``and``

   1 where both operands have a 1 (the default).

.. _bitwise_op.or:

``or``

   1 where either operand has a 1.

.. _bitwise_op.xor:

``xor``

   1 where exactly one operand has a 1.

Constructors
------------

.. code-block:: dart

   BitwiseOp(this.native)

Static methods
--------------

.. code-block:: dart

   static BitwiseOp fromNative(raw.YseDspBitwiseOp native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspBitwiseOp native

The raw FFI enum value used by the C ABI.

