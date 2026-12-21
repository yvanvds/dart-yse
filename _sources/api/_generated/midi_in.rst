MidiIn
======

.. code-block:: dart

   class MidiIn implements Finalizable

MIDI input port (Windows / Linux only; backed by RtMidi upstream).

Enumerate device counts with [System.midiInDeviceCount] and names
with [System.midiInDeviceName], then open one with [MidiIn.open], or
create a port of your own with [MidiIn.openVirtual].

Two modes of consumption — subscribe to either or both:
  * [rawMessages] — full message bytes as a [Uint8List].
  * [parsedMessages] — pre-decoded channel-voice scalars.

Channel numbering has two bases. The parsed stream reports the
**wire-level, 0-based** channel (`0..15`, see
[MidiInParsedMessage.channel]), while [connectSynth]'s `channelFilter`
uses the musical layer's **1-based** numbering (`1..16`, `0` = every
channel) shared with [Synth] and [ClipEvent].

Native callbacks fire on RtMidi's internal input thread.
`NativeCallable.listener` posts each event back to the isolate that
created this `MidiIn`, so Dart code only ever sees messages
serialised in the isolate's event queue.

Constructors
------------

.. code-block:: dart

   factory MidiIn.open(int port)

Open the MIDI input device at [port].

.. code-block:: dart

   factory MidiIn.openVirtual(String name)

Open a virtual input port of this process's own, called [name], instead
of a device (libYSE 3.3, upstream #1411).

Other applications, and this process's own [MidiOut]s and `.midiout`
patcher objects, see it in their list of MIDI **output** devices
([System.midiOutDeviceCount] / [System.midiOutDeviceName]) and can open
it by index. What they send arrives on [rawMessages], [parsedMessages]
and connected synths, as from a device. Under a name of its own it is a
private MIDI wire, unlike a loopback port the whole machine shares:

.. code-block:: dart

   final wire = MidiIn.openVirtual('my-app-$pid');
   wire.rawMessages.listen((m) => print(m.bytes));

   final sys = System.instance;
   for (var i = 0; i < sys.midiOutDeviceCount; i++) {
     if (!sys.midiOutDeviceName(i).contains('my-app-$pid')) continue;
     MidiOut.open(i).raw([0xC0, 5]); // prints [192, 5]
     break;
   }


The listed name contains [name] but is not equal to it (on ALSA it is
`<name>:<name> <client>:<port>`). Every call opens a new port, even for
a [name] already in use. [close] or [dispose] removes it.

Throws [YseException] when no port was opened, with the same statuses
as [MidiOut.openVirtual]: `YSE_ERR_UNSUPPORTED` where there are no
virtual ports (Windows, or a build without MIDI device support),
`YSE_ERR_MIDI` when the backend refused the port, and
`YSE_ERR_INVALID_ARGUMENT` for an empty [name].

Static accessors
----------------

.. code-block:: dart

   static const int maxPatcherPort

The highest input port a patcher's MIDI input objects can listen on;
[inject] accepts ports `0..maxPatcherPort`.

Static methods
--------------

.. code-block:: dart

   static void inject(int port, List<int> bytes)

Hand one MIDI message to the patcher's MIDI input objects (`.notein`,
`.ctlin`, `.midiin`, `.sysexin`, ...) listening on input [port], as if
it had arrived from a device on that port (libYSE 3.2, upstream #1247).

This drives or tests a patch's MIDI input without hardware or a
loopback port. No [MidiIn] is involved, so this is static. The objects
decode, filter and emit exactly as they would for a device, on the next
audio block that runs their patcher (the patcher must be playing in a
[Sound], or rendered with [System.renderOffline]).

Those blocks run on the audio thread, and so does everything the
objects trigger. A `.s` they drive reaches the `.r`s in the patch and
[Bus] subscribers (int and float values, as `patcher.<name>.<slot>`),
but never [Patcher.messages], whose send callback is not called from
the audio thread. GUI values (`.i`, `.f`, ...) show the result too.

.. code-block:: dart

   // [.notein 1] reports pitch 60, velocity 100, channel 1.
   MidiIn.inject(1, [0x90, 60, 100]);


[port] is the objects' `port` argument, `0..`[maxPatcherPort]. [bytes]
is one complete message and is copied for the call. Its status byte is
wire-level, so channel 1 is `0x_0` here although the objects report it
as `1`. A SysEx dump is delivered whole or, past the objects' 8192-byte
limit, dropped and logged, never cut short. A port no object listens to
accepts the message and drops it.

The message is checked like [MidiOut.raw] before it reaches the engine,
and an [ArgumentError] is thrown for a value outside `0..255` or a
malformed message (see [MidiOut.raw] for the rules). A negative [port]
throws a [RangeError].

Throws [YseException] when the engine refuses the message:

* `YSE_ERR_INVALID_ARGUMENT` for empty [bytes] or a [port] past
  [maxPatcherPort];
* `YSE_ERR_MIDI` when the engine holds [port] open on a real device.
  An object on input port `n` opens device `n` when there is one (see
  [System.midiInDeviceCount]), and that device's input thread is then
  the only producer the port's queues allow. Inject on a port with no
  device behind it;
* `YSE_ERR_MIDI` on builds without MIDI device support (macOS,
  Android), where the patcher has no MIDI input objects either.

Call it from the isolate that called [System.init], never from an
audio or device callback.

Properties
----------

.. code-block:: dart

   bool get isOpen

Whether the underlying RtMidi port is currently open.

.. code-block:: dart

   Stream<MidiInRawMessage> get rawMessages

Broadcast stream of raw MIDI messages. Lazily installs the native
callback on first subscription and uninstalls when the last
subscriber cancels.

Messages still queued when the last subscriber cancels (or the port
is [dispose]d) are not delivered, but their native buffers are still
released.

.. code-block:: dart

   Stream<MidiInParsedMessage> get parsedMessages

Broadcast stream of pre-decoded MIDI messages. Lazily installs the
native callback on first subscription and uninstalls when the last
subscriber cancels.

Methods
-------

.. code-block:: dart

   void close()

Close the port. The instance remains valid but emits no further
messages until re-created.

.. code-block:: dart

   void connectSynth(Synth synth, {int channelFilter = 0})

Route incoming device MIDI into an internal [synth] (upstream #371).

Every channel-voice message received on the open port is mapped to the
synth's normalized note API and pushed onto its inbox on RtMidi's input
thread. [channelFilter] is a 1-based `1..16` MIDI channel to accept, or
`0` (the default) for every channel — note the parsed stream reports the
same channel 0-based, so channel 1 there is filter `1` here. May be called for several synths (up to a
small fixed cap); re-connecting an already-connected synth just updates
its channel filter. [synth] must outlive the connection —
[disconnectSynth] it (or close/dispose this port) before disposing the
synth. The port holds a Dart reference to [synth] until [disconnectSynth]
or [dispose], so garbage collection never frees it under the connection.

.. code-block:: dart

   void disconnectSynth(Synth synth)

Stop routing incoming device MIDI into [synth]. Safe to call for a synth
that was never connected.

When this returns, no engine thread still uses [synth], so it may be
disposed right after (since libYSE 3.4).

.. code-block:: dart

   void dispose()

Destroy the underlying native port and detach the finalizer.

Also clears both callbacks and closes [rawMessages] and
[parsedMessages] (listeners get `onDone`).

