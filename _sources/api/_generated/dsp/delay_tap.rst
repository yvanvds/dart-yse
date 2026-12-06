dsp.DelayTap
============

.. code-block:: dart

   class DelayTap extends DspProcessor

One reader of a [DelayLine] at a delay in ms: Max's `tapout~`. Any
number of taps read one line.

The shortest delay is one block (the call's length, as in MSP): a tap
never reads the block being written. The longest is the line's
[DelayLine.maximumDelay]. A delay outside the range is clamped to it.
A tap does not hold its line: every call names it, so either may be
disposed first.

Mirrors the engine's `YSE::DSP::delayTap`.

Constructors
------------

.. code-block:: dart

   DelayTap()

A tap.

Methods
-------

.. code-block:: dart

   int process(DelayLine line, DspBlock output, {required double delay, int? length})

Reads one block of [line] at a fixed [delay] in ms, rounded to whole
samples (a jump in the delay is heard as a jump), into [length]
samples of [output] (by default all of it). Returns the number of
samples written. Throws [RangeError] when [length] is past
[DelayLine.blockSize] or the block.

.. code-block:: dart

   int processSignal(DelayLine line, DspBlock output, {required DspBlock delay, int? length})

Reads one block of [line] with the delay in ms read per sample from
[delay], with cubic interpolation, so a moving delay bends the pitch
smoothly (a chorus, a flanger); the shortest delay is two samples more
than the block. Writes [length] samples of [output] (by default all of
it); [delay] must hold as many. Returns the number of samples written.
Throws [RangeError] when [length] is past [DelayLine.blockSize] or a
block.

