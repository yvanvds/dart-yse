dsp.VoiceAllocator
==================

.. code-block:: dart

   class VoiceAllocator extends DspProcessor

Allocates notes to a fixed pool of voices, numbered from 0: the policy
of a patcher's `.poly` and `~poly`.

A free voice is preferred, the lowest first; a voice is free when it
holds no note and the caller's `busy` flags do not mark it. With no free
voice and [steal] on, the voice started longest ago takes the note;
with [steal] off there is none ([noVoice]). A voice the `skip` flags
mark is never chosen nor stolen. [noteOn] makes a voice hold a pitch
until [noteOff] for that pitch; a pitch held twice is released oldest
first.

Mirrors the engine's `YSE::DSP::voiceAllocator`.

Constructors
------------

.. code-block:: dart

   factory VoiceAllocator({int capacity = 16})

A pool of [capacity] voices (at least 1), all in use ([voices] is the
capacity), stealing off.

Static accessors
----------------

.. code-block:: dart

   static const int noVoice

What a call returns when there is no voice: -1.

Properties
----------

.. code-block:: dart

   int get capacity

The voices in the pool, fixed at construction.

.. code-block:: dart

   int get voices

.. code-block:: dart

   set voices(int value)

How many voices notes may go to, voices 0 .. voices - 1, clamped to 1 ..
[capacity]; the capacity by default.

.. code-block:: dart

   bool get steal

.. code-block:: dart

   set steal(bool value)

Whether a note with no free voice takes the one started longest ago; off
by default.

.. code-block:: dart

   int get held

How many voices hold a note.

Methods
-------

.. code-block:: dart

   int choose({List<bool>? busy, List<bool>? skip})

The voice the policy picks, without starting it, or [noVoice] when
none fits. `busy[v]` true marks voice v busy, `skip[v]` true leaves it
out; a voice past a list is neither, and flags past [capacity] are
ignored.

.. code-block:: dart

   ({int voice, bool stolen, int stolenPitch}) noteOn(int pitch, {List<bool>? busy, List<bool>? skip})

Starts a note of [pitch] on the voice [choose] picks (with the same
[busy] and [skip] flags), which then holds it until a [noteOff].
Returns that voice ([noVoice] when there is none), and whether it was
stolen from a note it held, with that note's pitch.

.. code-block:: dart

   List<({int voice, int pitch})> releaseAll()

Frees every voice that holds a note and returns them, in ascending
order, each with the pitch it held.

.. code-block:: dart

   bool holds(int voice)

Whether [voice] holds a note; false for a voice out of range.

.. code-block:: dart

   void dispose()

.. code-block:: dart

   void touch(int voice)

Marks [voice] as started now, the newest for stealing, without making it
hold a note.

.. code-block:: dart

   int noteOff(int pitch)

Releases the voice holding [pitch] (the oldest of them) and returns it, or
[noVoice] when none does.

.. code-block:: dart

   void release(int voice)

Frees [voice], whatever it holds.

.. code-block:: dart

   int pitch(int voice)

The pitch [voice] holds, or -1 when it holds none.

.. code-block:: dart

   void reset()

Every voice free and unstarted, as on a new pool; [voices] and [steal]
stay.

