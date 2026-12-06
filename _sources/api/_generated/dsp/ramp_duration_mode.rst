enum dsp.RampDurationMode
=========================

.. code-block:: dart

   enum RampDurationMode

When a [TriggeredRamp] reads its duration ([TriggeredRamp.mode]).

Values match `YSE::DSP::triggeredRamp::durationMode`.

Values
------

.. _ramp_duration_mode.atStart:

``atStart``

   At the trigger, fixed for the ramp.

.. _ramp_duration_mode.continuous:

``continuous``

   At every sample, rescaling what is left.

Constructors
------------

.. code-block:: dart

   RampDurationMode(this.native)

Static methods
--------------

.. code-block:: dart

   static RampDurationMode fromNative(raw.YseDspRampDurationMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspRampDurationMode native

The raw FFI enum value used by the C ABI.

