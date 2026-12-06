Patcher
=======

.. code-block:: dart

   class Patcher implements Finalizable

Modular DSP/event graph (Max/MSP-style patcher).

Build a graph programmatically with [createObject] + [connect], or
load one from a JSON dump via [parseJson]. Drive it directly with
[passBang] / [passInt] / [passFloat] / [passString] into named
`.r` (`Obj.gReceive`) objects, listen to what it sends back out on
[messages], or hand it to a [Sound] via [Sound.fromPatcher] to use it
as an audio source.

Constructors
------------

.. code-block:: dart

   factory Patcher({int mainOutputs = 2, String? name})

Construct a patcher with [mainOutputs] audio output channels.

Pass [name] to name the patcher from the start (see [name] for the
rules); `null` or `''` keeps the auto-generated `patcher_<N>` name.

Throws [YseException] if the engine rejects the configuration (e.g. a
negative [mainOutputs], or a [name] longer than [maxNameLength]).

Static accessors
----------------

.. code-block:: dart

   static const int maxNameLength

The longest [name] the engine accepts, in characters.

.. code-block:: dart

   static const Duration defaultPathResolverTimeout

The [pathResolverTimeout] a patcher starts with: 5 seconds, the
engine's default.

Properties
----------

.. code-block:: dart

   Pointer<YsePatcher> get handle

Internal: native handle (used by `Sound.fromPatcher`).

.. code-block:: dart

   String get name

.. code-block:: dart

   set name(String? value)

The patcher's name, which scopes every bus slot inside it.

Every patcher has one: an unnamed patcher gets an auto-generated
`patcher_<N>`. A `.s` (`Obj.gSend`) object with slot `x` in a patcher
named `foo` publishes to `patcher.foo.x`, and a `.r` (`Obj.gReceive`)
with slot `x` hears a [Bus.publish] to `patcher.foo.x`. Note the
`patcher.` prefix: host code addressing a patcher slot must add it.

Setting `null` or `''` restores the auto-generated name. Renaming
re-anchors every slot under the new name. Names are **not** unique:
two patchers with the same name share their slots and stores.

The name can be set before the engine is initialised; it is applied
at init. It is saved by [dumpJson] and applied by [parseJson] unless
a name was already set.

Throws [YseException] (`invalidArgument`) for a name longer than
[maxNameLength] characters; the current name is kept.

.. code-block:: dart

   int get objects

Number of objects in the patcher.

.. code-block:: dart

   Stream<PatcherMessage> get messages

Broadcast stream of the messages this patcher sends to the host.

A message arrives here when it is sent to a name that **no `.r`
(`Obj.gReceive`) in this patcher receives**: a `.s` (`Obj.gSend`)
inside the patch, or a [passBang] / [passInt] / [passFloat] /
[passString] call with nothing listening. [PatcherMessage.address] is
that name — the `.s` argument or the `pass*` target — not the
`patcher.<name>.<slot>` bus address (a `.s` also publishes there; see
[name] and `Bus`).

The native send callback is installed when the first listener
subscribes and cleared when the last one cancels. While it is
installed, `pass*` returns `true` even for a name nothing receives
(see [passBang]). Listening before the engine is initialised is fine:
the callback takes effect at init.

## Threading

The engine calls the native callback synchronously on whichever thread
emitted the message — the control thread for a `pass*` or a
[PHandle] `send*` that drives a `.s`, but an **engine worker thread**
for a timer-driven one (a millisecond `.metro` feeding a `.s`). Never
the audio thread. Because it can run off the control thread, the
bridge is a `NativeCallable.listener`: each call is posted to this
isolate and delivered from its event loop, so listeners never run
inside an engine callback and may call back into the patcher freely.
Even a message from a `pass*` on this isolate is therefore delivered
**asynchronously**, after the call returns. Each message's native
strings are copied and released exactly once, including messages
still in flight when the stream is torn down.

## Lifecycle

