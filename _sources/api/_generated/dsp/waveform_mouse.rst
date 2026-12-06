enum dsp.WaveformMouse
======================

.. code-block:: dart

   enum WaveformMouse

A mouse state passed to [WaveformView.mouse].

Values match `YSE::DSP::waveformView::MOUSE`.

Values
------

.. _waveform_mouse.up:

``up``

   The button came up.

.. _waveform_mouse.down:

``down``

   The button went down.

.. _waveform_mouse.drag:

``drag``

   The mouse moved with the button down.

Constructors
------------

.. code-block:: dart

   WaveformMouse(this.native)

Static methods
--------------

.. code-block:: dart

   static WaveformMouse fromNative(raw.YseDspWaveformMouse native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveformMouse native

The raw FFI enum value used by the C ABI.

