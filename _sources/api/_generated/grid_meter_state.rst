GridMeterState
==============

.. code-block:: dart

   class GridMeterState

What a grid of level meters (`~gridmeter`) shows: a brightness and a
mute state per cell, one cell per signal inlet.

Read from a patcher with [PHandle.readGridMeter].

Constructors
------------

.. code-block:: dart

   GridMeterState({required this.levels, required this.muted})

A grid of [levels] and [muted] states, one each per cell.

Properties
----------

.. code-block:: dart

   final Float32List levels

Each cell's brightness: 0 at the bottom of the meter's range
(`-range` dB), 1 at 0 dB, above 1 when the signal is louder than
0 dB.

.. code-block:: dart

   final List<bool> muted

Each cell's mute state, `true` for muted.

.. code-block:: dart

   int get cells

How many cells the grid has.

Methods
-------

.. code-block:: dart

   String toString()