[dispose] and `System.close()` clear the callback and close the stream
(listeners get `onDone`). After `System.close()`, read [messages]
again for a fresh stream. Reading it on a disposed patcher throws
[StateError].

.. code-block:: dart

   PatcherPathResolver? get pathResolver

.. code-block:: dart

   set pathResolver(PatcherPathResolver? resolver)

The host's resolver for every file this patch reads or writes, or
`null` (the default) for the engine's own rules.

While a resolver is installed, every file access the patch triggers
asks it first: the `read` / `write` messages of `.coll`, `.textfile`,
`.qlist`, `.mtr`, `.seq`, `~seq`, `.dict.serialize`,
`.dict.deserialize` and `~capture`, the sound files `~buffer` reads
and writes (its file argument included), the files `~sfinfo` reports
on, those `~sfplay`, `~sflist` and `~playlist` stream, those
`~sfrecord` records into, and the files `~sfizz` reads. Relative and
absolute names alike, so the host decides where every file lives.

The resolver gets a [PatcherFileRequest] and answers with the path to
open, or `null` to refuse. The engine opens exactly the path it is
given, so answer with an **absolute** path. A refusal, an empty path,
a path of 512 UTF-8 bytes or more, and a resolver that throws (or
whose future completes with an error) all fail the request the way a
missing file does; a throw, an error and an over-long path are also
written to the engine log (see `Log.messages`). A request not
answered within [pathResolverTimeout] fails the same way; the timeout
is checked while the patcher renders.

With a resolver installed the engine applies **no rules of its own**:
the write confinement to the working directory is lifted, and the
resolver is the host's policy for reads and writes alike. A patch is
data that may come from anywhere, so map its names into a folder of
your choosing rather than passing them through unchecked.

Setting `null` removes the resolver: relative names resolve against
the working directory again and writes are confined to it. Replacing
one resolver with another needs no engine call; requests already
handed to the old one are still answered by it.

## Threading

The engine asks on its background file thread and parks the file job
rather than blocking it. The wrapper posts each request to this
isolate through a `NativeCallable.listener`, so the resolver runs on
the isolate's event loop, never inside an engine callback, and may be
asynchronous. Each request's native strings are copied and released
exactly once, including requests still queued to this isolate when
the resolver is removed: those are refused.

## Lifecycle

The resolver can be installed before the engine is initialised; it
takes effect at init. [dispose] and `System.close()` remove it, so
install it again after the next init. An answer that arrives after
the request timed out, or after the patcher was disposed, is
harmlessly refused by the engine. Throws [StateError] on a disposed
patcher and [YseException] if the engine could not install it (the
previous resolver is then kept).

.. code-block:: dart

   Duration get pathResolverTimeout

.. code-block:: dart

   set pathResolverTimeout(Duration timeout)

How long the engine waits for [pathResolver] to answer a request
before it fails it. Defaults to [defaultPathResolverTimeout].

Whole milliseconds, at least one. Setting it while a resolver is
installed re-installs it with the new timeout. Throws [ArgumentError]
for a timeout under 1 ms or over 2^32 - 1 ms.

Methods
-------

.. code-block:: dart

   PHandle createObject(String type, {String args = ''})

Add an object of [type] to the patcher (see [Obj] for constants).

[args] is the creation argument string (object-specific format).
The returned [PHandle] is owned by the patcher — release with
[deleteObject], never directly.

.. code-block:: dart

   void deleteObject(PHandle obj)

Remove [obj] from the patcher.

Deleting a subpatcher (an [Obj.patcher] object) also deletes
everything inside it, transitively — nested subpatchers and their
contents included. Any [PHandle] you still hold that pointed inside
the deleted group is **dangling** afterwards: do not use it.

.. code-block:: dart

   void clear()

Remove every object from the patcher.

.. code-block:: dart

   void setContainer(PHandle obj, PHandle? container)

Put [obj] inside the subpatcher [container], or move it back to the
top level when [container] is `null`.

