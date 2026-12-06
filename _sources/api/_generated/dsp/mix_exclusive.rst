enum dsp.MixExclusive
=====================

.. code-block:: dart

   enum MixExclusive

What a new connection of a [MixMatrix] disconnects.

Values match `YSE::DSP::mixMatrix`'s `EXCLUSIVE_*` constants.

Values
------

.. _mix_exclusive.off:

``off``

   No connection limits another (the default).

.. _mix_exclusive.inputs:

``inputs``

   An input reaches one output at a time.

.. _mix_exclusive.outputs:

``outputs``

   An output hears one input at a time.

.. _mix_exclusive.both:

``both``

   An input reaches one output and an output hears one input at a time.

Constructors
------------

.. code-block:: dart

   MixExclusive(this.native)

Static methods
--------------

.. code-block:: dart

   static MixExclusive fromNative(raw.YseDspMixExclusive native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspMixExclusive native

The raw FFI enum value used by the C ABI.

