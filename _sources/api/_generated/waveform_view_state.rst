WaveformViewState
=================

.. code-block:: dart

   class WaveformViewState

The state of a waveform display (`~waveform`): the buffer and part of it
shown, the selection, and what the mouse does. The host draws the
samples; every time is in milliseconds at the buffer's own sample rate.

Read from a patcher with [PHandle.readWaveform].

Constructors
------------

.. code-block:: dart

   WaveformViewState({required this.changeNumber, required this.bufferId, required this.channel, required this.displayStart, required this.displayLength, required this.selectionStart, required this.selectionEnd, required this.line, required this.mode, required this.unit, required this.snap, required this.grid, required this.ticks, required this.offset, required this.bpm, required this.beats, required this.verticalZoom, required this.verticalOffset})

A waveform view state.

Properties
----------

.. code-block:: dart

   final int changeNumber

Counts the changes to the view, edits of the buffer included. A host
that sees the same number twice need not redraw.

.. code-block:: dart

   final int bufferId

The engine's id of the buffer shown, 0 for none.

.. code-block:: dart

   final int channel

The channel shown, counted from 1.

.. code-block:: dart

   final double displayStart

The start of the part shown.

.. code-block:: dart

   final double displayLength

The length of the part shown; 0 shows the whole buffer.

.. code-block:: dart

   final double selectionStart

The start of the selection.

.. code-block:: dart

   final double selectionEnd

The end of the selection.

.. code-block:: dart

   final double line

The play-position line, counted in [unit]; negative when hidden.

.. code-block:: dart

   final WaveformMode mode

What a mouse gesture does.

.. code-block:: dart

   final WaveformUnit unit

What [grid] and [line] are counted in.

.. code-block:: dart

   final WaveformSnap snap

What a selection snaps to.

.. code-block:: dart

   final double grid

The grid step, in milliseconds.

.. code-block:: dart

   final int ticks

How many ticks divide a grid step; 0 for none.

.. code-block:: dart

   final double offset

Where the grid starts, in milliseconds.

.. code-block:: dart

   final double bpm

The tempo for [WaveformUnit.bpm].

.. code-block:: dart

   final int beats

The beats in a bar for [WaveformUnit.bpm].

.. code-block:: dart

   final double verticalZoom

The vertical magnification.

.. code-block:: dart

   final double verticalOffset

Where the zero line sits, from -1 (bottom) to 1 (top).

Methods
-------

.. code-block:: dart

   String toString()

