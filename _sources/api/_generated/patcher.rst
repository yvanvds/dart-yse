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

   bool get isMounted

Whether a [Sound] made with [Sound.fromPatcher] still owns this
patcher.

It stays true for a moment after [Sound.dispose]: the engine releases
the sound later, on its own background thread, and only while it keeps
running (audio playing, `System.update()` called as usual).

You do not have to wait for it: [dispose] right after [Sound.dispose]
is safe. The difference is where the patch is freed. While this is
true, [dispose] only detaches the patch and the engine frees it later
on that background thread; once it is false, [dispose] frees it, with
everything its objects hold, before it returns. A host that polls this
should bound the wait.

False for a patcher no sound ever played and after [dispose]. An insert
made with `DspObject.patcherInsert` does not count.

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
the audio thread: a `.s` fired while the patch renders is queued
instead (see below). Because it can run off the control thread, the
bridge is a `NativeCallable.listener`: each call is posted to this
isolate and delivered from its event loop, so listeners never run
inside an engine callback and may call back into the patcher freely.
Even a message from a `pass*` on this isolate is therefore delivered
**asynchronously**, after the call returns. Each message's native
strings are copied and released exactly once, including messages
still in flight when the stream is torn down.

## Messages sent while the patch renders

Some messages start on the audio thread: the file outlet of a `.coll`
whose `read` has finished, or a `.s` driven by a signal object. The
engine queues these and calls the callback from its background thread
shortly after the block, in the order they were sent.

The queue holds 256 messages per patcher. A message that does not fit
is dropped, as is a list of 256 bytes or longer and a message to a
name of 64 bytes or longer (a `.s` already refuses such a name when it
is set). The engine logs how many were lost (see `Log.messages`).

The bus carries less: from a rendering patch, a `.s` publishes only
int and float values there, so listen here for bangs and lists.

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

## Order and limits

The resolver may be asked about several requests at once and answer
them in any order: the engine does their work, and delivers their
results, in the order the patch sent them. Two writes to one file
leave the contents of the second. A slow answer therefore holds up the
patcher's later requests.

With or without a resolver, a patcher has room for four file requests
at a time, and a finished one keeps its place until the patcher
renders. When all four are taken, messages to `~buffer`,
`~polybuffer`, `~waveform`, `~sfplay`, `~sflist` and `~playlist` wait
their turn, up to 64 per object. Requests from any other object are
dropped, as are messages past those 64; the engine logs the loss and
counts it in [fileRequestsDropped].

With a resolver installed the engine applies **no rules of its own**:
the write confinement to the working directory is lifted, and the
resolver is the host's policy for reads and writes alike. A patch is
data that may come from anywhere, so map its names into a folder of
your choosing rather than passing them through unchecked.

Setting `null` removes the resolver: relative names resolve against
the working directory again and writes are confined to it. That holds
for new requests only: one made while a resolver was installed is never
answered by the engine's own rules, so if the resolver goes before it
was asked, the request fails. Replacing one resolver with another needs
no engine call. Either way, a request already handed to the old
resolver is still answered by it.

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
install it again after the next init. Both lose the requests still
waiting for an answer; [close] lets them finish first. An answer that arrives after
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

.. code-block:: dart

   int get fileRequestsInFlight

How many of this patcher's file requests are not finished yet: queued
for the engine's file thread, running on it, waiting for
[pathResolver] to answer, or waiting for an earlier request.

[close] waits for this to reach 0 before it disposes the patcher. A
host that waits by itself keeps the [pathResolver] installed and the
isolate's event loop running meanwhile, and bounds the wait: an
unanswered request counts until its timeout, which is only checked
while the patcher renders.

**0 does not mean there is room for another request.** A finished
request is no longer counted, but keeps its place among the patcher's
four until a render delivers its result. Messages waiting inside a
`~buffer` or another sampling object for a free place (see
[pathResolver]) are not counted either. To find out whether a request
was lost, compare [fileRequestsDropped] before and after.

Also 0 before the engine is initialised, for a patch without objects
that use files, and after [dispose].

.. code-block:: dart

   int get fileRequestsDropped

How many of this patcher's file requests were lost since it was
created.

