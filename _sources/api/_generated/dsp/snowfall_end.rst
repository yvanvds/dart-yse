enum dsp.SnowfallEnd
====================

.. code-block:: dart

   enum SnowfallEnd

What a [Snowfall] outputs once its particle ends
([Snowfall.setEndMode]).

Values match `YSE::DSP::snowfall::END_MODE`.

Values
------

.. _snowfall_end.endValue:

``endValue``

   The end value ([Snowfall.setEndValue]).

.. _snowfall_end.currentValue:

``currentValue``

   Hold the last output.

Constructors
------------

.. code-block:: dart

   SnowfallEnd(this.native)

Static methods
--------------

.. code-block:: dart

   static SnowfallEnd fromNative(raw.YseDspSnowfallEnd native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSnowfallEnd native

The raw FFI enum value used by the C ABI.

