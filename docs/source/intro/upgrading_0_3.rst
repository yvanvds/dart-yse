Upgrading to package:yse 0.3.0 (libYSE 3.2)
=============================================

``package:yse`` 0.3.0 moves the binding from libYSE v3.1.0 to **libYSE
v3.2.1** (3.2.0 plus the 3.2.1 fixes). The C ABI only gained functions, so
no Dart signature you used changed, and most programs build and run as
they are. What changes is behaviour: some patcher objects now behave like
their Max/MSP counterparts, a patch can no longer write anywhere on disk,
a device session opens fewer outputs, and log lines are escaped. This
page lists every change a program written against ``package:yse`` 0.2.0
can notice, with the old and the new Dart code where code changes.

New features that change nothing existing (the
:doc:`DSP processors </api/dsp_processors>`, shared sample buffers, the
display readers, ``MidiIn.inject``, the compressor controls) are in the
`CHANGELOG <https://github.com/yvanvds/dart-yse/blob/main/CHANGELOG.md>`_,
not here. The engine-side list is upstream's `libYSE 3.2 release notes
<https://github.com/yvanvds/yse-soundengine/blob/v3.2.1/docs/release-notes/v3.2.md>`_.
Issue numbers below are dart-yse issues unless they say *upstream*.
Coming from 0.1.0? Read :doc:`upgrading` first.

Quick checklist
---------------

- **Patches:** re-check ``~line``, ``~saw``, ``~/``, several cords into
  one signal inlet, signal loops, and anything sent to ``~dac`` /
  ``~adc``. See `Patcher objects`_.
- **Patches that write files** (``.coll``, ``.textfile``, ``~sfrecord``,
  ``~buffer`` writes) may only write inside the working directory. See
  `Patch file writes are confined`_.
- **Devices:** ``openDevice`` opens only the outputs the speaker layout
  uses; ask for the layout you want rather than relying on
  ``ChannelType.auto``. See `Sessions and devices`_.
- **Log readers:** a log message is one escaped line. See `Log`_.
- **Exhaustive switches** over ``PCategory`` need five new cases. See
  `Patcher API`_.
- **Lifetime:** dispose the sound, then its source may be disposed at
  once. See `Lifetime`_.

Sessions and devices
--------------------

:doc:`sessions_and_devices` covers all of this in full.

