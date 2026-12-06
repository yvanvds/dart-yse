enum dsp.GrooveLoop
===================

.. code-block:: dart

   enum GrooveLoop

What a [GroovePlayer] does at its loop points.

Values match `YSE::DSP::GROOVE_LOOP` (see
`dsp/sampling/groovePlayer.hpp`).

Values
------

.. _groove_loop.off:

``off``

   Play through them, to an end of the buffer (the default).

.. _groove_loop.on:

``on``

   Jump back to the other loop point.

.. _groove_loop.pendulum:

``pendulum``

   Turn round: back and forth.

Constructors
------------

.. code-block:: dart

   GrooveLoop(this.native)

Static methods
--------------

.. code-block:: dart

   static GrooveLoop fromNative(raw.YseDspGrooveLoop native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspGrooveLoop native

The raw FFI enum value used by the C ABI.

