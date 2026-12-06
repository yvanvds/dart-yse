dsp.DspProcessor
================

.. code-block:: dart

   abstract class DspProcessor implements Finalizable

A standalone signal processor from the engine's `YSE::DSP` class library:
the base of every class in `package:yse/dsp.dart`.

A processor is not an effect. It is not attached to a sound or channel
and the engine never runs it: your code drives it, one call per block of
its own samples, for offline rendering, analysis or a callback of its
own. For a chainable insert effect see `DspObject`; for a graph see
`Patcher`.

Samples cross in [DspBlock]s, native float arrays you allocate once and
reuse. A process call takes its input and writes its output in place in
those blocks, copies nothing on the Dart side, and returns the number of
samples written. Any length is accepted; the engine works through it in
blocks of 128 samples, so a setting the engine reads "once per block" is
read once per 128 samples.

Processors follow the live engine sample rate: 48000 until a session
opens at another rate (`System.init`), and the session's rate after
that. No session is needed to use one.

**Threading.** A processor may be created and used on any isolate,
including one that never called `System.init()`: it touches none of the
engine's per-isolate command queues. A processor cannot be sent to
another isolate (it is [Finalizable]), so it is always used by the
isolate that made it, one call at a time, which is the engine's
one-thread-per-handle rule.

**Lifetime.** [dispose] frees the native processor at once; a processor
that is never disposed is freed when it is garbage collected. Using a
disposed processor throws [StateError].

Constructors
------------

.. code-block:: dart

   DspProcessor.adopt(Pointer<YseDspProcessor> handle, String constructor)

Takes ownership of [handle], which the C constructor [constructor]
returned. Throws [YseException] (with the engine's message) when the
constructor returned null.

Internal: each processor class passes the handle of its own native
constructor, so a handle never reaches another class's functions.

Properties
----------

.. code-block:: dart

   Pointer<YseDspProcessor> get handle

Internal: the native handle. Throws [StateError] after [dispose].

.. code-block:: dart

   bool get isDisposed

Whether [dispose] has run.

Methods
-------

.. code-block:: dart

   void dispose()

Frees the native processor. Idempotent.

The engine never holds a processor (it is not in the audio graph), so
the processor is destroyed at once.

