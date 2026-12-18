Patcher
=======

Modular Max/MSP-style DSP / event graphs. A :class:`Patcher` owns a
collection of :class:`PHandle`-shaped objects wired together by inlets
and outlets. The graph can be built programmatically, driven from
Dart code, serialised to JSON, and replayed.

Upstream: :yse-cpp:`YSE::patcher / pHandle <api/patcher.html>`, and the
:yse-cpp:`patcher guide <patcher/index.html>` (messages, time, data,
files, subpatchers, host I/O).

For an end-to-end walk-through, see :doc:`/tutorials/05_patcher`. The
list of object types ``createObject`` accepts is on the
:doc:`patcher_objects/index` reference page.

Patcher
-------

.. include:: _generated/patcher.rst

Disposing a patcher after its sound
-----------------------------------

Dispose the :class:`Sound` first, then the patcher. Doing both in a row is
safe, although the engine lets go of the patcher a moment after
:py:meth:`Sound.dispose` returns. :py:attr:`Patcher.isMounted` reads
``true`` until then, and it decides where the patch is freed:

- While it is ``true``, :py:meth:`Patcher.dispose` only detaches the patch,
  and the engine frees it later on its background thread.
- Once it is ``false``, :py:meth:`Patcher.dispose` frees the patch, with
  everything its objects hold, before it returns.

A host that wants the second polls ``isMounted`` after disposing the sound,
with a time limit, while the engine keeps running and ``System.update()`` is
called as usual.

Refused cords and link cords
----------------------------

:py:meth:`Patcher.connect` answers with a :class:`PatcherConnectResult`:
``ok``, or the reason the engine refused the cord. The same reason is in the
engine log (:py:attr:`Log.messages`). :py:meth:`Patcher.parseJson` returns
how many saved cords it had to drop.

.. code-block:: dart

   final result = patcher.connect(from, outlet: 0, to: to, inlet: 0);
   if (result == PatcherConnectResult.signalLoop) {
     // tell the user to go through ~tapin / ~tapout
   }

A ``~tapin``'s outlet is a **link outlet**. Its data type is
``OutType.buffer``, but its cord carries no samples: it lets a ``~tapout``
read the ``~tapin``'s delay line. An editor that checks a cord before it
reaches the engine needs to know two things about it:

- It goes only into an inlet that accepts a link, the left inlet of
  ``~tapout``, which takes one.
- It does not count when looking for a signal loop, so
  ``~tapin → ~tapout → ~* → ~tapin`` is legal.

Ask a live object with :py:meth:`PHandle.isLinkOutput` and
:py:meth:`PHandle.acceptsLinkInput`, or an object type with
:py:attr:`PatcherOutlet.isLink` and ``InletAccepts.link`` in
:py:attr:`PatcherInlet.accepts`.

.. include:: _generated/patcher_connect_result.rst

PHandle
-------

A :class:`PHandle` is the wrapper's view of one object inside a
:class:`Patcher`. The handle is owned by the patcher — destruction is
through :py:meth:`Patcher.deleteObject`, never by letting the handle
go out of scope. Use :class:`PHandle` to inspect an object's
structure (type, inlets, outlets), walk its outgoing connections,
push messages straight to one of its inlets, and read or write its
GUI metadata.

.. include:: _generated/p_handle.rst

Copying an object
-----------------

Type, arguments and GUI properties do not describe every object: a ``.coll``
has entries, a ``.function`` points, a ``.preset`` slots.
:py:meth:`PHandle.dumpState` reads those contents as JSON and
:py:meth:`PHandle.restoreState` writes them onto another object, also while
the patch plays:

.. code-block:: dart

   final copy = patcher.createObject(original.type, args: original.params);
   copy.restoreState(original.dumpState());

- An object with nothing to save has an empty state, and restoring that
  changes nothing.
- ``dumpState`` throws a :class:`YseException` when the contents stay busy;
  try again later. ``restoreState`` throws one for JSON the object cannot
  read, and leaves the object as it was.
