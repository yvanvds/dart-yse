enum dsp.TableExtend
====================

.. code-block:: dart

   enum TableExtend

What a [TableLookup] reads outside its table.

Values match `YSE::DSP::tableLookup::outOfRange`.

Values
------

.. _table_extend.zero:

``zero``

   0 (the default).

.. _table_extend.extend:

``extend``

   The first or the last entry.

.. _table_extend.wrap:

``wrap``

   The entry a repeating table reaches.

.. _table_extend.hold:

``hold``

   The output as it was.

Constructors
------------

.. code-block:: dart

   TableExtend(this.native)

Static methods
--------------

.. code-block:: dart

   static TableExtend fromNative(raw.YseDspTableExtend native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspTableExtend native

The raw FFI enum value used by the C ABI.

