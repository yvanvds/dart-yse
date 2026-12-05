Sound
=====

Sound playback. Construct one :class:`Sound` per voice in the scene
via one of its loaders:

- :py:meth:`Sound.fromFile` — an audio file, in memory or streamed.
- :py:meth:`Sound.fromBuffer` — a mono in-memory :class:`DspBuffer`.
- :py:meth:`Sound.fromMultiBuffer` — a stereo or surround in-memory
  :class:`DspMultiBuffer`, one buffer per channel. With a non-zero
  :py:attr:`Sound.spread` the source channels fan out around the sound's
  position; at the default spread of 0 they all pan to the same point.
- :py:meth:`Sound.fromPatcher` — the ``~dac`` output of a :class:`Patcher`.
- :py:meth:`Sound.fromSynth` — a :class:`Synth` voice pool.

Every source must outlive the sound. The sound holds a Dart reference to
its buffer, patcher or synth (and to the effect chain assigned to
:py:attr:`Sound.dsp`, each effect holding the one linked after it), so
garbage collection never frees it under a live sound. When a sound and its
source become unreachable together, the source is still released only after
the sound's native destroy has run. Call the source's ``dispose()`` only
after disposing the sound.

The engine does not let go of a sound the moment it is disposed: it renders
it once more before the next :py:meth:`System.update` is processed, and once
more (the fade-out) after it, reading the source each time (upstream
`#1337 <https://github.com/yvanvds/yse-soundengine/issues/1337>`_). So the
wrapper keeps what a disposed (or collected) sound borrowed until three
further ``update()`` calls have each been followed by a render (an audio
callback, or :py:meth:`System.renderOffline`), or until
:py:meth:`System.close`. A :class:`DspBuffer` or :class:`DspMultiBuffer`
disposed in that window frees its native storage only then, so this order
is safe:

.. code-block:: dart

   sound.dispose();
   buffer.dispose(); // freed once the engine has stopped reading it

An offline session that only calls ``renderOffline`` never processes the
destroy: the engine keeps playing the sound and the buffer stays alive until
the next updates or ``close()``.

Upstream: :yse-cpp:`YSE::sound <api/sounds.html>`.

Occlusion
---------

A sound with :py:attr:`Sound.occlusion` enabled is ducked by geometry
between it and the listener. The application supplies the amount through
one process-wide callback, :py:attr:`System.occlusion`, which receives the
sound and listener positions (already scaled by the distance factor) and
returns 0 (clear line of sight) to 1 (fully blocked):

.. code-block:: dart

   System.instance.occlusion = (src, lis) => world.raycast(src, lis);
   sound.occlusion = true;

The engine calls it once per occlusion-enabled sound during every
``System.update()``, synchronously on the calling isolate and never on the
audio thread, so the callback may query a physics engine or allocate. Keep
``update()`` on the isolate that installed it. Set ``null`` to remove it;
sounds then keep the last value they received. ``System.close()`` removes it
as well. An exception thrown by the callback counts as 0 for that update and
is reported to the zone the callback was installed in.

.. include:: _generated/sound.rst
