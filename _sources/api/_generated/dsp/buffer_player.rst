dsp.BufferPlayer
================

.. code-block:: dart

   class BufferPlayer extends DspProcessor

Plays a [SampleBuffer] from a start to an end point at normal speed or
over a given time, forward or backward, once or in a loop, or at the
positions a signal gives. Max's `play~`.

Mirrors the engine's `YSE::DSP::bufferPlayer`.

Constructors
------------

.. code-block:: dart

   BufferPlayer({int channels = 1})

A stopped, unbound player with [channels] outputs (1 .. 64, held
there), output k playing buffer channel k.

Properties
----------

.. code-block:: dart

   int get channels

.. code-block:: dart

   set channels(int value)

The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
off a real-time loop.

.. code-block:: dart

   bool get playing

Whether the player plays (paused or not).

.. code-block:: dart

   bool get paused

Whether playback is paused.

.. code-block:: dart

   bool get done

Whether a block of the last process call reached the end point (not in a
loop). A start, stop, pause or resume clears it.

.. code-block:: dart

   double get position

Where playback is, in ms into the buffer.

.. code-block:: dart

   bool get loop

.. code-block:: dart

   set loop(bool value)

Whether playback that reaches the end point starts again at the start
point; off by default.

.. code-block:: dart

   bool get loopInterp

.. code-block:: dart

   set loopInterp(bool value)

Whether the loop is crossfaded over [interpTime]; off by default.

.. code-block:: dart

   double get interpTime

.. code-block:: dart

   set interpTime(double value)

The loop crossfade in ms; below 0 or NaN is 0. 50 by default.

Methods
-------

.. code-block:: dart

   void start({double startMs = 0, double endMs = -1, double durationMs = 0})

Plays from [startMs] to [endMs] (below 0, the default: the end of the
buffer) over [durationMs] (0 or below, the default: at normal speed).
An end before the start plays backward.

.. code-block:: dart

   int process(List<DspBlock?> outputs, {int? length})

Plays [length] samples on its own into [outputs] (by default as many
as the shortest holds). Returns the number of samples written.

.. code-block:: dart

   int processPositions(DspBlock positionsMs, List<DspBlock?> outputs, {int? length})

Plays [length] samples at the positions of [positionsMs] (ms into the
buffer; by default as many as it holds) into [outputs]. Playback on
its own neither moves nor ends meanwhile.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   void stop()

Stops playback. Not an end: [done] stays false.

.. code-block:: dart

   void pause()

Pauses playback where it is.

.. code-block:: dart

   void resume()

Resumes playback paused with [pause].

