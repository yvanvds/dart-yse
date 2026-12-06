MeterState
==========

.. code-block:: dart

   class MeterState

What a peak meter (`~meter`) or an RMS level meter (`~levelmeter`)
shows.

Read from a patcher with [PHandle.readMeter] or [PHandle.readLevelMeter].

Constructors
------------

.. code-block:: dart

   MeterState({required this.level, required this.heldPeak, required this.clip})

A reading of [level], [heldPeak] and [clip].

Properties
----------

.. code-block:: dart

   final double level

The level. For a `~meter` the peak amplitude of the last update
interval (1 is 0 dBFS); for a `~levelmeter` the RMS reading in dB
relative to its offset, -200 for silence.

.. code-block:: dart

   final double heldPeak

The highest [level] within the hold time, in the same unit.

.. code-block:: dart

   final bool clip

Whether a sample went above 1 in magnitude since the last `clear`.

.. code-block:: dart

   int get hashCode

Methods
-------

.. code-block:: dart

   bool ==(Object other)

.. code-block:: dart

   String toString()

