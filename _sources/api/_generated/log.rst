Log
===

.. code-block:: dart

   class Log

Engine logging facility.

Two ways to consume log output:
  1. Default file sink — controlled via [logfile] and [level].
  2. The [messages] broadcast stream — install once and listen
     from any Dart code. Replaces the file sink for the duration
     of the subscription.

The log file is opened by the first message written to it, never while
[messages] is subscribed, and `System.instance.close()` closes it (since
libYSE 3.3). A message bound for the file after that opens it again,
appending. To never write a file, subscribe to [messages] before
`System.instance.init()` and stay subscribed, or set [logfile] to the
empty string.

The engine itself logs between `System.instance.init()` and
`System.instance.close()`.

Static accessors
----------------

.. code-block:: dart

   static Log get instance

Borrowed singleton accessor.

Properties
----------

.. code-block:: dart

   LogLevel get level

.. code-block:: dart

   set level(LogLevel value)

Current log-level filter. Messages above the chosen level are dropped.

.. code-block:: dart

   String get logfile

.. code-block:: dart

   set logfile(String path)

Path of the default log file. Defaults to `YSElog.txt`, relative to
the process working directory; an application should set an absolute
path, or the file lands wherever it was launched from.

Setting it closes the current file if it is open. The new file is
opened, in append mode, by the first message written to it, so a path
that is set but never logged to creates no file. The empty string
switches the file sink off: messages then reach only [messages].

While [messages] is subscribed the file is neither opened nor written;
a path set meanwhile applies once the last subscription is cancelled.
`System.instance.close()` closes the file, so its folder can be deleted
afterwards, also on Windows.

.. code-block:: dart

   Stream<String> get messages

Broadcast stream of log messages from the engine.

Subscribing replaces the default file sink with an in-process
callback that forwards every message into the stream. The first
subscription installs the bridge; subsequent subscribers share
the same stream.

Every message is a single line of valid UTF-8 (since libYSE 3.2), so
text from outside the engine, such as a file name or a patch string,
cannot forge extra log lines or display as something it is not:

- C0 control characters and DEL arrive as visible backslash escapes:
  `\n`, `\r` and `\t` by name, the rest as `\xHH`.
- Bytes that are not well-formed UTF-8 arrive as `\xHH`, one per byte.
- C1 controls (U+0080 to U+009F), the line and paragraph separators
  U+2028 / U+2029 and the bidirectional controls arrive as
  `\u{XXXX}`.
- All other text, including non-ASCII such as an accented file name,
  arrives unchanged. Backslashes are not doubled, so the escapes are a
  display safeguard, not a reversible encoding.

Messages are not escaped for any markup language: a UI that renders
them as HTML or rich text must escape them itself. The [logfile] sink
gets the same escaped lines. Up to libYSE 3.1 a message was passed on
as raw bytes and could span several lines.

Cancel the last subscription to release the callback. Callbacks
run on whichever thread emitted the log message —
`NativeCallable.listener` posts them back to this isolate via a
port, so Dart code only ever sees them serialised in the isolate's
event queue. Messages still queued when the last subscription is
cancelled are not delivered, but their native strings are still
released.

Methods
-------

.. code-block:: dart

   void sendMessage(String message)

Send an application-level message to the YSE log. Emitted at
error-level so it survives filters set above [LogLevel.debug].

The engine writes [message] as one line, escaped as described on
[messages]: a newline in it arrives as the two characters `\n`, not
as a second log line.

