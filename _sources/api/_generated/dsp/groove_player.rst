dsp.GroovePlayer
================

.. code-block:: dart

   class GroovePlayer extends DspProcessor

Plays a [SampleBuffer] at the speed of a signal, forward or backward,
between loop points it can loop or swing back and forth over, with a
sync signal that ramps from 0 to 1 over the loop: a sampler voice.
Max's `groove~`, and with [processPhase] `phasegroove~`.

Mirrors the engine's `YSE::DSP::groovePlayer`.

Constructors
------------

.. code-block:: dart

   GroovePlayer({int channels = 1})

An unbound player at position 0 with [channels] outputs (1 .. 64,
held there), playing as soon as its speed is not 0.

Properties
----------

.. code-block:: dart

   int get channels

.. code-block:: dart

   set channels(int value)

The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
off a real-time loop.

.. code-block:: dart

   double get position

Where playback is, in ms into the buffer.

.. code-block:: dart

   bool get playing

Whether the player plays.

.. code-block:: dart

   double get loopStart

.. code-block:: dart

   set loopStart(double value)

The loop start in ms into the buffer; 0 by default.

.. code-block:: dart

   double get loopEnd

.. code-block:: dart

   set loopEnd(double value)

The loop end in ms into the buffer; 0 (the default) is the end of the
buffer.

.. code-block:: dart

   GrooveLoop get loop

.. code-block:: dart

   set loop(GrooveLoop value)

What playback does at the loop points; [GrooveLoop.off] by default.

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

   int process(DspBlock speed, List<DspBlock?> outputs, {DspBlock? sync, int? length})

Plays [length] samples at the speeds of [speed] (1 is normal speed,
negative backward; by default as many as it holds) into [outputs], and
the sync signal (0 .. 1 over the loop) into [sync]. Returns the number
of samples written.

.. code-block:: dart

   int processSpeed(double speed, List<DspBlock?> outputs, {DspBlock? sync, int? length})

[process] at the constant [speed]; [length] is by default the
shortest of [outputs] and [sync].

.. code-block:: dart

   int processPhase(DspBlock phases, List<DspBlock?> outputs, {DspBlock? sync, int? length})

Plays [length] samples read where [phases] says, as a fraction of the
loop (Max's `phasegroove~`; by default as many as it holds).

.. code-block:: dart

   int processPhaseValue(double at, List<DspBlock?> outputs, {DspBlock? sync, int? length})

[processPhase] at the constant phase [at]: holds the sample there.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   void setPosition(double ms)

Jump to `ms` and play from there; below 0 or NaN is 0.

.. code-block:: dart

   void startLoop()

Jumps to the loop start and plays from there.

.. code-block:: dart

   void endLoop()

Jumps to the loop end and plays from there.

.. code-block:: dart

   void stop()

Stops until the next [setPosition], [startLoop] or [endLoop].

.. code-block:: dart

   void setLoopPoints(double startMs, double endMs)

Both loop points in ms; an end of 0 is the end of the buffer.

.. code-block:: dart

   void reset()

Both loop points back to 0: the whole buffer.

