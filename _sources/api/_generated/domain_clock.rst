DomainClock
===========

.. code-block:: dart

   class DomainClock

A named musical beat-clock owned by the engine (issue #21).

A domain clock is a beat accumulator derived from the audio callback:
every audio block it advances by `blockSeconds * tempo / 60`, so
[beatPosition] is the running integral of [currentTempo]. All clocks
derive from the single sample clock, keeping polytemporal relationships
exact. Tempo is a playable, rampable control and is **not** clamped — a
tempo of 0 pauses the clock and a negative tempo runs it backwards.

Clocks are keyed by [name], not by an owned pointer: the engine holds the
clock and the *first* registration of a name wins. Bind a [ClipTransport]
to a clock by that same [name]. A bound clip shares the clock's lifetime,
so a clock and its clips may be disposed in any order.

Clocks advance once per rendered audio block (not once per device
callback), so beat timing stays block-accurate on large device buffers.

Threading (CLAUDE.md): construct, [dispose] and [setTempo] are
control-thread calls made from the [System] isolate; [beatPosition] and
[currentTempo] are cheap enough to read from the UI thread at frame rate.

Unlike the pointer-backed wrappers this is **not** [Finalizable]: the
engine keys clocks by name, and the native destructor takes that name
rather than a pointer, so there is no token a [NativeFinalizer] could
carry. Release the clock explicitly with [dispose].

Constructors
------------

.. code-block:: dart

   factory DomainClock(String name, {double tempo = 120.0, bool hostOwned = false})

Create a named clock starting at [tempo] BPM.

With [hostOwned] the clock is marked host-owned right after it is
created, so no patch ever gets to change its tempo (see [hostOwned]).

Throws [YseException] if a live clock already owns [name] (first
registration wins).

Properties
----------

.. code-block:: dart

   final String name

Registration name of this clock. Bind a [ClipTransport] with it.

.. code-block:: dart

   bool get exists

Whether a live clock with this [name] currently exists in the engine.

.. code-block:: dart

   bool get hostOwned

.. code-block:: dart

   set hostOwned(bool value)

Whether this clock's tempo belongs to the host alone.

Patch objects can still bind to a host-owned clock, read it and count
on it (`.when`, `.timepoint`, `.translate`, and `.metro` / `.delay` /
`.clocker` after `clock <name>`), but `.transport`, `.setclock` and
`.tempo` can no longer change its tempo: their writes are ignored and
each object logs one warning naming the clock. [setTempo] from the host
keeps working. Set it to `false` to share the tempo again.

The flag belongs to the clock instance in the engine: a clock that is
destroyed and created again starts shared.

Reads `false` for a disposed or otherwise unknown clock. Setting it
throws [YseException] when no live clock has [name].

.. code-block:: dart

   double get beatPosition

Current beat position — the running integral of tempo. Returns 0 for a
disposed or otherwise unknown clock.

.. code-block:: dart

   double get currentTempo

Current tempo in BPM. Returns 0 for a disposed or otherwise unknown
clock.

Methods
-------

.. code-block:: dart

   void setTempo(double target, {Duration ramp = Duration.zero})

Ramp the tempo toward [target] BPM over [ramp] (zero = instant).

Tempo is unclamped: 0 pauses the clock, a negative value runs it
backwards.

.. code-block:: dart

   void dispose()

Destroy the named clock in the engine. Idempotent.

Safe while [ClipTransport]s are still bound: the clock stops advancing
and those clips simply stop firing until re-bound to a live clock.

