enum InletAccepts
=================

.. code-block:: dart

   enum InletAccepts

One message kind a patcher inlet accepts ([PatcherInlet.accepts]).

The engine reports the set as an OR-ed bitmask; the wrapper decodes it
into a `Set<InletAccepts>`. Values match `YSE::PATCHER::InletType`
(mirrored by the C enum `YseInletAccepts`).

Values
------

.. _inlet_accepts.buffer:

``buffer``

   Accepts an audio-rate DSP buffer.

.. _inlet_accepts.float:

``float``

   Accepts a float.

.. _inlet_accepts.integer:

``integer``

   Accepts an integer.

.. _inlet_accepts.bang:

``bang``

   Accepts a bang.

.. _inlet_accepts.list:

``list``

   Accepts a list.
   
   This includes an inlet that takes its object's word messages (`clear`,
   `size 8`, `reset`), which travel as lists. Since libYSE 3.3 many more
   inlets report it; what they do with a message has not changed.

.. _inlet_accepts.link:

``link``

   Accepts a link cord: the left inlet of `~tapout`.
   
   A link outlet ([PatcherOutlet.isLink], `~tapin`'s) connects only to an
   inlet that has this.

Constructors
------------

.. code-block:: dart

   InletAccepts(this.native)

Static methods
--------------

.. code-block:: dart

   static Set<InletAccepts> fromBitmask(int mask)

Decodes an engine `accepts` bitmask into the set of flags it encodes.

Properties
----------

.. code-block:: dart

   final raw.YseInletAccepts native