- **Contents shared by name are kept**, not overwritten: a named ``.coll``,
  ``.dict`` or ``.array``, a ``~polybuffer`` set, an ``~sflist`` table. A copy
  with the same name already shares them.
- **A** ``.preset`` names the objects in its slots by :py:attr:`PHandle.id`
  here, in the ``"object"`` fields. When the controlled objects are copied
  too, replace each ID with the copy's before restoring; otherwise the copied
  preset controls the originals. In :py:meth:`Patcher.dumpJson` the same
  fields hold a position among the saved objects instead, so a state taken
  from a dump does not fit ``restoreState`` for a ``.preset``.

GUI controls
------------

An editor draws a control by polling its **GUI value**, a list of string
cells. Scalar controls (``.slider``, ``.i``, ``.f``, ``.dial``,
``.incdec``, ``.t``) have one cell; structured ones (``.multislider``,
``.rslider``, ``.matrixctrl``, ``.kslider``, ``.function``,
``.xyslider``, ``.umenu``, ...) have several.

- **Read the whole state** with :py:attr:`PHandle.guiValue` — one engine
  call, one coherent snapshot, cells space separated.
- **Read one cell** with :py:attr:`PHandle.guiValueCount` and
  :py:meth:`PHandle.guiValueAt`. These are sampled one call at a time and
  are **not atomic** across cells (an edit can land between two reads, and
  the count can change), so use ``guiValue`` when coherence matters. A
  read past the count answers ``''``.
- **Write** — there is no setter, by design. State goes back in as an
  ordinary message on inlet 0, passing the object's own clamps and outlet
  sends. :py:meth:`PHandle.restoreGuiValue` sends a saved ``guiValue``
  string back; :py:meth:`PHandle.setGuiValueAt` sends ``set <index>
  <value>`` (on ``.textedit``, whose one cell is free text, the value is
  sent as the whole state instead). Both require
  :py:attr:`PHandle.guiValueIsSettable` and are thin wrappers over
  ``sendList(0, ...)``.

Polls can be **destructive**: ``.b`` reports a pending press and clears
it, which is also why ``.b`` is not settable (a momentary ``.led`` /
``.textbutton`` does the same with ``1`` / ``0``). Each ``guiValue`` and
``guiValueAt`` read is a single engine call, so a press is reported once,
to the poll that takes it. For a given object, poll
either the whole-state read *or* the per-cell reads once per frame, never
both. Cell strings are engine-formatted (zero reads ``0.``); parse them
rather than comparing text.

GUI *properties* (:py:meth:`PHandle.getGuiProperty` /
:py:meth:`PHandle.setGuiProperty`) are a different thing: editor
decoration such as geometry or colour, opaque to the engine and persisted
with the patch under the ``"gui"`` key of :py:meth:`Patcher.dumpJson`.
They are not live control state.

All of these are synchronous engine calls on the isolate that called
``System.init()``; none involves a callback.

Display objects
---------------

libYSE 3.2 adds signal objects that measure or hold data for the host to
draw: ``~meter``, ``~levelmeter``, ``~gridmeter``, ``~number``,
``~scope``, ``~spectroscope``, ``~plot`` and ``~waveform``. The engine
only measures; how the result looks is up to the host. Each publishes its
state as a GUI value of space-separated numbers, laid out as its entry on
the :doc:`patcher_objects/analysis` page describes (``~waveform``, on the
:doc:`patcher_objects/sampling` page, has its layout listed field by field
on :class:`WaveformViewState`), and a typed reader on :class:`PHandle`
decodes it:

.. list-table::
   :header-rows: 1

   * - Object
     - Reader
     - Result
   * - ``~meter``
     - :py:meth:`PHandle.readMeter`
     - :class:`MeterState`, amplitudes
   * - ``~levelmeter``
     - :py:meth:`PHandle.readLevelMeter`
     - :class:`MeterState`, dB (silence reads -200)
   * - ``~gridmeter``
     - :py:meth:`PHandle.readGridMeter`
     - :class:`GridMeterState`
   * - ``~number``
     - :py:meth:`PHandle.readSignalNumber`
     - :class:`SignalNumberState`
   * - ``~scope``
     - :py:meth:`PHandle.readScope`
     - :class:`ScopeTrace`
   * - ``~spectroscope``
     - :py:meth:`PHandle.readSpectrum`
     - :class:`SpectrumFrame`
   * - ``~plot``
     - :py:meth:`PHandle.readPlot`
     - :class:`PlotFrame`
   * - ``~waveform``
     - :py:meth:`PHandle.readWaveform`
     - :class:`WaveformViewState`

Each read is **one** engine call, decoded straight from the bytes the engine
wrote, without building or splitting a string. So every field of a result
comes from the same trace or frame, never half from one and half from the
next, and a host can poll at frame rate. Point arrays (a trace's
minimums and maximums, a frame's bins, a subplot's values) are
``Float32List``.

- A ``~scope`` reports an empty trace (``0 0 0``, :py:attr:`ScopeTrace.isEmpty`)
  before its first one finishes, a ``~spectroscope`` an empty frame.
- :py:attr:`ScopeTrace.traceNumber`, :py:attr:`SpectrumFrame.frameNumber`,
  :py:attr:`PlotFrame.frameNumber` and :py:attr:`WaveformViewState.changeNumber`
  go up with every new trace, frame or change. Compare one with the last
  drawn to skip a redraw; a sonogram can tell from the jump how many
  frames it missed.
- A reader on an object of another type throws ``StateError``, and a value
  that does not have the documented shape a ``FormatException``.

.. code-block:: dart

   final scope = patcher.createObject(Obj.dScope, args: '2 64 0 1 0.5');
   var drawn = 0;
   // Every frame:
   final trace = scope.readScope();
   if (trace.traceNumber != drawn) {
     drawn = trace.traceNumber;
     // draw trace.mins / trace.maxs, trace.points pairs
   }

.. include:: _generated/meter_state.rst

.. include:: _generated/grid_meter_state.rst

.. include:: _generated/signal_number_state.rst

.. include:: _generated/scope_trace.rst

.. include:: _generated/spectrum_frame.rst

.. include:: _generated/plot_frame.rst

.. include:: _generated/plot_subplot.rst

.. include:: _generated/plot_axis.rst

.. include:: _generated/waveform_view_state.rst

Host I/O
--------

A patcher talks to the host three ways:

- **In, by name** — :py:meth:`Patcher.passBang`, ``passInt``,
  ``passFloat`` and ``passString`` deliver a value to every ``.r``
  (``Obj.gReceive``) object with that name in the patcher.
- **Out, by name** — :py:attr:`Patcher.messages` is a broadcast stream of
  every message the patcher sends to a name *no* ``.r`` in it receives:
  a ``.s`` (``Obj.gSend``) in the patch, or a ``pass*`` call with nothing
  listening. Each :class:`PatcherMessage` carries that name and a
  :class:`BusValue` (lists arrive as a :class:`BusString`). The native
  callback is installed on the first listen and cleared on the last
  cancel; while it is installed, ``pass*`` returns ``true`` even for a
  name nothing receives.
- **The bus** — in a patcher named ``foo``, a ``.s x`` also publishes to
  ``patcher.foo.x`` and a ``.r x`` hears a :py:meth:`Bus.publish` to that
  address. See :doc:`bus`.

The engine calls the send callback on whichever thread emitted the
message: the control thread for a ``pass*`` or a ``PHandle.send*``, an
engine worker thread for a timer-driven one (a millisecond ``.metro``),
never the audio thread. The wrapper therefore bridges it with a
``NativeCallable.listener``: messages are queued to the isolate and
delivered asynchronously from its event loop, so listeners may call back
into the patcher. Every native message block is freed exactly once,
including messages still in flight when :py:meth:`Patcher.dispose` or
``System.close()`` tears the stream down.