A request is lost when the patcher's four places are taken and its
object does not wait for one, when an object that does wait already
holds 64 messages, when its path is empty or too long, or when its
data is too large. Each loss is also written to the engine log (see
`Log.messages`). A request that ran and failed, such as a read of a
missing file or one [pathResolver] refused, is not counted.

The count only grows, so compare it with an earlier reading to notice
a new loss. 0 before the engine is initialised, for a patch without
objects that use files, and after [dispose].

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

   PatcherConnectResult connect(PHandle from, {required int outlet, required PHandle to, required int inlet})

Connect [from]'s [outlet] to [to]'s [inlet].

Either end may be a subpatcher ([Obj.patcher] object): the pin number
is resolved to the boundary object inside it that claims that index,
and the connection is recorded straight to that boundary object (so
walking the graph or [dumpJson] reports the boundary object's ID).
Connecting to a pin no boundary object claims is refused.

Several signal cords into one inlet are summed (since libYSE 3.2; up
to 3.1 the second one was refused), and a signal inlet with no cord
reads the object's last number or argument.

Returns [PatcherConnectResult.ok] when the cord is drawn. A refused
cord is not an exception: the result says why, the engine logs the
reason (see `Log.messages`) and the graph is left unchanged. Among the
refusals are a duplicate cord, a cord that crosses a `~poly` or `~pfft`
boundary, a link outlet ([PHandle.isLinkOutput]) into an inlet that
takes no link, and, since libYSE 3.2, a signal cord that would close a
signal loop (the log line names the objects in it). Such a loop would
never render; feed a signal back through `~tapin` / `~tapout` instead.
[parseJson] drops a saved cord for the same reasons and counts it.

.. code-block:: dart

   void disconnect(PHandle from, {required int outlet, required PHandle to, required int inlet})

Remove the connection from [from]'s [outlet] to [to]'s [inlet].

A subpatcher end resolves through its boundary objects as in
[connect].

.. code-block:: dart

   String dumpJson()

Serialise the current graph to JSON.

.. code-block:: dart

   int parseJson(String content)

Load a JSON dump (as produced by [dumpJson]) into this patcher.

Loading **adds to** the current graph: objects already in the patcher
are kept and the loaded ones are created next to them. Call [clear]
first to replace the patch.

Returns how many saved cords did not come back, 0 when the patch
loaded whole. A cord is dropped when [connect] would refuse it (it
closes a signal loop, crosses a `~poly` or `~pfft` boundary, names a
pin the object no longer has, ...) or when the object at one end could
not be created. The load still succeeds without it. The engine logs why
(see `Log.messages`).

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

   Future<void> close({Duration timeout = const Duration(seconds: 5)})

Let the patch's file requests finish, then [dispose] the patcher.

Use it instead of [dispose] when the patch may just have been told to
write a file: a `write` sent right before `await patcher.close()` lands
where the [pathResolver] puts it, also when the resolver is
asynchronous. The patcher stays fully alive while this waits for
[fileRequestsInFlight] to reach 0, and the resolver keeps answering on
the isolate's event loop. It need not be playing: a [Sound] made from
it can be disposed first. With nothing in flight, the patcher is
disposed before this returns.

The wait lasts at most [timeout], which is separate from
[pathResolverTimeout]. Requests still unfinished then are handled as
[dispose] describes, and the engine log says how many there were (see
`Log.messages`).

Messages waiting inside a `~buffer` or another sampling object for a
free place (see [pathResolver]) are not waited for, and are lost.

Calling it again returns the same future and keeps the first
[timeout]. [dispose] ends the wait early; on a disposed patcher this
does nothing. To close several patchers, or all of them before
`System.close()`, wait for them together:

.. code-block:: dart

   await Future.wait([for (final p in patchers) p.close()]);

.. code-block:: dart

   void dispose()

Destroy the underlying native patcher and detach the finalizer.

Also clears the send callback, closes [messages] and removes the
[pathResolver].

**File requests still waiting for the [pathResolver] are refused**,
whether it was not asked yet or has not answered yet: a `write` sent
just before this is never written, and nothing reports it. Use [close]
to let them finish.

