dsp.PlaylistClip
================

.. code-block:: dart

   class PlaylistClip

One clip of a [FilePlaylist], as [FilePlaylist.clips] reports it.

Properties
----------

.. code-block:: dart

   final int number

The clip's place in the list, from 1.

.. code-block:: dart

   final String file

The file the clip plays.

.. code-block:: dart

   final String name

The name the clip is reported by.

.. code-block:: dart

   final double lengthMs

The file's length, in ms.

.. code-block:: dart

   final double startMs

Where the selection the clip plays starts, in ms into the file.

.. code-block:: dart

   final double endMs

Where the selection ends, in ms into the file.

.. code-block:: dart

   final bool selected

Whether a selection was set ([FilePlaylist.selection]); without one
the clip plays the whole file.

.. code-block:: dart

   final Map<PlaylistSetting, double> settings

The settings the clip has of its own; the others follow the playlist.

Methods
-------

.. code-block:: dart

   String toString()

