enum dsp.TableMode
==================

.. code-block:: dart

   enum TableMode

What the input of a [TableLookup] is.

Values match `YSE::DSP::tableLookup::inputMode`.

Values
------

.. _table_mode.lookup:

``lookup``

   The input is the index (the default).

.. _table_mode.increment:

``increment``

   A trigger steps to the next entry.

.. _table_mode.random:

``random``

   A trigger draws an entry at random, in proportion to its value.

Constructors
------------

.. code-block:: dart

   TableMode(this.native)

Static methods
--------------

.. code-block:: dart

   static TableMode fromNative(raw.YseDspTableMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspTableMode native

The raw FFI enum value used by the C ABI.