A subpatcher is an object of type [Obj.patcher]. It is not a separate
[Patcher]: create its contents with [createObject] on this patcher,
then move them inside with this call. Its pins are the boundary
objects among its direct contents — `.inlet` / `~inlet`
([Obj.gInlet] / [Obj.dInlet]) and `.outlet` / `~outlet`
([Obj.gOutlet] / [Obj.dOutlet]), whose one creation argument is the
pin index. Message and signal boundaries share one index space per
side. Subpatchers nest.

Containment is addressing, not storage: nested objects stay in this
patcher's one flat graph, so nesting costs the audio thread nothing.
Moving an object changes no connection, so place objects before you
[connect] to the subpatcher's pins.

Throws [ArgumentError] when [obj] or [container] belongs to another
patcher. Throws [YseException] when the engine refuses the move —
[container] is not an [Obj.patcher] object, or the move would put a
subpatcher inside itself or one of its own descendants. A refused
move changes nothing.

.. code-block:: dart

   void connect(PHandle from, {required int outlet, required PHandle to, required int inlet})

Connect [from]'s [outlet] to [to]'s [inlet].

Either end may be a subpatcher ([Obj.patcher] object): the pin number
is resolved to the boundary object inside it that claims that index,
and the connection is recorded straight to that boundary object (so
walking the graph or [dumpJson] reports the boundary object's ID).
Connecting to a pin no boundary object claims is refused.

Several signal cords into one inlet are summed (since libYSE 3.2; up
to 3.1 the second one was refused), and a signal inlet with no cord
reads the object's last number or argument.

A refused cord is not an exception: the engine logs the reason (see
`Log.messages`) and leaves the graph unchanged, so check
[PHandle.connectionCount] when it matters. Among the refusals are a
duplicate cord, a cord that crosses a `~poly` or `~pfft` boundary,
and, since libYSE 3.2, a signal cord that would close a signal loop
(the log line names the objects in it). Such a loop would never
render; feed a signal back through `~tapin` / `~tapout` instead. A
saved patch with a signal loop loses the cord that closes it, with the
same log line, when [parseJson] loads it.

.. code-block:: dart

   void disconnect(PHandle from, {required int outlet, required PHandle to, required int inlet})

Remove the connection from [from]'s [outlet] to [to]'s [inlet].

A subpatcher end resolves through its boundary objects as in
[connect].

.. code-block:: dart

   String dumpJson()

Serialise the current graph to JSON.

.. code-block:: dart

   void parseJson(String content)

Load a JSON dump (as produced by [dumpJson]) into this patcher.

Loading **adds to** the current graph: objects already in the patcher
are kept and the loaded ones are created next to them. Call [clear]
first to replace the patch.

Throws [YseException] if [content] is malformed JSON or not a patch.
A failed load is rolled back: the patcher is left exactly as it was.

.. code-block:: dart

   PHandle getHandleAt(int index)

Object at position [index] in the list (0-indexed).

.. code-block:: dart

   PHandle getHandleById(int id)

Object whose ID is [id].

.. code-block:: dart

   bool passBang(String to)

Send a bang to the named `.r` receive object.

Returns `true` when a `.r` named [to] took it. While [messages] has a
listener, a name nothing receives is handed to [messages] instead and
this **also returns `true`**; it returns `false` only when neither
takes it. The same holds for [passInt], [passFloat] and [passString].

.. code-block:: dart

   bool passInt(int value, String to)

Send an integer to a named receiver. See [passBang] for the result.

.. code-block:: dart

   bool passFloat(double value, String to)

Send a float to a named receiver. See [passBang] for the result.

.. code-block:: dart

   bool passString(String value, String to)

Send a string to a named receiver. See [passBang] for the result.

.. code-block:: dart

   void dispose()

Destroy the underlying native patcher and detach the finalizer.

Also clears the send callback, closes [messages] and removes the
[pathResolver].