``openDevice`` opens only the outputs the layout uses (upstream #1214)
   libYSE 3.1 opened every output a device advertised. On a PipeWire
   desktop ALSA's ``default`` and ``pipewire`` devices advertise 128, so a
   stereo session opened 128 outputs. Now the stream opens with the
   outputs ``layout`` uses, never more than the device has:

   - ``ChannelType.mono`` to ``ChannelType.surround71`` take their own
     speaker count, narrowed on a device with fewer outputs.
   - ``ChannelType.auto`` takes every output when the device's count has a
     layout of its own (1, 2, 4, 6, 7 or 8) and two otherwise.
   - ``ChannelType.custom`` takes every output, as before.

   :py:attr:`DeviceSetup.outputChannels` is still every output the device
   advertises, which is no longer necessarily the stream width. Name the
   layout when you need more than stereo:

   .. code-block:: dart

      // 0.2.0: auto opened every output the device advertised
      sys.openDevice(setup, layout: ChannelType.auto);

      // 0.3.0: auto opens two outputs on a device whose count has no
      // layout of its own (128, say); name the layout to get six
      sys.openDevice(setup, layout: ChannelType.surround51);

An offline session runs at 48 kHz (upstream #1033)
   An ``initOffline()`` session with no ``requestedSampleRate`` runs at
   48000 Hz, whatever rate an earlier session in the process ran at. In
   0.2.0 it kept the previous session's rate. Code that set
   ``requestedSampleRate`` to pin the rate is unaffected.

Relative paths on Windows (upstream #1249)
   A relative path (``Sound.fromFile('drone.ogg')``, a patch's file
   objects) now resolves against the process working directory on
   Windows, as it always did on Linux. libYSE 3.1 looked next to the
   executable on Windows. A program that relied on that should pass an
   absolute path, for example one built from ``Platform.resolvedExecutable``.

Log
---

Log messages are single-line, valid UTF-8 (upstream #1316, #1325)
   Each :py:attr:`Log.messages` event and each line of the log file is one
   line. Control characters arrive as visible escapes (``\n``, ``\r``,
   ``\t`` by name, the rest as ``\xHH``), invalid bytes as ``\xHH``, and C1,
   line-separator and bidirectional controls as ``\u{XXXX}``. Other text,
   accented file names included, arrives unchanged. A message you send
   with :py:meth:`Log.sendMessage` that contains a newline now arrives as
   one line with the two characters ``\n`` in it, not as two lines. The
   escapes are a display safeguard, not markup escaping: a UI that renders
   log text as HTML must still escape it.

Buffers and DSP
---------------

``basicDelay`` taps are at most 2 s (upstream #1212)
   ``DspObject.basicDelay`` (and its low- and high-pass variants)
   allocates its delay lines once. :py:meth:`DspObject.setDelayTap` clamps
   ``timeMs`` to 0 .. 2000, and :py:meth:`DspObject.delayTime` reads the
   clamped value back. A longer tap, which 3.1 grew on the audio thread,
   needs a :class:`FeedbackDelay` or a :doc:`DSP processor
   </api/dsp_processors>` delay line instead.

Lifetime
--------

Dispose the sound, then its source at once (#130, #134; upstream #1337, #1340)
   libYSE 3.1 could still read a sound's buffer, multi-buffer or effect
   insert for a moment after the sound was destroyed, so freeing the source
   right after the sound was a use-after-free. libYSE 3.2.1 lets go of the
   source before ``Sound.dispose`` returns. The contract is now simple:

   .. code-block:: dart

      sound.dispose();
      buffer.dispose(); // safe: the engine no longer reads it

   Disposing the source *before* the sound is still unsupported, and
   neither order is needed for garbage collection: a live sound keeps a
   Dart reference to its source and effect chain.

The reverb sits on no channel by default (upstream #1341, #1343)
   The 0.2.0 docs said the engine's reverb sat on the master channel by
   default. It never did: it sits on **no** channel and is computed but not
   heard until a channel takes it. If your reverb was silent, attach it:

   .. code-block:: dart

      Channel.master.attachReverb();

   Only one channel holds the reverb; attaching it elsewhere moves it, and
   disposing the holding channel now detaches it. In 3.1 a new channel
   created at the same address could inherit it.

Music, synth and MIDI
---------------------

Voice groups throw from the attach on (#114; upstream #1177, #1336)
   ``Synth.addSineVoices`` / ``addVaVoices`` / ``addFmVoices`` /
   ``addSamplerVoices`` and ``setPositionHandler`` throw ``StateError`` as
   soon as the synth is attached with ``Sound.fromSynth``. In 0.2.0 they
   threw only once the engine had built the voice pool, and could be
   dropped silently before that. Add every group before the attach;
   :py:attr:`Synth.isAttached` tells which side of it a synth is on. A
   synth that is never attached is never built, so disposing one is
   always safe (upstream #1175).

A synth may be disposed right after its player (#114; upstream #1181)
   ``Player.dispose()`` then ``synth.dispose()`` back to back is safe. In
   0.2.0 one audio block had to run in between.

Patcher API
-----------

``Obj`` has 508 constants, ``PCategory`` five new values (#112)
   ``Obj`` gained a constant for every new object (305 became 508); every
   existing name is kept. ``PCategory`` gained ``analysis``, ``dynamics``,
   ``sampling``, ``spectral`` and ``delay``, so an exhaustive ``switch``
   over it needs the new cases:

   .. code-block:: dart

      String label(PCategory c) => switch (c) {
        // ... the 0.2.0 cases ...
        PCategory.analysis => 'Analysis',
        PCategory.dynamics => 'Dynamics',
        PCategory.sampling => 'Sampling',
        PCategory.spectral => 'Spectral',
        PCategory.delay => 'Delay',
      };

   No object that existed in 3.1 changed category.

A destructive GUI poll is reported once (#106; upstream #1338)
   :py:attr:`PHandle.guiValue` and :py:meth:`PHandle.guiValueAt` read a GUI
   value in one engine call. In 0.2.0 they made two, the first of which
   consumed a pending press: a pressed ``.b`` read as idle (or as
   ``of``), and a momentary ``.led`` / ``.textbutton`` lost its ``1``. An
   editor that polls ``.b`` now sees each press exactly once.

``.preset`` reports its stored slots (upstream #1229)
   A ``.preset`` now has ``1 + slots`` GUI cells. Cell 0 is the active slot
   (``-1`` when none), and :py:attr:`PHandle.guiValue` still returns that
   cell alone; cell ``1 + n`` (:py:meth:`PHandle.guiValueAt`) reads ``1``
   when slot ``n`` holds a snapshot and ``0`` when it is empty. Code that
   assumed a single cell for a ``.preset`` now sees more.

Patcher objects
~~~~~~~~~~~~~~~

These patches behave differently without any code change (upstream
numbers in parentheses; the
:doc:`object reference </api/patcher_objects/index>` has each object in
full).

- ``~line`` (#1042): its first argument is the value the output **starts
  at**; before, the output ramped to it. It also takes Max segment lists
  (``0, 1 500 0.5 200``), has a third outlet (a busy signal), and
  re-sending the target it is heading for starts a new ramp.
- ``~saw`` (#1055) is band-limited and starts at 0 instead of -1: cleaner
  and slightly softer at high pitches. It gains a sync inlet.
- ``~/`` (#1044) with a divisor of 0 outputs 0; before, it passed the
  signal through. The left inlet of ``~+ ~- ~* ~/`` takes a number when no
  signal is connected there.
- **Signal inlets sum their sources** (#1036). Several signal cords into
  one inlet are added; before, the second cord was refused. An unconnected
  signal inlet reads the object's last number or argument.
- **A signal cord that would close a loop is refused** (#1038), by
  :py:meth:`Patcher.connect` and by :py:meth:`Patcher.parseJson`, with a
  log line naming the loop. Before, the loop and everything after it went
  silent with nothing logged. ``connect`` does not throw for a refused
  cord: check :py:meth:`PHandle.connectionCount`, and feed a signal back
  through ``~tapin`` / ``~tapout``.
- ``~dac`` / ``~adc`` (#1043) take channel numbers as arguments
  (``~dac 3 4``), and **a number, ``start`` or ``stop`` switches the
  patcher's audio on and off**: ``0`` or ``stop`` sent to any ``~dac``
  silences the patch (messages and timers keep running), ``start`` or a
  non-zero number turns it back on. A patch that sent numbers to a
  ``~dac`` for any other reason now mutes itself. ``~adc`` has a message
  inlet.
- ``.random`` (#1236): a bang sends from the inlet; a ``seed`` message
  sends nothing.
- ``.s`` and ``.forward`` (#1239): one value reaches every ``.r`` of that
  name in the patcher, not only the first.
- A saved ``.dict`` or ``.array`` reloads its contents when a binder of
  the same name has a lower ID, and a reloaded ``.dict`` keeps the order
  its entries were first written (#1243, #1245, #1250). ``.m`` and ``.l``
  keep their whole creation text (#1194, #1225), and ``.nodes`` saves its
  node layout (#1228).
- Up to 64 MIDI input objects can listen to one port (was 8).

Patch file writes are confined
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Since libYSE 3.2 (upstream #1315, #1321) a patch may only **write** inside
the process working directory. An absolute file name, or one that climbs
out with ``..``, is refused: nothing is written and the engine logs a
warning (``patcher: write refused, ...``). This covers ``.coll``,
``.textfile`` and the other text writers, and the sound-file writes of
``~sfrecord``, ``~buffer`` and ``~polybuffer``. Reads are unchanged.

.. code-block:: dart

   // 0.2.0: a patch could write anywhere
   //   [.coll scores]  <-  write /home/me/scores.txt

   // 0.3.0: run the process in the folder the patch should write to,
   // and use names relative to it
   //   [.coll scores]  <-  write scores.txt
   Directory.current = projectFolder;

The engine lets a host lift the confinement with a **path resolver** that
maps every file name a patch uses. The wrapper does not expose it yet
(`#107 <https://github.com/yvanvds/dart-yse/issues/107>`_), so in 0.3.0
the working directory is the only way. The confinement does not apply to
the host's own files: ``dsp.SampleBuffer.write``, ``dsp.FileRecorder`` and
``Log.logfile`` take any path.

Not yet available
-----------------

Two libYSE 3.2 host features have no Dart API in 0.3.0:

- **The patcher path resolver**
  (`#107 <https://github.com/yvanvds/dart-yse/issues/107>`_), which maps
  the file names a patch reads and writes and lifts the write confinement.
- **Host-owned clocks**
  (`#108 <https://github.com/yvanvds/dart-yse/issues/108>`_). In the engine
  a host-owned :class:`DomainClock` refuses tempo changes from a patch's
  ``.transport``, ``.setclock`` and ``.tempo`` with a warning. Every clock
  a Dart program makes is patch-writable, as in 0.2.0.

Still open upstream
-------------------

- `#1349 <https://github.com/yvanvds/yse-soundengine/issues/1349>`_ —
  once the last sound is disposed, nothing renders, and the channel peak
  meters (``Channel.peakLinearPost`` and the others) keep the level of the
  last rendered block instead of falling to 0. A stopped sound keeps the
  mix rendering, so a meter that must fall to silence needs one sound
  left alive.

Where to go next
----------------

- :doc:`/api/dsp_processors` — the standalone ``YSE::DSP`` classes, run on
  your own blocks; ``example/demo21_dsp_processors.dart`` renders a
  filtered oscillator with them.
- :doc:`/api/dsp_processors` (*Sample buffers*) — the buffers a host shares
  with a patch's ``~buffer``, ``~play`` and ``~record``;
  ``example/demo22_shared_buffer.dart`` fills one from Dart and reads back
  what a patch recorded.
- :doc:`/api/patcher` — the display-object readers, ``dspClasses``, and the
  file rules above.
- :doc:`/api/patcher_objects/index` — all 508 objects.
