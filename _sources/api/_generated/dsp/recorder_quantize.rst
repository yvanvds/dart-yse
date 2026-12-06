enum dsp.RecorderQuantize
=========================

.. code-block:: dart

   enum RecorderQuantize

How a [FileRecorder] quantizes integer samples.

Values match `YSE::DSP::fileRecorder::QUANTIZE`.

Values
------

.. _recorder_quantize.round:

``round``

   To the nearest step (the default).

.. _recorder_quantize.floor:

``floor``

   To the step below.

Constructors
------------

.. code-block:: dart

   RecorderQuantize(this.native)

Static methods
--------------

.. code-block:: dart

   static RecorderQuantize fromNative(raw.YseDspRecorderQuantize native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRecorderQuantize native

The raw FFI enum value used by the C ABI.

