enum dsp.TableInterp
====================

.. code-block:: dart

   enum TableInterp

How a [TableLookup] reads between two entries.

Values match `YSE::DSP::tableLookup::interpolation`.

Values
------

.. _table_interp.none:

``none``

   The entry at or below the index (the default).

.. _table_interp.linear:

``linear``

   A straight line between the two around it.

.. _table_interp.round:

``round``

   The nearest entry.

Constructors
------------

.. code-block:: dart

   TableInterp(this.native)

Static methods
--------------

.. code-block:: dart

   static TableInterp fromNative(raw.YseDspTableInterp native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspTableInterp native

The raw FFI enum value used by the C ABI.

