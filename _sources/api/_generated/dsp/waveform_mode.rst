enum dsp.WaveformMode
=====================

.. code-block:: dart

   enum WaveformMode

What a mouse gesture does on a `~waveform` display
([WaveformViewState.mode]).

Values match `YSE::DSP::waveformView::MODE` (see
`dsp/sampling/waveformView.hpp`).

Values
------

.. _waveform_mode.none:

``none``

   Nothing but the mouse outlet: display only.

.. _waveform_mode.select:

``select``

   The selection runs from the click to the mouse.

.. _waveform_mode.loop:

``loop``

   The selection edge nearer the click follows the mouse.

.. _waveform_mode.move:

``move``

   Dragging scrolls and zooms the display.

.. _waveform_mode.draw:

``draw``

   Dragging writes the samples under the mouse into the buffer.

Constructors
------------

.. code-block:: dart

   WaveformMode(this.native)

Static methods
--------------

.. code-block:: dart

   static WaveformMode fromNative(raw.YseDspWaveformMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveformMode native

The raw FFI enum value used by the C ABI.

