Upgrading to package:yse 0.4.0 (libYSE 3.3)
=============================================

``package:yse`` 0.4.0 moves the binding from libYSE v3.2.1 to **libYSE
v3.3.0**. Most programs build and run as they are. Three things can need a
change in Dart code: an exhaustive ``switch`` over ``InletAccepts``, a class
that implements :class:`Patcher` (two methods now return a value), and code
that worked around an engine behaviour that has changed. On Linux the list
of runtime packages is different. This page lists every change a program
written against ``package:yse`` 0.3.0 can notice, with the old and the new
code where code changes.

New features that change nothing existing are in the `CHANGELOG
<https://github.com/yvanvds/dart-yse/blob/main/CHANGELOG.md>`_, not here.
The engine-side list is upstream's `libYSE 3.3 release notes
<https://github.com/yvanvds/yse-soundengine/releases/tag/v3.3.0>`_.
Issue numbers below are dart-yse issues unless they say *upstream*.
Coming from 0.2.0? Read :doc:`upgrading_0_3` first. Moving on to 0.5.0
(libYSE 3.4)? Continue with :doc:`upgrading_0_5`.

Quick checklist
---------------

- **Linux:** install ``libasound2t64`` and ``libjack-jackd2-0``;
  ``librtmidi6`` is no longer needed. See `Linux runtime packages`_.
- **Exhaustive switches** over ``InletAccepts`` need a ``link`` case. See
  `Patcher API`_.
- **Patch editors** that check cords against ``PatcherInlet.accepts``: many
  more inlets report ``list``. See `Patcher API`_.
- **Meters** read the largest magnitude and fall to 0 by themselves. See
  `Channels`_.
- **Patches that write files:** await ``Patcher.close()`` rather than
  calling ``dispose()`` right after a ``write``. See `Patch files`_.
- **A path resolver that refuses absolute paths** drops the ``~playlist``
  clips of patches saved with 0.3.0. See `Patch files`_.
- **Listeners to** ``Patcher.messages`` receive messages they did not get
  before. See `Messages and arguments`_.
- **The log file** appears only once something is written to it. See
  `Log`_.

Linux runtime packages
----------------------

