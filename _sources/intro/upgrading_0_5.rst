Upgrading to package:yse 0.5.0 (libYSE 3.4)
=============================================

``package:yse`` 0.5.0 moves the binding from libYSE v3.3.0 to **libYSE
v3.4.0**. No Dart signature changed, so code written for 0.4.0 builds as it
is. What changed is how MIDI connections end: letting go of a synth now ends
the notes a clip or MIDI file started on it, and disconnecting waits for the
audio thread. This page lists what a program written against
``package:yse`` 0.4.0 can notice.

New features that change nothing existing, such as starting and stopping a
clip on a beat (:py:meth:`ClipTransport.playAt`,
:py:meth:`ClipTransport.stopAt`), are in the `CHANGELOG
<https://github.com/yvanvds/dart-yse/blob/main/CHANGELOG.md>`_, not here.
The engine-side list is upstream's `libYSE 3.4 release notes
<https://github.com/yvanvds/yse-soundengine/releases/tag/v3.4.0>`_.
Issue numbers below are upstream yse-soundengine issues. Coming from 0.3.0?
Read :doc:`upgrading_0_4` first.

Quick checklist
---------------

- **Hanging notes on purpose?** Code that disconnected a synth from a clip
  or MIDI file and let the notes ring on now hears them stop. See
  `Letting go of a synth ends its notes`_.
- **Your own note-offs after a disconnect** are no longer needed. See the
  same section.
- **Waiting before disposing a synth** after ``disconnectSynth`` is no
  longer needed. See `Disconnecting waits for the audio thread`_.
- **Workarounds for a stale MIDI port** (0.4.0's known issue) can go. See
  `MIDI ports`_.

Letting go of a synth ends its notes
------------------------------------

(#1442, #1443, #1449, #1453) A :class:`ClipTransport` or :class:`MidiFile`
that lets go of a :class:`Synth` or :class:`MidiOut` sends note-offs for the
notes it started there. That happens on ``disconnectSynth``, on
``ClipTransport.disconnectMidiOut``, when a playing clip or file is
disposed, and when :py:meth:`System.close` tears the session down. Before,
those notes kept sounding until something else released them.

.. code-block:: dart

   // 0.4.0: release the notes yourself, or they hang.
   clip.disconnectSynth(synth);
   synth.allNotesOff();

   // 0.5.0: the disconnect releases them.
   clip.disconnectSynth(synth);

Notes the synth got from elsewhere (another clip, a :class:`MidiIn`, the
host) are left alone: a clip or file only ends its own notes.

Disconnecting waits for the audio thread
----------------------------------------

(#1436, #1439, #1440) When ``disconnectSynth`` on a :class:`ClipTransport`,
:class:`MidiFile` or :class:`MidiIn` returns, or the clip or file has been
disposed, no engine thread still uses the synth. Disposing the synth right
after is safe:

.. code-block:: dart

   clip.disconnectSynth(synth);
   synth.dispose(); // safe in 0.5.0, no delay needed

The wait happens on the calling thread only and is short (the audio
thread finishes the block it is rendering). Avoid calling it in a loop
that must not block.

MIDI ports
----------

- **One backend on Linux** (#1445). The engine chooses ALSA or JACK once and
  lists and opens every MIDI port on it, so an index from
  :py:meth:`System.midiOutDeviceName` or :py:meth:`System.midiInDeviceName`
  always names the port that :py:meth:`MidiOut.open` or
  :py:meth:`MidiIn.open` opens. A list read from JACK used to open ALSA
  ports by its indices.
- **An open port is shared only while it is the same port** (#1425, #1429,
  #1430, #1433). The engine shares an output port between
  :class:`MidiOut`\ s only while its index still names it and, on ALSA and
  JACK, its connection still exists. Otherwise a new port opens. 0.4.0
  listed this as a known issue: there, ``MidiOut.open(index)`` could hand
  out a dead connection after a port went away.
- **A deleted** ``.midiout`` **frees its port** (#1426). Removing a
  ``.midiout`` with :py:meth:`Patcher.deleteObject`, or emptying the patch
  with :py:meth:`Patcher.clear`, closes the port shortly after, also on a
  patcher that is not rendering. Before, the port stayed open until the next
  edit or until the patcher was disposed.

Patcher
-------

- A ``.table`` send that arrives while another is going out is dropped
  (#1441), as ``.bag`` already did.

Where to go next
----------------

- :doc:`/tutorials/06_clocks_and_clips`: starting and stopping a clip on a
  beat.
- :doc:`/api/clip`: :class:`ClipTransport` and its new ``playAt``,
  ``stopAt``, ``cancelPlayAt`` and ``cancelStopAt``.
