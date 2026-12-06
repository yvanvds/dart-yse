enum dsp.SnowfallStart
======================

.. code-block:: dart

   enum SnowfallStart

Where a [Snowfall] particle starts ([Snowfall.setStartMode]).

Values match `YSE::DSP::snowfall::START_MODE`.

Values
------

.. _snowfall_start.initial:

``initial``

   Around the initial value.

.. _snowfall_start.current:

``current``

   Where the last particle left.

Constructors
------------

.. code-block:: dart

   SnowfallStart(this.native)

Static methods
--------------

.. code-block:: dart

   static SnowfallStart fromNative(raw.YseDspSnowfallStart native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSnowfallStart native

The raw FFI enum value used by the C ABI.

