enum dsp.SnowfallBoundary
=========================

.. code-block:: dart

   enum SnowfallBoundary

What a [Snowfall] particle's dimension does at a boundary
([Snowfall.setBoundaryMode]).

Values match `YSE::DSP::snowfall::BOUNDARY_MODE`.

Values
------

.. _snowfall_boundary.bounce:

``bounce``

   Reflect.

.. _snowfall_boundary.end:

``end``

   End the particle.

.. _snowfall_boundary.wrap:

``wrap``

   Continue from the other boundary.

.. _snowfall_boundary.clip:

``clip``

   Stay at the boundary.

Constructors
------------

.. code-block:: dart

   SnowfallBoundary(this.native)

Static methods
--------------

.. code-block:: dart

   static SnowfallBoundary fromNative(raw.YseDspSnowfallBoundary native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSnowfallBoundary native

The raw FFI enum value used by the C ABI.

