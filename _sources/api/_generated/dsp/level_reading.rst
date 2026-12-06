dsp.LevelReading
================

.. code-block:: dart

   class LevelReading

What a [LevelMeter] shows, as one consistent reading ([LevelMeter.read]).

Constructors
------------

.. code-block:: dart

   LevelReading({required this.level, required this.levelDb, required this.peakHold, required this.peakHoldDb, required this.clipped})

A reading.

Properties
----------

.. code-block:: dart

   final double level

The level after the ballistics, as an amplitude.

.. code-block:: dart

   final double levelDb

The level in dB, the offset included; -200 for silence.

.. code-block:: dart

   final double peakHold

The held peak, as an amplitude.

.. code-block:: dart

   final double peakHoldDb

The held peak in dB, the offset included; -200 for silence.

.. code-block:: dart

   final bool clipped

Whether a sample above 1 in magnitude came by since the last
[LevelMeter.clear].

.. code-block:: dart

   int get hashCode

Methods
-------

.. code-block:: dart

   bool ==(Object other)

.. code-block:: dart

   String toString()

