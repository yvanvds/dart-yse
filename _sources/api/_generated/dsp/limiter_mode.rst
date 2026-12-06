enum dsp.LimiterMode
====================

.. code-block:: dart

   enum LimiterMode

How the gain of a [Limiter] recovers after a peak.

Values match `YSE::DSP::lookaheadLimiter::MODE`.

Values
------

.. _limiter_mode.linear:

``linear``

   A straight line from gain 0 to 1 in the release time.

.. _limiter_mode.exponential:

``exponential``

   A one-pole curve, the release time its time constant (the default).

Constructors
------------

.. code-block:: dart

   LimiterMode(this.native)

Static methods
--------------

.. code-block:: dart

   static LimiterMode fromNative(raw.YseDspLimiterMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspLimiterMode native

The raw FFI enum value used by the C ABI.

