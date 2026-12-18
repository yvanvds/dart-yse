PatcherOutlet
=============

.. code-block:: dart

   class PatcherOutlet

Documentation for one outlet of a [PatcherObjectType].

Properties
----------

.. code-block:: dart

   final String label

Short outlet label (e.g. `out`).

.. code-block:: dart

   final String doc

Longer human-readable description.

.. code-block:: dart

   final String range

Documented value range (free-form text, may be empty).

.. code-block:: dart

   final OutType type

The data type this outlet emits.

.. code-block:: dart

   final bool isLink

Whether this is a link outlet, such as `~tapin`'s.

Its [type] is [OutType.buffer], but its cord carries no samples: it
shares a delay line. It connects only to an inlet whose
[PatcherInlet.accepts] has [InletAccepts.link], and a signal loop
through it is legal.

Methods
-------

.. code-block:: dart

   String toString()

