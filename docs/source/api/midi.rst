MIDI
====

Standard MIDI file playback (:class:`MidiFile`), output port
(:class:`MidiOut`), and input port (:class:`MidiIn`).

Upstream: :yse-cpp:`YSE::midiOut / midiIn <api/midi.html>`.

.. include:: _generated/midi_file.rst

.. include:: _generated/midi_out.rst

.. include:: _generated/midi_in.rst

Message types
-------------

.. include:: _generated/midi_in_raw_message.rst

.. include:: _generated/midi_in_parsed_message.rst

Channel numbering
-----------------

MIDI channels are counted from two different bases, depending on the layer:

.. list-table::
   :header-rows: 1

   * - Layer
     - Range
     - Used by
   * - Wire level (status-byte low nibble)
     - ``0..15``
     - :class:`MidiOut` sends, :class:`MidiInParsedMessage` ``channel``,
       the status byte given to ``MidiIn.inject``
   * - Musical layer
     - ``1..16``; ``0`` = omni on a synth call
     - :class:`Synth`, :class:`ClipEvent`, :class:`Note` / :class:`PNote`,
       the ``MidiIn.connectSynth`` ``channelFilter``, the channel the
       patcher's MIDI input objects (``.notein``, ...) report

So MIDI channel 1 is ``0`` on a :class:`MidiOut` and ``1`` on a
:class:`Synth`. On a synth call ``0`` means *every channel*, never channel 1.
A :class:`ClipTransport` routed to a :class:`MidiOut` converts for you
(``channel - 1`` on the wire); add one yourself when feeding a parsed
:class:`MidiIn` message into a synth by hand.

Virtual ports
-------------

``MidiIn.openVirtual(name)`` and ``MidiOut.openVirtual(name)`` create a port
that belongs to this process, instead of opening a device. Other applications
and this process itself can open it by index, so a name of its own makes it a
private MIDI wire. This one captures what is sent to it:

.. code-block:: dart

   final name = 'my-app-$pid'; // pid from dart:io
   final wire = MidiIn.openVirtual(name);
   wire.rawMessages.listen((m) => print(m.bytes));

   final sys = System.instance;
   final index = [
     for (var i = 0; i < sys.midiOutDeviceCount; i++) sys.midiOutDeviceName(i),
   ].indexWhere((n) => n.contains(name));
   final out = MidiOut.open(index)..raw([0xC0, 5]); // prints [192, 5]

- A virtual *input* is listed among the *output* devices, where senders (a
  :class:`MidiOut` or a patch's ``.midiout``) look for it. A virtual *output*
  is listed among the *input* devices.
- The listed name contains the name you gave but is longer (on ALSA
  ``<name>:<name> <client>:<port>``), so search with ``contains``.
- Where no port could be opened, both throw a :class:`YseException`. Its
  status is ``YSE_ERR_UNSUPPORTED`` on Windows and in builds without MIDI
  device support (macOS, Android), and ``YSE_ERR_MIDI`` when the backend
  refused, for one on a Linux host without an ALSA sequencer.

Driving a patch's MIDI input
----------------------------

``MidiIn.inject(port, bytes)`` hands one message to the patcher objects that
listen on input ``port`` (``.notein``, ``.ctlin``, ``.midiin``,
``.sysexin``, ...), as if a device had sent it. It needs no device or loopback
port, so a host can drive a patch from its own UI, or test it:

.. code-block:: dart

   final p = Patcher()..name = 'keys';
   final notein = p.createObject(Obj.mNotein, args: '7');
   final pitch = p.createObject(Obj.gSend, args: 'pitch');
   p.connect(notein, outlet: 0, to: pitch, inlet: 0);
   final sound = Sound.fromPatcher(p)..play();

   Bus.subscribe('patcher.keys.pitch').listen((f) => print(f.value));
   MidiIn.inject(7, [0x90, 60, 100]); // note-on, channel 1
   // A later System.update() prints BusInt(60).

- ``port`` is the objects' ``port`` argument, ``0..7``. An object on port
  ``n`` opens MIDI input device ``n`` when there is one, and the engine then
  refuses to inject on that port (``YSE_ERR_MIDI``): pick a port at or past
  ``System.midiInDeviceCount``.
- The objects take the message on the next audio block, and what they
  trigger runs on the audio thread. A ``.s`` they drive therefore reaches
  :class:`Bus` subscribers (int and float values) and the patch's ``.r``
  objects, not ``Patcher.messages``.
- Builds without MIDI device support (macOS, Android) have no MIDI input
  objects and refuse every injection with ``YSE_ERR_MIDI``.