A ``.s`` fired **while the patch renders** arrives too (since libYSE 3.3):
the file outlet of a ``.coll`` whose ``read`` has finished, for example, or
a ``.s`` driven by a signal object. The engine queues these and calls back
from its background thread shortly after the block, in the order they were
sent. Two limits apply to them:

- The queue holds 256 messages per patcher. A message that does not fit is
  dropped, as is a list of 256 bytes or longer and a message to a name of
  64 bytes or longer (a ``.s`` already refuses such a name when it is set).
  The engine logs how many were lost (see :py:attr:`Log.messages`).
- The bus carries only their int and float values. Listen to
  :py:attr:`Patcher.messages` for bangs and lists.

.. include:: _generated/patcher_message.rst

Files a patch reads and writes
------------------------------

Objects such as ``.coll``, ``.textfile``, ``~buffer``, ``~sfplay`` and
``~sfrecord`` name files in the patch. A relative name resolves against
the process working directory, on every platform (on Windows since libYSE
3.2; before, it resolved next to the executable).

- **Reads** take any path, absolute or relative.
- **Writes are confined to the working directory** (since libYSE 3.2). An
  absolute name, or one that climbs out of the working directory with
  ``..``, is refused: nothing is written, and the engine logs a warning
  (``patcher: write refused, ...``; set :py:attr:`Log.level` to
  ``LogLevel.warning`` or ``LogLevel.debug`` to see it). This covers
  ``.coll``, ``.textfile`` and the other text writers, and the sound-file
  writes of ``~sfrecord``, ``~buffer`` and ``~polybuffer``. A patch is
  data a user may have downloaded, and a write truncates whatever it
  names.

A patcher has room for **four file requests at a time**, and a finished one
keeps its place until the patcher renders. When all four are taken, messages
to ``~buffer``, ``~polybuffer``, ``~waveform``, ``~sfplay``, ``~sflist`` and
``~playlist`` wait their turn, up to 64 per object. Requests from other
objects, such as a ``.coll``'s ``write``, are dropped and the engine logs the
loss.

- :py:meth:`Patcher.close` waits, up to a time limit, for the requests to
  finish and then disposes the patcher. Await it instead of calling
  :py:meth:`Patcher.dispose` when a file the patch was just told to write
  should land; ``dispose()`` and ``System.close()`` refuse every request
  still waiting for the path resolver.
- :py:attr:`Patcher.fileRequestsInFlight` counts the requests that are not
  finished yet. **0 does not mean there is room** for
  another request: a finished one keeps its place until a render delivers
  it, and messages waiting in a ``~buffer`` are not counted.
- :py:attr:`Patcher.fileRequestsDropped` counts the requests that were lost.
  It only grows; compare it with an earlier reading to tell the user about a
  new loss.

A host lifts the confinement, and takes over every file decision, with a
**path resolver** (:py:attr:`Patcher.pathResolver`). Upstream:
:yse-cpp:`File input and output <patcher/files.html>`.

The host's path resolver
~~~~~~~~~~~~~~~~~~~~~~~~

While a :class:`PatcherPathResolver` is installed, every file the patch
reads or writes is a :class:`PatcherFileRequest`: the name exactly as the
patch gave it (relative or absolute), a :class:`PatcherFileAccess`
(``read`` or ``write``), and the requesting object's type and ID. The
resolver answers with the absolute path to open, or ``null`` to refuse:

.. code-block:: dart

   // import 'package:path/path.dart' as p;
   patcher.pathResolver = (request) {
     final name = p.basename(request.name);
     if (request.access == PatcherFileAccess.write && !name.endsWith('.txt')) {
       return null; // refused: fails like a missing file
     }
     return p.join(projectFolder.path, name);
   };

