enum dsp.WaveformOutput
=======================

.. code-block:: dart

   enum WaveformOutput

When a [WaveformView] gesture reports the selection.

Values match `YSE::DSP::waveformView::OUTPUT`.

Values
------

.. _waveform_output.none:

``none``

   Never.

.. _waveform_output.down:

``down``

   When the button goes down.

.. _waveform_output.up:

``up``

   When the button comes up.

.. _waveform_output.downup:

``downup``

   When the button goes down and when it comes up.

.. _waveform_output.continuous:

``continuous``

   Down, every drag and up (the default).

Constructors
------------

.. code-block:: dart

   WaveformOutput(this.native)

Static methods
--------------

.. code-block:: dart

   static WaveformOutput fromNative(raw.YseDspWaveformOutput native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveformOutput native

The raw FFI enum value used by the C ABI.

