dsp.ClockFollower
=================

.. code-block:: dart

   class ClockFollower extends DspProcessor

A phase ramp that rises from 0 to 1 once per beat of an external clock:
taps ([tap]), a click track ([processClick]), MIDI clock bytes ([midi])
or a beat clock ([processSpan]); and a MIDI clock out of its own
([clockBytes]).

The reports ([taps], [clicks], [ticks], [tempoChanged], [clockBytes])
cover the whole of the last process call, together with the calls made
between it and the call before. Mirrors the engine's
`YSE::DSP::clockFollower`.

Constructors
------------

.. code-block:: dart

   ClockFollower()

A ramp at 120 BPM, running.

Properties
----------

.. code-block:: dart

   List<({int offset, int status})> get clockBytes

The MIDI clock bytes the last process call sent, in order: 248 tick,
250 start, 251 continue or 252 stop, each with the first sample of the
128-sample block that sent it.

.. code-block:: dart

   double get tempo

.. code-block:: dart

   set tempo(double value)

The tempo in BPM, held to 1 .. 1000; 120 by default. Setting it is ignored
while following a clock.

.. code-block:: dart

   double get offset

.. code-block:: dart

   set offset(double value)

The shift of the output, and of the MIDI clock out, as a part of a beat
(wrapped into 0 .. 1); 0 by default.

.. code-block:: dart

   double get clockOffset

.. code-block:: dart

   set clockOffset(double value)

The shift of the MIDI clock out alone, as a part of a beat (wrapped into 0
.. 1); 0 by default.

.. code-block:: dart

   int get ppq

.. code-block:: dart

   set ppq(int value)

Ticks per beat, in and out, 1 .. 192; 24 by default. A change forgets the
ticks received so far.

.. code-block:: dart

   bool get isRunning

Whether the ramp runs.

.. code-block:: dart

   bool get isFollowing

Whether a [processSpan] call has made it follow a beat clock; it does so
until [reset].

.. code-block:: dart

   double get phase

The phase of the next sample, before the offset.

.. code-block:: dart

   int get taps

The taps the last process call took, the [tap] calls made before it
included.

.. code-block:: dart

   int get clicks

The clicks the last process call found in its click track.

.. code-block:: dart

   int get ticks

The MIDI ticks the last process call received.

.. code-block:: dart

   bool get tempoChanged

Whether the tempo changed during the last process call.

Methods
-------

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples of the ramp (by default as many as [output]
holds), with no click track. Returns the number of samples written.

.. code-block:: dart

   int processClick(DspBlock output, {required DspBlock click, int? length})

Produces [length] samples of the ramp (by default as many as [output]
holds), reading [click] as a click track: a click is the absolute
value rising across a threshold, read like a tap. [click] must hold at
least [length] samples. Returns the number of samples written.

.. code-block:: dart

   int processSpan(BeatSpan span, DspBlock output)

Produces one block following [span], a [BeatSpan] read for this block:
the ramp is the clock's beat, wrapped, and the follower keeps following
a clock until [reset]. It writes the span's length (at most 128; 128
for a span never read) into [output] and returns it, or writes nothing
and returns 0 when [output] holds fewer samples.

.. code-block:: dart

   void dispose()

.. code-block:: dart

   void reset(double bpm)

Starts over at [bpm] (NaN: the default 120): the ramp at 0 and running, no
taps, clicks or ticks remembered, not following a clock, nothing to
report. [offset], [clockOffset] and [ppq] are kept.

.. code-block:: dart

   void start()

Restarts the ramp from 0 and runs it; ignored while following a clock.

.. code-block:: dart

   void stop()

Holds the ramp where it is; ignored while following a clock.

.. code-block:: dart

   void tap()

One tap: a beat, at the first sample of the next process call.

.. code-block:: dart

   void midi(int status)

One MIDI byte, at the first sample of the next process call: 248 tick, 250
start, 251 continue, 252 stop; anything else is ignored.

