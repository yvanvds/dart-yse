enum dsp.ZigzagLoop
===================

.. code-block:: dart

   enum ZigzagLoop

What a [Zigzag] does at the end of its range ([Zigzag.loopMode]).

Values match `YSE::DSP::zigzag::LOOP`.

Values
------

.. _zigzag_loop.off:

``off``

   Stop.

.. _zigzag_loop.on:

``on``

   Start again from the other end.

.. _zigzag_loop.pendulum:

``pendulum``

   Turn round.

Constructors
------------

.. code-block:: dart

   ZigzagLoop(this.native)

Static methods
--------------

.. code-block:: dart

   static ZigzagLoop fromNative(raw.YseDspZigzagLoop native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspZigzagLoop native

The raw FFI enum value used by the C ABI.

