dsp.EventSequencer
==================

.. code-block:: dart

   class EventSequencer extends DspProcessor

Stores events, each a short text at a phase position in a numbered
sequence, and fires them, sample-accurately, when a driving phase
signal crosses them. Records and overdubs too.

[process] runs the phase and collects what fired in [firedEvents].
Mirrors the engine's `YSE::DSP::eventSequencer`.

Constructors
------------

.. code-block:: dart

   EventSequencer({int capacity = 1024, int firedCapacity = 256})

Room for [capacity] events over all sequences (clamped to 65536) and
[firedCapacity] events fired per 128-sample block.

Static accessors
----------------

.. code-block:: dart

   static const dynamic maxTextLength

The longest text an event holds, in UTF-8 bytes.

Properties
----------

.. code-block:: dart

   List<({int offset, double phase, String text})> get firedEvents

The events the last [process] call fired, in the order they fired:
the sample of the call that fired each, its phase and its text.

.. code-block:: dart

   bool get playing

.. code-block:: dart

   set playing(bool value)

Whether the current sequence ([selected]) plays; off by default.

.. code-block:: dart

   bool get recording

.. code-block:: dart

   set recording(bool value)

Whether the sequencer records into the current sequence, which is
emptied first when recording starts; off by default.

.. code-block:: dart

   bool get overdubbing

.. code-block:: dart

   set overdubbing(bool value)

Whether the sequencer records into the current sequence, keeping what
is there; off by default.

.. code-block:: dart

   int get capacity

The most events stored over all sequences, fixed at construction.

.. code-block:: dart

   int get firedCapacity

The most events one 128-sample block fires, fixed at construction; more
are missed ([missed]).

.. code-block:: dart

   int get size

How many events are stored, over all sequences.

.. code-block:: dart

   int get selected

The sequence played and recorded into ([select]); 0 by default.

.. code-block:: dart

   double get phase

The phase of the last sample; 0 before the first.

.. code-block:: dart

   int get fired

How many events the last process call fired.

.. code-block:: dart

   int get missed

Events the last process call crossed but could not fire because a
128-sample block fired more than the fired capacity.

Methods
-------

.. code-block:: dart

   bool add(int sequence, double phase, String text)

Stores [text] at [phase] in [sequence]. False, changing nothing, when
the store is full, the phase is not finite, or the text is empty,
holds a line break or a 0 character, or is longer than
[maxTextLength] bytes.

.. code-block:: dart

   int remove(int sequence, double from, double to, {String? text})

Deletes the events of [sequence] with a phase from [from] to [to]
(either order, both included), and only those of [text] when it is
given. Returns how many went.

.. code-block:: dart

   bool recordEvent(String text)

Stores [text] in the current sequence at the phase of the last sample,
while [recording] or [overdubbing]. False otherwise, or for the reasons
[add] gives.

.. code-block:: dart

   String eventText(int index)

The text of stored event [index] (0 .. [size] - 1, in the order of
[eventSequence]); empty past the end.

.. code-block:: dart

   int process(DspBlock phase, {int? length})

Runs [length] samples of [phase] (by default all of it) through the
sequencer: events the phase crosses fire, and [firedEvents] lists
them. A sample that is not finite holds the previous phase. Writes no
samples; returns the number of samples read.

.. code-block:: dart

   void dispose()

.. code-block:: dart

   int count(int sequence)

How many events sequence `sequence` holds.

.. code-block:: dart

   int clear(int sequence)

Delete every event of `sequence`; returns how many went.

.. code-block:: dart

   void clearAll()

Delete every event of every sequence.

.. code-block:: dart

   void select(int sequence)

The sequence played and recorded into. 0 by default.

.. code-block:: dart

   int eventSequence(int index)

The sequence of stored event [index] (0 .. [size] - 1, sorted by sequence,
phase and the order they were stored); 0 past the end.

.. code-block:: dart

   double eventPhase(int index)

The phase of stored event [index]; 0 past the end.

.. code-block:: dart

   int eventLength(int index)

The length in bytes of the text of stored event [index]; 0 past the end.

.. code-block:: dart

   void reset()

Back to the state after construction, keeping the capacities.

