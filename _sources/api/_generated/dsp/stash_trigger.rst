enum dsp.StashTrigger
=====================

.. code-block:: dart

   enum StashTrigger

When a [SignalStash] trigger fires.

Values match `YSE::DSP::signalStash::TRIGGER_MODE`.

Values
------

.. _stash_trigger.ascending:

``ascending``

   From at or below the level to above it.

.. _stash_trigger.descending:

``descending``

   From at or above the level to below it.

.. _stash_trigger.both:

``both``

   [ascending] or [descending].

.. _stash_trigger.equals:

``equals``

   Every sample equal to the level.

.. _stash_trigger.zeroToNonzero:

``zeroToNonzero``

   From 0 to any other value; the level is ignored.

.. _stash_trigger.nonzeroToZero:

``nonzeroToZero``

   From any other value to 0; the level is ignored.

.. _stash_trigger.phase:

``phase``

   Passing the level as a 0 .. 1 phase in either direction, so level 0
   fires at each reset of a phasor of either sign.

Constructors
------------

.. code-block:: dart

   StashTrigger(this.native)

Static methods
--------------

.. code-block:: dart

   static StashTrigger fromNative(raw.YseDspStashTrigger native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStashTrigger native

The raw FFI enum value used by the C ABI.

