enum dsp.AverageMode
====================

.. code-block:: dart

   enum AverageMode

What a [MovingAverage] averages.

Values match `YSE::DSP::movingAverage::MODE`.

Values
------

.. _average_mode.bipolar:

``bipolar``

   The samples themselves (the default).

.. _average_mode.absolute:

``absolute``

   Their absolute values.

.. _average_mode.rms:

``rms``

   The root mean square.

Constructors
------------

.. code-block:: dart

   AverageMode(this.native)

Static methods
--------------

.. code-block:: dart

   static AverageMode fromNative(raw.YseDspAverageMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspAverageMode native

The raw FFI enum value used by the C ABI.