- **The engine applies no rules of its own** while a resolver is
  installed: writes are no longer confined to the working directory, and
  the resolver is the host's policy for reads and writes alike. A patch is
  data that may come from anywhere, so map its names into a folder of your
  choosing.
- **It may be asynchronous.** The engine asks on its background file
  thread and parks the file job; the wrapper posts each request to the
  isolate through a ``NativeCallable.listener``, and the resolver's
  ``FutureOr<String?>`` is the answer.
- **Requests keep their order.** The resolver can be asked about several
  requests at once and answer them in any order; the engine does their work
  in the order the patch sent them, so two writes to one file leave the
  contents of the second.
- **Failures fail the request** the way a missing file does: a ``null``
  answer, an empty path, a path of 512 UTF-8 bytes or more, a resolver
  that throws (or whose future completes with an error), and a request
  not answered within :py:attr:`Patcher.pathResolverTimeout` (5 s by
  default, checked while the patcher renders). A throw and an over-long
  path are also written to the engine log.
- **Removing it** (``pathResolver = null``) restores the working-directory
  rules. :py:meth:`Patcher.dispose` and ``System.close()`` remove it too;
  install it again after the next init. A request made while a resolver was
  installed is never answered by the engine's own rules: one the resolver
  was not asked about yet fails, requests still queued to the
  isolate at that point are refused, and an answer that arrives after its
  request timed out or its patcher was disposed is harmlessly ignored.
  :py:meth:`Patcher.close` keeps the resolver until the requests are done.

.. include:: _generated/patcher_path_resolver.rst

.. include:: _generated/patcher_file_request.rst

.. include:: _generated/patcher_file_access.rst

OutType
-------

Outlet data-type enum returned by :py:meth:`PHandle.outputDataType`.

.. include:: _generated/out_type.rst

Registry introspection
----------------------

Read-only access to the engine's patcher object *registry* — the same
in-code documentation that drives the :doc:`patcher_objects/index` reference.
Use :class:`PatcherRegistry` to enumerate the registered object types and,
per type, read the description, category, and inlet / outlet / parameter
schema without hard-coding the catalogue.

Since libYSE 3.2 a signal object also names the ``YSE::DSP`` classes it
runs, main one first (:py:attr:`PatcherObjectType.dspClasses`, empty for
an object such as ``~dac`` that runs none). Each is a standalone
:doc:`DSP processor <dsp_processors>` a Dart program can run on its own
samples: ``~lores`` runs ``YSE::DSP::lores``, which is ``dsp.Lores``.

A creation parameter whose :py:attr:`PatcherParam.variadic` is true takes
every remaining argument: ``.pack 0 0 0`` gives all three words to
``elements``. It is always the last one, so an editor that checks typed
arguments allows any number of words from there on. Without one, words past
the last parameter are ignored.

.. include:: _generated/patcher_registry.rst

.. include:: _generated/patcher_object_type.rst

.. include:: _generated/patcher_inlet.rst

.. include:: _generated/patcher_outlet.rst

.. include:: _generated/patcher_param.rst

Object type constants
---------------------

The constants on :class:`Obj` are the string identifiers that
:py:meth:`Patcher.createObject` accepts. There is one for every type in
the engine registry, named after the upstream ``YSE::OBJ`` constant
(``D_SINE`` becomes ``dSine``), and ``Obj.all`` lists them. Pass the
constant or pass the raw string literal — they are interchangeable.

The class is generated by ``tool/gen_obj_constants.dart`` from the
registry of the bound ``libyse`` and upstream ``pObjectList.hpp``; rerun
it after an engine update (``--check`` reports a stale file).

Every constant on this class is the literal string the engine
recognises, e.g. ``Obj.dSine == '~sine'``. The ``~`` / ``.`` prefix
convention is the same as upstream: ``~`` marks audio-rate (DSP)
objects, ``.`` marks control-rate (event) objects.

Refer to :doc:`patcher_objects/index` for the full per-object documentation
(inlets, outlets, parameters, ranges).

.. include:: _generated/obj.rst
