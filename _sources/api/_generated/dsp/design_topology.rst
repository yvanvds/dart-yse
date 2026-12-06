enum dsp.DesignTopology
=======================

.. code-block:: dart

   enum DesignTopology

The family of the analog prototype a [FilterDesign] starts from.

Values match `YSE::DSP::filterDesign::TOPOLOGY`.

Values
------

.. _design_topology.butterworth:

``butterworth``

   Flat passband, monotonic stopband.

.. _design_topology.chebyshev1:

``chebyshev1``

   Passband ripple ([FilterDesign.passbandRipple]), the steepest
   transition.

.. _design_topology.chebyshev2:

``chebyshev2``

   Flat passband, stopband ripple
   ([FilterDesign.stopbandAttenuation]).

Constructors
------------

.. code-block:: dart

   DesignTopology(this.native)

Static methods
--------------

.. code-block:: dart

   static DesignTopology fromNative(raw.YseDspDesignTopology native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspDesignTopology native

The raw FFI enum value used by the C ABI.

