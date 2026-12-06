dsp.BufferRecorder
==================

.. code-block:: dart

   class BufferRecorder extends DspProcessor

Records signals into a [SampleBuffer] between loop points, once or in
a loop, with a sync signal that ramps from 0 to 1 over the recording:
live looping and sampling. Max's `record~`.

Mirrors the engine's `YSE::DSP::bufferRecorder`.

Constructors
------------

.. code-block:: dart

   BufferRecorder()

An unbound recorder, stopped, over the whole buffer.

Properties
----------

.. code-block:: dart

   ({int start, int end}) get region

The loop points in frames of the bound buffer, as the next block uses
them.

.. code-block:: dart

   bool get recording

Whether a recording runs; 0 once it stopped at the end point.

.. code-block:: dart

   bool get append

.. code-block:: dart

   set append(bool value)

Whether a recording that starts goes on where the last one stopped rather
than at the loop start; off by default.

.. code-block:: dart

   bool get loop

.. code-block:: dart

   set loop(bool value)

Whether a recording that reaches the loop end goes on from the loop start
rather than stopping; off by default.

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

   int get position

The frame the next sample goes to.

Methods
-------

.. code-block:: dart

   int processChannels(List<DspBlock?> inputs, {DspBlock? sync, int? length})

Records [length] samples of [inputs] (by default the shortest), input
i into buffer channel i (a null entry records silence; inputs past 64
are dropped). [sync] gets the sync signal. Returns the number of
samples taken.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   void record(bool on)

Starts recording (at the loop start, or with [append] where the last
recording stopped), or stops.

.. code-block:: dart

   void setLoopPoints(double startMs, double endMs)

Sets both loop points in ms; an end of 0 is the end of the buffer.

.. code-block:: dart

   void reset()

Both loop points back to 0: the whole buffer.

.. code-block:: dart

   int process(DspBlock input, {DspBlock? sync, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [sync]. Every output is optional: pass only the ones you
read. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written.
Records into channel 0. [sync] gets the sync signal: 0 .. 1 over the loop
while recording.

