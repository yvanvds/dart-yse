PatcherParam
============

.. code-block:: dart

   class PatcherParam

Documentation for one creation parameter of a [PatcherObjectType].

Properties
----------

.. code-block:: dart

   final String name

Parameter name (e.g. `frequency`).

.. code-block:: dart

   final String doc

Longer human-readable description.

.. code-block:: dart

   final String defaultValue

Documented default value (free-form text, may be empty).

.. code-block:: dart

   final String range

Documented value range (free-form text, may be empty).

.. code-block:: dart

   final bool variadic

Whether this parameter takes every remaining creation argument rather
than one: `.pack 0 0 0` gives all three words to `elements`.

Only the last parameter of an object can be variadic. A host checking
typed arguments allows any number of words from there on. Without one,
words past the last parameter are ignored (`~sine 440 999` ignores
`999`).

Methods
-------

.. code-block:: dart

   String toString()

