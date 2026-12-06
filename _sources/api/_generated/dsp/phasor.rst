dsp.Phasor
==========

.. code-block:: dart

   class Phasor extends DspProcessor

A phase ramp: a sawtooth rising from 0 towards 1 at a given frequency in
Hz, then wrapping back to 0.

The phase source behind wavetable reads ([Cycle]), phase shapers
([Kink], [TriangleShape], [TrapezoidShape]), the phasor toolkit and
sequencers. The output is the phase itself, not a bipolar audio saw, and
it is not band-limited; for an antialiased sawtooth use [BlSaw]. A
negative frequency runs the ramp down.

Mirrors the engine's `YSE::DSP::phasor`.

Constructors
------------

.. code-block:: dart

   Phasor()

A phase ramp at phase 0.

Properties
----------

.. code-block:: dart

   bool get syncUpdate

.. code-block:: dart

   set syncUpdate(bool value)

Hold a new frequency until the ramp wraps. Off by default.

.. code-block:: dart

   double get phase

.. code-block:: dart

   set phase(double value)

The phase the next sample will have, in 0 .. 1. Setting it jumps there
now, wrapped into 0 .. 1.

Methods
-------

.. code-block:: dart

   int processSpan(BeatSpan span, DspBlock output, {required double periodBeats, bool lock = false, double offset = 0})

Produces one block following a beat clock: one cycle every
[periodBeats] beats of [span], a [BeatSpan] read for this block.

Unlocked (the default) the ramp keeps its own phase and takes its speed
from the clock; with [lock] the phase is the clock's beat over
[periodBeats] plus [offset], wrapped. A period that is not above 0, or
a span without a reading, holds the ramp.

The block is the span's length ([BeatSpan.length], at most 128; 128
for a span never read): it writes that many samples into [output] and
returns the count, or writes nothing and returns 0 when [output] holds
fewer. One span is one block, so read the span again before each call.

.. code-block:: dart

   void update()

Take the frequency of the next block at once, even with sync update on.

.. code-block:: dart

   int process(DspBlock output, {required double frequency, int? length})

Produces [length] samples (by default as many as [output] holds), with
[frequency] fixed for the call, into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

