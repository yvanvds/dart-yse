enum dsp.CurveShape
===================

.. code-block:: dart

   enum CurveShape

The curve formula of a [CurveSegments] segment ([CurveSegments.shape]).

Values match `YSE::DSP::curveSegments::SHAPE`.

Values
------

.. _curve_shape.power:

``power``

   `f^((1 + c) / (1 - c))` for a curve `c`, the `.function` curve.

.. _curve_shape.exponential:

``exponential``

   A true exponential.

Constructors
------------

.. code-block:: dart

   CurveShape(this.native)

Static methods
--------------

.. code-block:: dart

   static CurveShape fromNative(raw.YseDspCurveShape native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspCurveShape native

The raw FFI enum value used by the C ABI.

