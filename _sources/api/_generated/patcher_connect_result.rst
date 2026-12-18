enum PatcherConnectResult
=========================

.. code-block:: dart

   enum PatcherConnectResult

What [Patcher.connect] did with a cord.

Everything but [ok] is a refusal, which leaves the graph as it was. More
values may be added with later engines.

Values
------

.. _patcher_connect_result.ok:

``ok``

   The cord is drawn.

.. _patcher_connect_result.notInitialized:

``notInitialized``

   The patcher is not initialised. A [Patcher] always is, so a host does
   not see this.

.. _patcher_connect_result.invalidHandle:

``invalidHandle``

   The patcher is disposed, or one of the handles refers to no object
   ([PHandle.id] is `null`).

.. _patcher_connect_result.foreignHandle:

``foreignHandle``

   One of the objects belongs to another patcher.

.. _patcher_connect_result.invalidPin:

``invalidPin``

   There is no such outlet or inlet on that object, or no boundary object
   claims that pin of a subpatcher.

.. _patcher_connect_result.duplicate:

``duplicate``

   The same cord already exists.

.. _patcher_connect_result.linkOccupied:

``linkOccupied``

   The inlet already has a link from another `~tapin`; it reads one delay
   line.

.. _patcher_connect_result.linkTarget:

``linkTarget``

   A link outlet ([PHandle.isLinkOutput]) into an inlet that takes no link
   ([PHandle.acceptsLinkInput]).

.. _patcher_connect_result.signalLoop:

``signalLoop``

   The signal cord would close a loop. Feed a signal back through
   `~tapin` / `~tapout` instead.

.. _patcher_connect_result.polyBoundary:

``polyBoundary``

   The cord would cross a `~poly` boundary.

.. _patcher_connect_result.pfftBoundary:

``pfftBoundary``

   The signal cord would cross a `~pfft` boundary.

.. _patcher_connect_result.error:

``error``

   The engine failed on the call itself; the reason is written to the
   engine log (see `Log.messages`).

Constructors
------------

.. code-block:: dart

   PatcherConnectResult(this.native)

Static methods
--------------

.. code-block:: dart

   static PatcherConnectResult fromNative(raw.YsePatcherConnectResult native)

Maps a raw C-side [raw.YsePatcherConnectResult] to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YsePatcherConnectResult native

