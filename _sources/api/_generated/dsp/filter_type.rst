enum dsp.FilterType
===================

.. code-block:: dart

   enum FilterType

The biquad designs a [FilterCoefficients] processor computes.

The `gain*` types scale the response by the linear gain. Values match
`YSE::DSP::filterCoefficients::TYPE`.

Values
------

.. _filter_type.off:

``off``

   No filter: the coefficients pass the input unchanged.

.. _filter_type.lowpass:

``lowpass``

.. _filter_type.highpass:

``highpass``

.. _filter_type.bandpass:

``bandpass``

.. _filter_type.bandstop:

``bandstop``

.. _filter_type.peakNotch:

``peakNotch``

   A peak or notch: boost or cut around the frequency.

.. _filter_type.lowShelf:

``lowShelf``

.. _filter_type.highShelf:

``highShelf``

.. _filter_type.resonant:

``resonant``

.. _filter_type.allpass:

``allpass``

.. _filter_type.gainLowpass:

``gainLowpass``

.. _filter_type.gainHighpass:

``gainHighpass``

.. _filter_type.gainBandpass:

``gainBandpass``

.. _filter_type.gainBandstop:

``gainBandstop``

.. _filter_type.gainResonant:

``gainResonant``

.. _filter_type.gainAllpass:

``gainAllpass``

Constructors
------------

.. code-block:: dart

   FilterType(this.native)

Static methods
--------------

.. code-block:: dart

   static FilterType fromNative(raw.YseDspFilterType native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspFilterType native

The raw FFI enum value used by the C ABI.

