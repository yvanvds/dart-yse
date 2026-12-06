enum dsp.CompressorDetector
===========================

.. code-block:: dart

   enum CompressorDetector

Level-detector mode of a [Compressor], and of every band of a
[MultibandCompressor] (`package:yse/dsp.dart`).

Values match `YSE::DSP::MODULES::compressorDetector` (see `compressor.hpp`).

Values
------

.. _compressor_detector.peak:

``peak``

   Instantaneous linked peak.

.. _compressor_detector.rms:

``rms``

   Short mean-square window.

Constructors
------------

.. code-block:: dart

   CompressorDetector(this.native)

Static methods
--------------

.. code-block:: dart

   static CompressorDetector fromNative(raw.YseCompressorDetector native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseCompressorDetector native

