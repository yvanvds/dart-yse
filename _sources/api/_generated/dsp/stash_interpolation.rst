enum dsp.StashInterpolation
===========================

.. code-block:: dart

   enum StashInterpolation

How a [SignalStash] reads an index between places
([SignalStash.setInterpolation]).

Values match `YSE::DSP::signalStash::INTERPOLATION`.

Values
------

.. _stash_interpolation.truncate:

``truncate``

   Rounds down.

.. _stash_interpolation.linear:

``linear``

   Mixes the place below and the one above (playback only; a write
   rounds down).

.. _stash_interpolation.round:

``round``

   Rounds to the nearest place.

Constructors
------------

.. code-block:: dart

   StashInterpolation(this.native)

Static methods
--------------

.. code-block:: dart

   static StashInterpolation fromNative(raw.YseDspStashInterpolation native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStashInterpolation native

The raw FFI enum value used by the C ABI.

