enum dsp.StretchQuality
=======================

.. code-block:: dart

   enum StretchQuality

The analysis frame and overlap of a [TimeStretch].

Values match `YSE::DSP::timeStretch::QUALITY`.

Values
------

.. _stretch_quality.basic:

``basic``

   1024-sample frames, overlap 4.

.. _stretch_quality.good:

``good``

   2048-sample frames, overlap 4.

.. _stretch_quality.better:

``better``

   2048-sample frames, overlap 8 (the default).

.. _stretch_quality.best:

``best``

   4096-sample frames, overlap 8.

Constructors
------------

.. code-block:: dart

   StretchQuality(this.native)

Static methods
--------------

.. code-block:: dart

   static StretchQuality fromNative(raw.YseDspStretchQuality native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStretchQuality native

The raw FFI enum value used by the C ABI.

