dsp.FileStreamCues
==================

.. code-block:: dart

   class FileStreamCues implements Finalizable

A table of cues a [FileStreamPlayer] plays: numbered spans of sound
files. The table behind a patch's `~sflist`.

**A handle is a share, not the table.** As a [SampleBuffer] is, a table
is reference counted: it lives while a handle or a player holds it.
[FileStreamCues.named], [find], [share] and
[FileStreamPlayer.cueList] each return a new handle, and [dispose] (or
the garbage collector, for a handle never disposed) drops exactly that
one share. While anybody holds a table, every [FileStreamCues.named] of
its name gives the same table, so a player and the host can share one.

The edits ([open], [preload], [remove], [close], [clear]) lock the
table; [open] and [preload] read the file's header on the calling
thread. A player follows an edit at its next [FileStreamPlayer.sync]
([FileStreamPlayer.stale] says when one is due). Paths are taken as
given, relative to the working directory: they are not routed through
the patcher's path resolver.

Mirrors the engine's `YSE::DSP::fileStreamCues`.

Constructors
------------

.. code-block:: dart

   factory FileStreamCues()

A new, unnamed table of no cues, only seen by the players it is given
to.

.. code-block:: dart

   factory FileStreamCues.named(String name)

The table called [name], made when nobody holds it.

Static accessors
----------------

.. code-block:: dart

   static const dynamic firstCue

The first cue number a table holds; cue 1 is a player's open file.

.. code-block:: dart

   static const dynamic lastCue

The last cue number a table holds.

Static methods
--------------

.. code-block:: dart

   static FileStreamCues? find(String name)

A new handle on the table called [name], or null when nobody holds
it. Never makes one.

Properties
----------

.. code-block:: dart

   Pointer<YseDspFileStreamCues> get handle

Internal: the native handle. Throws [StateError] after [dispose].

.. code-block:: dart

   bool get isDisposed

Whether [dispose] has run.

.. code-block:: dart

   String get name

The table's name; empty for an unnamed one.

.. code-block:: dart

   String get file

The open file; empty without one.

.. code-block:: dart

   List<StreamCue> get cues

The cues, by number.

.. code-block:: dart

   int get count

The number of cues.

.. code-block:: dart

   int get version

Counts the changes to the table. Never waits.

Methods
-------

.. code-block:: dart

   void dispose()

Drops this handle's share of the table. Idempotent. The table lives
on while another handle or a player holds it.

.. code-block:: dart

   FileStreamCues share()

Another handle on the same table, one more share of it, to dispose on
its own.

.. code-block:: dart

   bool isSameTable(FileStreamCues other)

Whether [other] is a handle on the same table.

.. code-block:: dart

   void open(String file)

Makes [file] the open file, the one [preload] uses when it names none.
Reads the file's header on the calling thread. Throws [YseException],
changing nothing, when it cannot be opened.

.. code-block:: dart

   void preload(int number, {String? file, double startMs = 0, double endMs = 0, double speed = 1, bool normalized = false, bool reverse = false})

Defines cue [number] ([firstCue] .. [lastCue]) as [file] (by default
the open file) from [startMs] to [endMs] (0 or below, the default:
the end of the file) at [speed], replacing a cue of that number. With
[normalized] the span is in fractions of the file (0 to 1); with
[reverse] the cue is buffered from its end, for playing backward.
Reads the file's header on the calling thread. Throws [YseException],
changing nothing, for a number out of range, a speed that is not a
number above 0, a file that cannot be opened or a span that holds
nothing.

.. code-block:: dart

   bool remove(int number)

Removes cue [number]. False when there was none.

.. code-block:: dart

   int close(String file)

Removes every cue of [file] and forgets it as the open file. Returns
the number of cues removed.

.. code-block:: dart

   int clear()

Removes every cue. Returns the number removed.

.. code-block:: dart

   String cueFile(int number)

The file of cue [number]; empty for no such cue.

