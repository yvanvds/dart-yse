enum dsp.RecorderSampleType
===========================

.. code-block:: dart

   enum RecorderSampleType

How a [FileRecorder] stores each sample of the next file.

Values match `YSE::DSP::fileRecorder::SAMPLE_TYPE`.

Values
------

.. _recorder_sample_type.int8:

``int8``

.. _recorder_sample_type.int16:

``int16``

   The default.

.. _recorder_sample_type.int24:

``int24``

.. _recorder_sample_type.int32:

``int32``

.. _recorder_sample_type.float32:

``float32``

.. _recorder_sample_type.float64:

``float64``

.. _recorder_sample_type.mulaw:

``mulaw``

.. _recorder_sample_type.alaw:

``alaw``

Constructors
------------

.. code-block:: dart

   RecorderSampleType(this.native)

Static methods
--------------

.. code-block:: dart

   static RecorderSampleType fromNative(raw.YseDspRecorderSampleType native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRecorderSampleType native

The raw FFI enum value used by the C ABI.

