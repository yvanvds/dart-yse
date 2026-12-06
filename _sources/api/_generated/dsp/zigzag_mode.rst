enum dsp.ZigzagMode
===================

.. code-block:: dart

   enum ZigzagMode

What a [Zigzag.bang] and a [Zigzag] input signal do ([Zigzag.mode]).

Values match `YSE::DSP::zigzag::MODE`.

Values
------

.. _zigzag_mode.start:

``start``

   A bang jumps to the start; the input is an index.

.. _zigzag_mode.trigger:

``trigger``

   A bang jumps to the start; a falling input is a bang.

.. _zigzag_mode.step:

``step``

   A bang steps to the next point; a falling input is a bang.

Constructors
------------

.. code-block:: dart

   ZigzagMode(this.native)

Static methods
--------------

.. code-block:: dart

   static ZigzagMode fromNative(raw.YseDspZigzagMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspZigzagMode native

The raw FFI enum value used by the C ABI.

