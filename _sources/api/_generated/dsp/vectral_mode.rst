enum dsp.VectralMode
====================

.. code-block:: dart

   enum VectralMode

How a [Vectral] smooths a value against the frames before.

Values match `YSE::DSP::vectral::MODE`.

Values
------

.. _vectral_mode.rampSmooth:

``rampSmooth``

   A straight ramp over a number of frames.

.. _vectral_mode.slide:

``slide``

   A part of the distance each frame.

.. _vectral_mode.deltaClip:

``deltaClip``

   A limited change per frame.

Constructors
------------

.. code-block:: dart

   VectralMode(this.native)

Static methods
--------------

.. code-block:: dart

   static VectralMode fromNative(raw.YseDspVectralMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspVectralMode native

The raw FFI enum value used by the C ABI.

