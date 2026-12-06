enum WaveformSnap
=================

.. code-block:: dart

   enum WaveformSnap

What a `~waveform` selection snaps to ([WaveformViewState.snap]).

Values match `YSE::DSP::waveformView::SNAP`.

Values
------

.. _waveform_snap.none:

``none``

.. _waveform_snap.grid:

``grid``

   The grid.

.. _waveform_snap.tick:

``tick``

   The grid divided by [WaveformViewState.ticks].

.. _waveform_snap.zero:

``zero``

   The nearest zero crossing of the channel shown.

Constructors
------------

.. code-block:: dart

   WaveformSnap(this.native)

Properties
----------

.. code-block:: dart

   final raw.YseDspWaveformSnap native

The raw FFI enum value used by the C ABI.

