enum dsp.WaveformUnit
=====================

.. code-block:: dart

   enum WaveformUnit

What a `~waveform` grid and play-position line are counted in
([WaveformViewState.unit]).

Values match `YSE::DSP::waveformView::UNIT`.

Values
------

.. _waveform_unit.ms:

``ms``

   Milliseconds.

.. _waveform_unit.samples:

``samples``

   Samples at the buffer's own rate.

.. _waveform_unit.phase:

``phase``

   A fraction of the buffer's length.

.. _waveform_unit.bpm:

``bpm``

   Bars (the grid) and beats (the line) at [WaveformViewState.bpm].

Constructors
------------

.. code-block:: dart

   WaveformUnit(this.native)

Static methods
--------------

.. code-block:: dart

   static WaveformUnit fromNative(raw.YseDspWaveformUnit native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveformUnit native

The raw FFI enum value used by the C ABI.

