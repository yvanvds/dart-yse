enum dsp.BandMode
=================

.. code-block:: dart

   enum BandMode

What one band of a [FilterBands] editor is.

[lowpass] .. [allpass] are the [FilterType] designs of the same name;
[display] is a band given as five coefficients. Values match
`YSE::DSP::filterBands::MODE`.

Values
------

.. _band_mode.display:

``display``

   A band given as coefficients ([FilterBands.setCoefficients]).

.. _band_mode.lowpass:

``lowpass``

.. _band_mode.highpass:

``highpass``

.. _band_mode.bandpass:

``bandpass``

.. _band_mode.bandstop:

``bandstop``

.. _band_mode.peakNotch:

``peakNotch``

   A peak or notch: boost or cut around the frequency.

.. _band_mode.lowShelf:

``lowShelf``

.. _band_mode.highShelf:

``highShelf``

.. _band_mode.resonant:

``resonant``

.. _band_mode.allpass:

``allpass``

Constructors
------------

.. code-block:: dart

   BandMode(this.native)

Static methods
--------------

.. code-block:: dart

   static BandMode fromNative(raw.YseDspBandMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspBandMode native

The raw FFI enum value used by the C ABI.

