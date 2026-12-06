enum dsp.CompareOp
==================

.. code-block:: dart

   enum CompareOp

The test of a [Compare] processor: 1 where `input OP right` holds.

Values match `YSE::DSP::compare::OP`.

Values
------

.. _compare_op.equal:

``equal``

   `input == right` (the default).

.. _compare_op.notEqual:

``notEqual``

   `input != right`.

.. _compare_op.greater:

``greater``

   `input > right`.

.. _compare_op.greaterEqual:

``greaterEqual``

   `input >= right`.

.. _compare_op.less:

``less``

   `input < right`.

.. _compare_op.lessEqual:

``lessEqual``

   `input <= right`.

Constructors
------------

.. code-block:: dart

   CompareOp(this.native)

Static methods
--------------

.. code-block:: dart

   static CompareOp fromNative(raw.YseDspCompareOp native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspCompareOp native

The raw FFI enum value used by the C ABI.

