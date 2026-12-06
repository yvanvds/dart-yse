enum dsp.StepFunctionSync
=========================

.. code-block:: dart

   enum StepFunctionSync

When a new [StepFunction] breakpoint pattern takes effect
([StepFunction.setSyncUpdate]).

Values match `YSE::DSP::stepFunction::SYNC`.

Values
------

.. _step_function_sync.immediate:

``immediate``

   On the next sample.

.. _step_function_sync.inputReset:

``inputReset``

   When the input next wraps.

.. _step_function_sync.sequenceEnd:

``sequenceEnd``

   When the sequence completes.

Constructors
------------

.. code-block:: dart

   StepFunctionSync(this.native)

Static methods
--------------

.. code-block:: dart

   static StepFunctionSync fromNative(raw.YseDspStepFunctionSync native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStepFunctionSync native

The raw FFI enum value used by the C ABI.

