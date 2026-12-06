enum dsp.LevelBallistics
========================

.. code-block:: dart

   enum LevelBallistics

The standard meters a [LevelMeter] can imitate
([LevelMeter.setBallistics]): an attack, a release and an offset each.

Values match `YSE::DSP::levelMeter::BALLISTICS`.

Values
------

.. _level_ballistics.fast:

``fast``

   No ballistics, no offset.

.. _level_ballistics.vu:

``vu``

   A VU meter: 330 ms, 330 ms, -20 dB.

.. _level_ballistics.din:

``din``

   A DIN 45406 PPM: 10 ms, 1500 ms, -14 dB.

.. _level_ballistics.bbc:

``bbc``

   A BBC PPM: 10 ms, 3000 ms, -14 dB.

.. _level_ballistics.nordic:

``nordic``

   A Nordic PPM: 5 ms, 2000 ms, -14 dB.

.. _level_ballistics.ebu:

``ebu``

   An EBU digital meter: 0 ms, 1500 ms, -14 dB.

Constructors
------------

.. code-block:: dart

   LevelBallistics(this.native)

Static methods
--------------

.. code-block:: dart

   static LevelBallistics fromNative(raw.YseDspLevelBallistics native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspLevelBallistics native

The raw FFI enum value used by the C ABI.

