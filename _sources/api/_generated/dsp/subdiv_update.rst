enum dsp.SubdivUpdate
=====================

.. code-block:: dart

   enum SubdivUpdate

When a new [PhasorSubdiv] subdivision or duration pattern lands
([PhasorSubdiv.syncUpdate]).

Values match `YSE::DSP::phasorSubdiv::update`.

Values
------

.. _subdiv_update.now:

``now``

   On the next sample.

.. _subdiv_update.output:

``output``

   When the next output step starts.

.. _subdiv_update.input:

``input``

   When the input next wraps.

Constructors
------------

.. code-block:: dart

   SubdivUpdate(this.native)

Static methods
--------------

.. code-block:: dart

   static SubdivUpdate fromNative(raw.YseDspSubdivUpdate native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSubdivUpdate native

The raw FFI enum value used by the C ABI.

