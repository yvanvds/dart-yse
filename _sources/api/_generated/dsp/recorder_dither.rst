enum dsp.RecorderDither
=======================

.. code-block:: dart

   enum RecorderDither

What a [FileRecorder] adds before it quantizes integer samples.

Values match `YSE::DSP::fileRecorder::DITHER`.

Values
------

.. _recorder_dither.off:

``off``

   Nothing (the default).

.. _recorder_dither.triangular:

``triangular``

   Triangular noise of one step either way.

.. _recorder_dither.noiseShaped:

``noiseShaped``

   Triangular noise with first-order error feedback.

Constructors
------------

.. code-block:: dart

   RecorderDither(this.native)

Static methods
--------------

.. code-block:: dart

   static RecorderDither fromNative(raw.YseDspRecorderDither native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRecorderDither native

The raw FFI enum value used by the C ABI.

