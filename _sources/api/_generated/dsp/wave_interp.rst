enum dsp.WaveInterp
===================

.. code-block:: dart

   enum WaveInterp

How a [WaveReader] reads between two samples.

Values match `YSE::DSP::waveReader::interpolation`.

Values
------

.. _wave_interp.none:

``none``

.. _wave_interp.linear:

``linear``

   The default.

.. _wave_interp.linearLow:

``linearLow``

   Reads as [linear].

.. _wave_interp.cosine:

``cosine``

.. _wave_interp.cubic:

``cubic``

.. _wave_interp.spline:

``spline``

.. _wave_interp.hermite:

``hermite``

   Shaped by [WaveReader.bias] and [WaveReader.tension].

Constructors
------------

.. code-block:: dart

   WaveInterp(this.native)

Static methods
--------------

.. code-block:: dart

   static WaveInterp fromNative(raw.YseDspWaveInterp native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveInterp native

The raw FFI enum value used by the C ABI.

