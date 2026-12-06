enum dsp.BitMode
================

.. code-block:: dart

   enum BitMode

How the bit operators ([Bitwise], [Bitnot], [Bitshift]) read their
operands: as the bit pattern of the float (1.0 is `0x3F800000`) or as
the 32-bit integer it converts to (toward zero, saturating, NaN as 0).

Values match `YSE::DSP::BIT_MODE`.

Values
------

.. _bit_mode.bits:

``bits``

   Both operands as their float bit pattern (the default).

.. _bit_mode.integer:

``integer``

   Both operands converted to 32-bit integers.

.. _bit_mode.bitsInteger:

``bitsInteger``

   The left operand as its bit pattern, the right one an integer.

.. _bit_mode.integerBits:

``integerBits``

   The left operand an integer, the right one as its bit pattern.

Constructors
------------

.. code-block:: dart

   BitMode(this.native)

Static methods
--------------

.. code-block:: dart

   static BitMode fromNative(raw.YseDspBitMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspBitMode native

The raw FFI enum value used by the C ABI.