RtMidi is linked into the engine (#150; upstream #1412)
   libYSE 3.2.1 needed the distribution's ``librtmidi.so.6``, which Ubuntu
   26.04 no longer has. The engine now contains RtMidi, and one build loads
   on Ubuntu 24.04 and 26.04 alike. The packages to install, under the same
   names on both:

   .. code-block:: sh

      # 0.3.0
      sudo apt-get install -y libportaudio2 libsndfile1 librtmidi6

      # 0.4.0
      sudo apt-get install -y libportaudio2 libsndfile1 libasound2t64 libjack-jackd2-0

   On Fedora: ``sudo dnf install portaudio libsndfile alsa-lib``. Update the
   dependencies of an application you package yourself. The engine needs
   glibc 2.39 or newer. Building it from source takes ``libasound2-dev`` and
   ``libjack-jackd2-dev`` instead of ``librtmidi-dev``; see :doc:`install`.

   On Windows, RtMidi is no longer a separate DLL next to ``libyse.dll``.

Channels
--------

Peak meters read the largest magnitude (#152; upstream #1360)
   ``Channel.peakLinearPre``, ``peakLinearPost`` and their dB versions used
   to report the largest *sample*, so a block that stayed below 0 read as
   silence. They now report the largest magnitude, so a signal with more
   swing below 0 than above reads higher than it did.

Peak meters fall to 0 (#152; upstream #1349)
   A channel that renders nothing now reads 0. Before, it held the level of
   the last block, for instance after its last sound was disposed. The
   workaround of keeping one stopped sound alive can go:

   .. code-block:: dart

      // 0.3.0: a silent sound, only there to let the meter fall
      final keepAlive = Sound.fromBuffer(silence, loop: true);
      meter.value = channel.peakLinearPost();

      // 0.4.0
      meter.value = channel.peakLinearPost();

Writes outside a session (#152; upstream #1352)
   Nothing changes for your code: writing to a channel before
   ``System.init()`` or after ``System.close()`` is still a no-op. The
   engine now sees to that itself, where the wrapper had to in 0.3.0.

Messages and arguments
----------------------

A live ``setParams`` lands at once on a patcher that renders nothing (#152; upstream #1409, #1414, #1415)
   This is a patcher no sound has mounted, one whose sound is stopped,
   paused or virtual, or one whose insert is bypassed or detached. Before,
   the object kept working with its old arguments while
   :py:attr:`PHandle.params` already returned the new ones, and after 64
   waiting edits further ones were dropped:

   .. code-block:: dart

      final add = patcher.createObject('.+', args: '5');
      // ... the patcher is on no sound ...
      add.setParams('100');
      add.sendInt(0, 1);
      // 0.3.0: the object outputs 6
      // 0.4.0: the object outputs 101

   While the patcher renders, the change still lands at the start of the
   next block.

A ``.s`` fired while the patch renders reaches ``Patcher.messages`` (#140; upstream #1353)
   When no ``.r`` in the patch has its name, such a message now arrives on
   :py:attr:`Patcher.messages`. Examples are the file outlet of a ``.coll``
   whose ``read`` has finished, and a ``.s`` driven by a signal object. In
   0.3.0 these were lost to the host. A listener can drop a workaround such
   as polling for the result, but should expect the extra messages:

   .. code-block:: dart

      // [.coll]'s file outlet -> [.s loaded]
      patcher.messages.listen((m) {
        if (m.address == 'loaded') showContents(); // 0.3.0: never called
      });

   The engine queues these and delivers them shortly after the block, up to
   256 at a time; :doc:`/api/patcher` has the limits.

``~number`` starts a new ramp for every number (upstream #1361)
   Sending the target it is already heading for, with a shorter ramp time,
   now cuts a slow fade short. Before, the old ramp ran on. A patch that
   repeats the same target during a ramp restarts the ramp each time.

Patcher API
-----------

``InletAccepts`` gains ``link`` (#149; upstream #1410)
   It marks an inlet that takes a link cord: the left inlet of ``~tapout``.
   An exhaustive ``switch`` over the enum needs the new case:

   .. code-block:: dart

      String label(InletAccepts a) => switch (a) {
        // ... the 0.3.0 cases ...
        InletAccepts.link => 'link',
      };

   An editor that compares an outlet's type with ``accepts`` should treat a
   link outlet (:py:attr:`PatcherOutlet.isLink`, ``~tapin``'s) apart: its
   type is still ``OutType.buffer``, but it goes only into an inlet with
   ``InletAccepts.link``.

Many more inlets report ``InletAccepts.list`` (#152; upstream #1357, #1365, #1367, #1370)
   These are inlets that take their object's word messages (``clear``,
   ``size 8``, ``reset``) or the lists of the left inlet. The engine already
   delivered such messages; only the report was wrong. An editor that
   refuses cords by ``accepts`` now allows, for example, ``.filterdesign``
   into ``~cascade``, and can drop its exceptions for them. Update a saved
   copy or a test that lists what each inlet accepts.

``connect`` and ``parseJson`` return a value (#149; upstream #1410)
   Both returned ``void``. :py:meth:`Patcher.connect` now returns a
   :class:`PatcherConnectResult` with the reason a cord was refused, and
   :py:meth:`Patcher.parseJson` returns how many saved cords were dropped.
   Calls that ignore the result keep working. A class that ``implements
   Patcher``, such as a test fake, has to return the new types.

   .. code-block:: dart

      // 0.3.0: count the cords to see whether the new one was drawn
      final before = from.connectionCount(0);
      patcher.connect(from, outlet: 0, to: to, inlet: 0);
      final drawn = from.connectionCount(0) > before;

      // 0.4.0
      final result = patcher.connect(from, outlet: 0, to: to, inlet: 0);
      final drawn = result == PatcherConnectResult.ok;

Patch files
-----------

File requests run in the order the patch sent them (#152; upstream #1376)
   With a :py:attr:`Patcher.pathResolver` installed, a message that needs no
   file name could overtake an earlier one that was waiting for the
   resolver: ``open note.wav`` followed by ``preload 2`` on an ``~sflist``
   lost the cue. Now the order holds, and you can remove a pause you put
   between such messages. The other side of it: a slow answer holds up the
   patcher's later requests, so answer quickly.

A request keeps the resolver it was sent under (#152; upstream #1371, #1378, #1379)
   If the resolver is removed before it was asked about a request, that
   request fails. Before, it could run under the engine's own rules and
   write into the working directory.

Sampling objects wait for a free place (#152; upstream #1374, #1377)
   A patcher has room for four file requests at a time. When they are
   taken, messages to ``~buffer``, ``~polybuffer``, ``~waveform``,
   ``~sfplay``, ``~sflist`` and ``~playlist`` now wait instead of being
   lost. Other objects still lose the request, but the engine logs it and
   :py:attr:`Patcher.fileRequestsDropped` counts it (#146).

Close a patcher that still has files to write (#143)
   As in 0.3.0, :py:meth:`Patcher.dispose` and ``System.close()`` refuse the
   requests still waiting for the resolver, so a ``write`` sent just before
   them may never land. The new :py:meth:`Patcher.close` waits for them,
   five seconds at most by default, and then disposes the patcher:

   .. code-block:: dart

      coll.sendList(0, 'write scores.txt');

      // 0.3.0: the write may be refused
      patcher.dispose();

      // 0.4.0: the write lands first
      await patcher.close();

   Before ``System.close()``, close all patchers together with
   ``await Future.wait([for (final p in patchers) p.close()])``.

``~playlist`` saves the name of a clip (upstream #1392)
   It used to save the path the resolver had answered, so a project lost its
   clips when its folder moved. Now the name the patch gave is saved, and
   the resolver is asked again on load.

   **Check your resolver if you have patches saved with 0.3.0.** They hold
   full paths, which 0.3.0 opened without asking the resolver. Now it is
   asked about those too, and a resolver that refuses absolute paths drops
   the clips on load. Accept an absolute path that lies inside the folder
   your resolver serves.

Log
---

The log file opens on its first line (#141; upstream #1413)
   Any use of the log used to create an empty ``YSElog.txt`` in the working
   directory and hold it open until the process ended. Now:

   - The file is created by the first message written to it. Do not expect
     it to exist after ``init()``.
   - It is never opened while :py:attr:`Log.messages` has a listener.
   - ``System.close()`` closes it, so on Windows its folder can be deleted
     afterwards. A message logged later opens it again.

   Code that only kept the stray file away can go:

   .. code-block:: dart

      // 0.3.0: an empty YSElog.txt appeared although the app has a listener
      Log.instance.messages.listen(show);
      sys.init();
      // ...
      sys.close();
      File('YSElog.txt').deleteSync();

      // 0.4.0: no file is made
      Log.instance.messages.listen(show);
      sys.init();
      // ...
      sys.close();

MIDI and devices
----------------

MIDI output ports close when nothing uses them (#152; upstream #1407)
   An output port used to stay open until the process ended. It now closes
   shortly after the last :class:`MidiOut`, connected :class:`ClipTransport`
   or patcher with a ``.midiout`` on it is disposed (for a
   ``ClipTransport``, at the next rendered block), and other applications can
   open the device. Deleting only the ``.midiout``, or clearing the patcher,
   can leave the port open until the patcher is disposed (fixed in 0.5.0,
   see :doc:`upgrading_0_5`). Keep one
   ``MidiOut`` alive if you want to hold the port between uses:

   .. code-block:: dart

      // 0.3.0: the port stayed open between these two
      MidiOut.open(0)..noteOn(channel: 0, pitch: 60, velocity: 100)..dispose();
      MidiOut.open(0)..noteOff(channel: 0, pitch: 60)..dispose();

      // 0.4.0: hold the port for as long as you use it
      final out = MidiOut.open(0);
      out.noteOn(channel: 0, pitch: 60, velocity: 100);
      // ...
      out.noteOff(channel: 0, pitch: 60);
      out.dispose();

A direction without channels has latency 0 (upstream #1397)
   ``Device.inputLatency`` of a device without inputs, and
   ``Device.outputLatency`` of one without outputs, could be a made-up
   number on Windows.

Sound of filters and phasor objects
-----------------------------------

These fixes change what a patch, or the matching class of
:doc:`package:yse/dsp.dart </api/dsp_processors>`, outputs:

- ``~cascade`` / ``dsp.BiquadCascade`` (upstream #1354) starts again from
  silence when a new coefficient list differs much from the running one.
  Before, the output could blow up. Small steps still glide. A ``clear``
  sent before every new design is no longer needed.
- ``.filterdesign`` / ``dsp.FilterDesign`` (upstream #1363) spreads the gain
  over all sections instead of putting it in the first. The filter is the
  same, but the coefficients are different numbers: update code or tests
  that compare them.
- ``~where`` / ``dsp.PhasorWhere`` (upstream #1381) no longer reports almost
  no time remaining for one sample when the phase jumps. A real speed-up to
  more than twice the speed shows one sample later.
- ``~what`` / ``dsp.PhasorWhat`` in trigger mode 3, *equals* (upstream
  #1380), matches a phase to within 2\ :sup:`-24` of a cycle, so a ramp now
  matches 0 every time it wraps. Before, rounding could make it miss.
- ``~sine``, ``~bp``, ``~lp``, ``~hp`` and ``~vcf`` (upstream #1386) take an
  int on their number inlets.

Fixed in libYSE 3.4
-------------------

This was open when 0.4.0 was released; 0.5.0 has the fix
(:doc:`upgrading_0_5`).

- `#1425 <https://github.com/yvanvds/yse-soundengine/issues/1425>`_:
  ``MidiOut.open(index)`` can return a connection to the wrong port. The
  engine shares open output ports by index. When a port disappears while a
  :class:`MidiOut` on it is still alive, the ports after it move up, and
  opening the index that now names another port gives the old connection.
  Dispose a ``MidiOut`` before the port it uses goes away, most of all with
  virtual ports.

Where to go next
----------------

- :doc:`/api/patcher`: refused cords and link cords, copying an object with
  ``dumpState`` / ``restoreState``, file requests, variadic parameters,
  whether a sound still owns a patcher (``isMounted``).
- :doc:`/api/midi`: virtual ports.
- :doc:`/api/dsp_processors` (*Sample buffers*): ``SampleBuffer.writes``.
