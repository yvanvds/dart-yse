enum dsp.RecorderFileType
=========================

.. code-block:: dart

   enum RecorderFileType

The kind of file a [FileRecorder] makes ([FileRecorder.open]).

Values match `YSE::DSP::fileRecorder::FILE_TYPE`.

Values
------

.. _recorder_file_type.auto:

``auto``

   From the path's extension; AIFF for an extension it does not know.

.. _recorder_file_type.aiff:

``aiff``

.. _recorder_file_type.wav:

``wav``

.. _recorder_file_type.flac:

``flac``

   8, 16 or 24-bit integers; 24-bit for any other sample type.

.. _recorder_file_type.ogg:

``ogg``

   Ogg Vorbis; it takes no sample type.

.. _recorder_file_type.au:

``au``

.. _recorder_file_type.caf:

``caf``

.. _recorder_file_type.w64:

``w64``

.. _recorder_file_type.headerless:

``headerless``

   Raw samples without a header.

Constructors
------------

.. code-block:: dart

   RecorderFileType(this.native)

Static methods
--------------

.. code-block:: dart

   static RecorderFileType fromNative(raw.YseDspRecorderFileType native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRecorderFileType native

The raw FFI enum value used by the C ABI.

