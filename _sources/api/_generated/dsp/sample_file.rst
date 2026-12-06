enum dsp.SampleFile
===================

.. code-block:: dart

   enum SampleFile

The file format [SampleBuffer.write] saves a buffer as.

Values match `YSE::DSP::SAMPLE_FILE`.

Values
------

.. _sample_file.auto:

``auto``

   From the extension: `.aif` / `.aiff` is AIFF, `.flac` FLAC, anything else WAV.

.. _sample_file.wav:

``wav``

   WAV, 32-bit float.

.. _sample_file.aiff:

``aiff``

   AIFF, 32-bit float.

.. _sample_file.flac:

``flac``

   FLAC, 24-bit integer.

Constructors
------------

.. code-block:: dart

   SampleFile(this.native)

Static methods
--------------

.. code-block:: dart

   static SampleFile fromNative(raw.YseDspSampleFile native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSampleFile native

The raw FFI enum value used by the C ABI.

