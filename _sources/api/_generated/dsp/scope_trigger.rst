enum dsp.ScopeTrigger
=====================

.. code-block:: dart

   enum ScopeTrigger

When a [ScopeCapture] starts a trace.

Values match `YSE::DSP::scopeCapture::TRIGGER`.

Values
------

.. _scope_trigger.none:

``none``

   At once (the default).

.. _scope_trigger.up:

``up``

   On a rise through the level.

.. _scope_trigger.down:

``down``

   On a fall through the level.

Constructors
------------

.. code-block:: dart

   ScopeTrigger(this.native)

Static methods
--------------

.. code-block:: dart

   static ScopeTrigger fromNative(raw.YseDspScopeTrigger native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspScopeTrigger native

The raw FFI enum value used by the C ABI.

