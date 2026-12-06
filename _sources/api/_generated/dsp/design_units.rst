enum dsp.DesignUnits
====================

.. code-block:: dart

   enum DesignUnits

How a [FilterDesign] reads its frequencies.

Values match `YSE::DSP::filterDesign::UNITS`.

Values
------

.. _design_units.hertz:

``hertz``

   Hz, against [FilterDesign.sampleRate].

.. _design_units.normalized:

``normalized``

   0 .. 1, where 1 is the Nyquist frequency.

.. _design_units.radians:

``radians``

   0 .. pi, where pi is the Nyquist frequency.

Constructors
------------

.. code-block:: dart

   DesignUnits(this.native)

Static methods
--------------

.. code-block:: dart

   static DesignUnits fromNative(raw.YseDspDesignUnits native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspDesignUnits native

The raw FFI enum value used by the C ABI.

