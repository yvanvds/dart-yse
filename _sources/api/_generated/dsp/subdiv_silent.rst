enum dsp.SubdivSilent
=====================

.. code-block:: dart

   enum SubdivSilent

The index a [PhasorSubdiv] reports for a sub-ramp that does not play
([PhasorSubdiv.silentMode]).

Values match `YSE::DSP::phasorSubdiv::silent`.

Values
------

.. _subdiv_silent.hold:

``hold``

   The index of the last step that played.

.. _subdiv_silent.minusOne:

``minusOne``

   -1.

Constructors
------------

.. code-block:: dart

   SubdivSilent(this.native)

Static methods
--------------

.. code-block:: dart

   static SubdivSilent fromNative(raw.YseDspSubdivSilent native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSubdivSilent native

The raw FFI enum value used by the C ABI.

