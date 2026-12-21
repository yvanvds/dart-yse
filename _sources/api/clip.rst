Clip transport
==============

Engine-driven, beat-timed MIDI playback. A :class:`ClipTransport` loops a
flat list of :class:`ClipEvent` against a :class:`DomainClock`, dispatched
from the audio thread — so the Dart side never has to time a ``noteOn`` /
``noteOff`` itself. The event list is replaceable while playing (the engine
swaps it at the next audio-block boundary), and playback routes to one or
more :class:`MidiOut` sinks and :class:`Synth`\ s. A clip starts and stops
either at once (``play`` / ``stop``) or on a beat of its clock (``playAt`` /
``stopAt``), so two clips can hand over on the same beat; see
:doc:`/tutorials/06_clocks_and_clips`.

A clip and its clock may be disposed in either order: a clip whose clock is
gone simply stops firing. Stopping, disposing or disconnecting a sink from a
clip releases every note it still has sounding there.

Upstream: :yse-cpp:`YSE::clip <api/clips.html>`.

.. include:: _generated/clip_transport.rst

.. include:: _generated/clip_event.rst
