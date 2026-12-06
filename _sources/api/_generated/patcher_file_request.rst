PatcherFileRequest
==================

.. code-block:: dart

   class PatcherFileRequest

One file access a patch asks the host's [Patcher.pathResolver] about.

Constructors
------------

.. code-block:: dart

   PatcherFileRequest({required this.patcher, required this.name, required this.access, required this.objectType, required this.objectId})

A request for [name] by the object [objectId] of [objectType] in
[patcher]. The engine creates these; the constructor is public so a
resolver can be tested on its own.

Properties
----------

.. code-block:: dart

   final Patcher patcher

The patcher the request comes from.

.. code-block:: dart

   final String name

The file name exactly as the patch gave it, relative or absolute.

.. code-block:: dart

   final PatcherFileAccess access

Whether the file is read or written.

.. code-block:: dart

   final String objectType

The requesting object's type, such as `.coll` (see [Obj]).

.. code-block:: dart

   final int objectId

The requesting object's [PHandle.id]. Look the object up with
[Patcher.getHandleById] while it is alive; IDs are reused once an
object is deleted.

Methods
-------

.. code-block:: dart

   String toString()

