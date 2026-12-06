enum dsp.TrigFunction
=====================

.. code-block:: dart

   enum TrigFunction

The function of a [Trig] processor, in radians.

Values match `YSE::DSP::trig::FN`.

Values
------

.. _trig_function.cos:

``cos``

   Cosine (the default).

.. _trig_function.sin:

``sin``

   Sine.

.. _trig_function.tan:

``tan``

   Tangent.

.. _trig_function.acos:

``acos``

   Arc-cosine, the input clamped to -1 .. 1.

.. _trig_function.asin:

``asin``

   Arc-sine, the input clamped to -1 .. 1.

.. _trig_function.atan:

``atan``

   Arc-tangent.

.. _trig_function.cosh:

``cosh``

   Hyperbolic cosine, the input clamped to -88 .. 88.

.. _trig_function.sinh:

``sinh``

   Hyperbolic sine, the input clamped to -88 .. 88.

.. _trig_function.tanh:

``tanh``

   Hyperbolic tangent.

.. _trig_function.acosh:

``acosh``

   Hyperbolic arc-cosine, the input clamped to 1 and above.

.. _trig_function.asinh:

``asinh``

   Hyperbolic arc-sine.

.. _trig_function.atanh:

``atanh``

   Hyperbolic arc-tangent, the input clamped inside -1 .. 1.

Constructors
------------

.. code-block:: dart

   TrigFunction(this.native)

Static methods
--------------

.. code-block:: dart

   static TrigFunction fromNative(raw.YseDspTrigFunction native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspTrigFunction native

The raw FFI enum value used by the C ABI.

