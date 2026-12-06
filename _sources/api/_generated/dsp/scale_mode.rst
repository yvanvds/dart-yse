enum dsp.ScaleMode
==================

.. code-block:: dart

   enum ScaleMode

The mapping formula of a [Scale] processor.

Values match `YSE::DSP::scale::MODE`.

Values
------

.. _scale_mode.modern:

``modern``

   A power curve on the normalized input (the default).

.. _scale_mode.classic:

``classic``

   The legacy "linedrive" formula.

.. _scale_mode.modernInverse:

``modernInverse``

   [modern], inverted for a downward output range.

Constructors
------------

.. code-block:: dart

   ScaleMode(this.native)

Static methods
--------------

.. code-block:: dart

   static ScaleMode fromNative(raw.YseDspScaleMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspScaleMode native

The raw FFI enum value used by the C ABI.

