enum dsp.DesignResponse
=======================

.. code-block:: dart

   enum DesignResponse

The shape of a [FilterDesign]'s response.

Values match `YSE::DSP::filterDesign::RESPONSE`.

Values
------

.. _design_response.lowpass:

``lowpass``

.. _design_response.highpass:

``highpass``

.. _design_response.bandpass:

``bandpass``

.. _design_response.bandstop:

``bandstop``

Constructors
------------

.. code-block:: dart

   DesignResponse(this.native)

Static methods
--------------

.. code-block:: dart

   static DesignResponse fromNative(raw.YseDspDesignResponse native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspDesignResponse native

The raw FFI enum value used by the C ABI.

