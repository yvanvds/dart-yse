enum dsp.SpectrumMode
=====================

.. code-block:: dart

   enum SpectrumMode

What the bins of a [SpectrumFrame] hold.

Values match `YSE::DSP::spectrumAnalyzer::MODE` (see
`dsp/analysis/spectrumAnalyzer.hpp`).

Values
------

.. _spectrum_mode.amplitude:

``amplitude``

   Each bin's amplitude, scaled so a sine reads its own amplitude.

.. _spectrum_mode.phase:

``phase``

   Each bin's phase in radians.

Constructors
------------

.. code-block:: dart

   SpectrumMode(this.native)

Static methods
--------------

.. code-block:: dart

   static SpectrumMode fromNative(raw.YseDspSpectrumMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSpectrumMode native

The raw FFI enum value used by the C ABI.

