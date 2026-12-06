enum dsp.StepCounterSync
========================

.. code-block:: dart

   enum StepCounterSync

When a new [StepCounter] count sequence takes effect
([StepCounter.setSyncUpdate]).

Values match `YSE::DSP::stepCounter::SYNC`.

Values
------

.. _step_counter_sync.immediate:

``immediate``

   At once.

.. _step_counter_sync.afterStep:

``afterStep``

   At the end of the step playing.

.. _step_counter_sync.afterSequence:

``afterSequence``

   At the end of the last step.

Constructors
------------

.. code-block:: dart

   StepCounterSync(this.native)

Static methods
--------------

.. code-block:: dart

   static StepCounterSync fromNative(raw.YseDspStepCounterSync native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStepCounterSync native

The raw FFI enum value used by the C ABI.

