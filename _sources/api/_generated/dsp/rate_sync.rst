enum dsp.RateSync
=================

.. code-block:: dart

   enum RateSync

When a [PhasorRate] ramp is brought back in phase ([PhasorRate.sync]).

Values match `YSE::DSP::phasorRate::syncMode`.

Values
------

.. _rate_sync.cycle:

``cycle``

   At every input wrap.

.. _rate_sync.lock:

``lock``

   Whenever the multiplier changes.

.. _rate_sync.off:

``off``

   Never.

Constructors
------------

.. code-block:: dart

   RateSync(this.native)

Static methods
--------------

.. code-block:: dart

   static RateSync fromNative(raw.YseDspRateSync native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRateSync native

The raw FFI enum value used by the C ABI.

