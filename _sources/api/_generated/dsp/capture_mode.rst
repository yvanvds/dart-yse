enum dsp.CaptureMode
====================

.. code-block:: dart

   enum CaptureMode

Which samples a full [SampleCapture] keeps.

Values match `YSE::DSP::sampleCapture::MODE`.

Values
------

.. _capture_mode.last:

``last``

   The most recent ones (the default).

.. _capture_mode.first:

``first``

   The first ones, until cleared.

Constructors
------------

.. code-block:: dart

   CaptureMode(this.native)

Static methods
--------------

.. code-block:: dart

   static CaptureMode fromNative(raw.YseDspCaptureMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspCaptureMode native

The raw FFI enum value used by the C ABI.

