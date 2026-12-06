dsp.StreamCue
=============

.. code-block:: dart

   class StreamCue

One cue of a [FileStreamCues] table: a span of a file, by number.

Properties
----------

.. code-block:: dart

   final int number

The cue's number, from 2 ([FileStreamCues.firstCue]).

.. code-block:: dart

   final String file

The file the cue plays.

.. code-block:: dart

   final double startMs

Where the span starts, in ms into the file.

.. code-block:: dart

   final double endMs

Where it ends, in ms into the file; 0 or below is the end of the file.

.. code-block:: dart

   final double speed

The speed the cue plays at.

.. code-block:: dart

   final int startFrame

The span's first frame, in the file's own frames.

.. code-block:: dart

   final int endFrame

The frame the span ends before, in the file's own frames.

.. code-block:: dart

   final bool reverse

Whether the cue is buffered from its end, for playing backward.

Methods
-------

.. code-block:: dart

   String toString()

