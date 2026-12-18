import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'enums.dart';
import 'ffi_helpers.dart';
import 'library.dart';

/// Engine logging facility.
///
/// Two ways to consume log output:
///   1. Default file sink — controlled via [logfile] and [level].
///   2. The [messages] broadcast stream — install once and listen
///      from any Dart code. Replaces the file sink for the duration
///      of the subscription.
///
/// The log file is opened by the first message written to it, never while
/// [messages] is subscribed, and `System.instance.close()` closes it (since
/// libYSE 3.3). A message bound for the file after that opens it again,
/// appending. To never write a file, subscribe to [messages] before
/// `System.instance.init()` and stay subscribed, or set [logfile] to the
/// empty string.
///
/// The engine itself logs between `System.instance.init()` and
/// `System.instance.close()`.
class Log {
  final YseBindings _b;
  final Pointer<YseLog> _handle;

  Log._(this._b, this._handle);

  /// Borrowed singleton accessor.
  static Log get instance {
    final b = bindings;
    return Log._(b, b.log_get());
  }

  /// Send an application-level message to the YSE log. Emitted at
  /// error-level so it survives filters set above [LogLevel.debug].
  ///
  /// The engine writes [message] as one line, escaped as described on
  /// [messages]: a newline in it arrives as the two characters `\n`, not
  /// as a second log line.
  void sendMessage(String message) => using((arena) {
    final cstr = message.toNativeUtf8(allocator: arena);
    _b.log_send_message(_handle, cstr.cast());
  });

  /// Current log-level filter. Messages above the chosen level are dropped.
  LogLevel get level {
    final raw = _b.log_get_level(_handle);
    return LogLevel.values.firstWhere(
      (e) => e.native == raw,
      orElse: () => LogLevel.none,
    );
  }

  set level(LogLevel value) => _b.log_set_level(_handle, value.native);

  /// Path of the default log file. Defaults to `YSElog.txt`, relative to
  /// the process working directory; an application should set an absolute
  /// path, or the file lands wherever it was launched from.
  ///
  /// Setting it closes the current file if it is open. The new file is
  /// opened, in append mode, by the first message written to it, so a path
  /// that is set but never logged to creates no file. The empty string
  /// switches the file sink off: messages then reach only [messages].
  ///
  /// While [messages] is subscribed the file is neither opened nor written;
  /// a path set meanwhile applies once the last subscription is cancelled.
  /// `System.instance.close()` closes the file, so its folder can be deleted
  /// afterwards, also on Windows.
  String get logfile =>
      fetchString((buf, cap) => _b.log_get_logfile(_handle, buf, cap));
  set logfile(String path) => using((arena) {
    final cstr = path.toNativeUtf8(allocator: arena);
    _b.log_set_logfile(_handle, cstr.cast());
  });

  static StreamController<String>? _controller;
  static _LogBridge? _bridge;

  /// Broadcast stream of log messages from the engine.
  ///
  /// Subscribing replaces the default file sink with an in-process
  /// callback that forwards every message into the stream. The first
  /// subscription installs the bridge; subsequent subscribers share
  /// the same stream.
  ///
  /// Every message is a single line of valid UTF-8 (since libYSE 3.2), so
  /// text from outside the engine, such as a file name or a patch string,
  /// cannot forge extra log lines or display as something it is not:
  ///
  /// - C0 control characters and DEL arrive as visible backslash escapes:
  ///   `\n`, `\r` and `\t` by name, the rest as `\xHH`.
  /// - Bytes that are not well-formed UTF-8 arrive as `\xHH`, one per byte.
  /// - C1 controls (U+0080 to U+009F), the line and paragraph separators
  ///   U+2028 / U+2029 and the bidirectional controls arrive as
  ///   `\u{XXXX}`.
  /// - All other text, including non-ASCII such as an accented file name,
  ///   arrives unchanged. Backslashes are not doubled, so the escapes are a
  ///   display safeguard, not a reversible encoding.
  ///
  /// Messages are not escaped for any markup language: a UI that renders
  /// them as HTML or rich text must escape them itself. The [logfile] sink
  /// gets the same escaped lines. Up to libYSE 3.1 a message was passed on
  /// as raw bytes and could span several lines.
  ///
  /// Cancel the last subscription to release the callback. Callbacks
  /// run on whichever thread emitted the log message —
  /// `NativeCallable.listener` posts them back to this isolate via a
  /// port, so Dart code only ever sees them serialised in the isolate's
  /// event queue. Messages still queued when the last subscription is
  /// cancelled are not delivered, but their native strings are still
  /// released.
  Stream<String> get messages {
    if (_controller != null) return _controller!.stream;
    final controller = StreamController<String>.broadcast(
      onCancel: () {
        if (_controller?.hasListener ?? false) return;
        // Last listener gone — uninstall the bridge. Once
        // log_set_callback returns no engine thread is still inside the
        // callback (the engine holds the log sink's mutex across it), so
        // every call it will ever make is queued ahead of the drain
        // marker that retire() posts.
        _b.log_set_callback(_handle, nullptr, nullptr);
        _bridge?.retire();
        _bridge = null;
        _controller?.close();
        _controller = null;
      },
    );
    final bridge = _LogBridge(controller.add);
    _b.log_set_callback(_handle, bridge.nativeFunction, nullptr);
    _bridge = bridge;
    _controller = controller;
    return controller.stream;
  }
}

/// How many log messages the [Log.messages] bridge has released with
/// `yse_log_free_message` in this isolate, delivered or dropped.
/// Internal (not exported): lets the tests prove no native block leaks.
int get logMessagesFreed => _LogBridge._freed;

/// The `NativeCallable.listener` behind one installation of the log
/// callback.
///
/// The engine hands over a malloc'd copy of each line; the listener
/// decodes it and frees it with `yse_log_free_message`, exactly once.
///
/// Closing a listener drops the calls still queued on its port, which
/// would leak their strings. So [retire] does not close it: it detaches
/// the sink and posts a drain marker (a NULL message, which the engine
/// never sends) through the same port. Port messages arrive in order, so
/// when the marker arrives every earlier call has been freed, and only
/// then is the callable closed. Same scheme as the patcher send bridge
/// (#62).
class _LogBridge {
  static int _freed = 0;

  void Function(String)? _sink;
  late final NativeCallable<YseLogCallbackFunction> _callable;

  _LogBridge(this._sink) {
    _callable = NativeCallable<YseLogCallbackFunction>.listener(_onCall);
  }

  Pointer<NativeFunction<YseLogCallbackFunction>> get nativeFunction =>
      _callable.nativeFunction;

  void _onCall(Pointer<Char> msg, Pointer<Void> _) {
    if (msg.address == 0) {
      _callable.close(); // drain marker: nothing is queued behind it
      return;
    }
    final String text;
    try {
      text = msg.cast<Utf8>().toDartString();
    } finally {
      bindings.log_free_message(msg);
      _freed++;
    }
    _sink?.call(text);
  }

  /// Stop delivering and close the callable once its queue has drained.
  /// Call only after the engine can no longer invoke it.
  void retire() {
    _sink = null;
    _callable.nativeFunction.asFunction<DartYseLogCallbackFunction>()(
      nullptr,
      nullptr,
    );
  }
}
