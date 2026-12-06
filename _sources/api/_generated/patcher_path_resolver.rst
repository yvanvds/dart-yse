typedef PatcherPathResolver
===========================

.. code-block:: dart

   typedef PatcherPathResolver = FutureOr<String?> Function(PatcherFileRequest request);

Decides where a file a patch names lives: answers a [request] with the
absolute path to open, or `null` to refuse it. May be asynchronous.
Installed with [Patcher.pathResolver].

