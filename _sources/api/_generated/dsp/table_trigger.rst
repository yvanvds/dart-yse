enum dsp.TableTrigger
=====================

.. code-block:: dart

   enum TableTrigger

What a [TableLookup] counts as a trigger in [TableMode.increment] and
[TableMode.random].

Values match `YSE::DSP::tableLookup::triggerMode`.

Values
------

.. _table_trigger.rising:

``rising``

   A change from 0 to anything else (the default).

.. _table_trigger.change:

``change``

   Any change.

Constructors
------------

.. code-block:: dart

   TableTrigger(this.native)

Static methods
--------------

.. code-block:: dart

   static TableTrigger fromNative(raw.YseDspTableTrigger native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspTableTrigger native

The raw FFI enum value used by the C ABI.

