enum dsp.LevelDetector
======================

.. code-block:: dart

   enum LevelDetector

What a [LevelMeter] measures over a window.

Values match `YSE::DSP::levelMeter::DETECTOR`.

Values
------

.. _level_detector.peak:

``peak``

   The largest absolute sample (the default).

.. _level_detector.rms:

``rms``

   The root mean square of the window.

Constructors
------------

.. code-block:: dart

   LevelDetector(this.native)

Static methods
--------------

.. code-block:: dart

   static LevelDetector fromNative(raw.YseDspLevelDetector native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspLevelDetector native

The raw FFI enum value used by the C ABI.

