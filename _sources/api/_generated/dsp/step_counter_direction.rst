enum dsp.StepCounterDirection
=============================

.. code-block:: dart

   enum StepCounterDirection

Which jumps of the input a [StepCounter] counts
([StepCounter.setDirection]).

Values match `YSE::DSP::stepCounter::DIRECTION`.

Values
------

.. _step_counter_direction.both:

``both``

   Rises and falls.

.. _step_counter_direction.up:

``up``

   Rises only.

.. _step_counter_direction.down:

``down``

   Falls only.

Constructors
------------

.. code-block:: dart

   StepCounterDirection(this.native)

Static methods
--------------

.. code-block:: dart

   static StepCounterDirection fromNative(raw.YseDspStepCounterDirection native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStepCounterDirection native

The raw FFI enum value used by the C ABI.

