import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart'
    show
        PitchQuality,
        PlaylistSetting,
        RecorderDither,
        RecorderFileType,
        RecorderQuantize,
        RecorderSampleType;
import 'exception.dart';
import 'ffi_helpers.dart' show fetchString;
import 'library.dart';
import 'synth.dart' show SfzInstrument;

part 'dsp_streaming.g.dart';

// The processors that stream sound files from disk, record to disk and play
// an SFZ instrument (yse_dsp_streaming.h, #124): the engines of a patch's
// ~sfplay, ~sflist, ~playlist, ~sfrecord and ~sfizz. The plain accessors
// come from dsp_streaming.g.dart (tool/gen_dsp_processors.dart); this file
// holds the constructors, the cue table handle, the file tasks and the
// calls over several channels.
//
// Two sides. Each class has a CONTROL side (opening files, allocating) and
// an AUDIO side (the transport, the settings, process and the getters of
// what the last block did), which the engine lets run on two threads at
// once. A Dart processor stays on its isolate, so both run there, on one
// thread, which the engine allows.
//
// File tasks. The control calls that open a file do not run on the calling
// thread: they take one of the processor's four task slots and the
// engine's background file thread makes the call. Each such call returns a
// Future that completes when the task reports DONE and fails with a
// YseException when it reports FAILED. A periodic timer polls the
// processor's outstanding tasks while there are any, so every slot a
// tracked task takes is drained (a finished task holds its slot until it
// is polled once), and stops when they are all reported. The timer also
// keeps the processor reachable while it has tasks out. `detach: true`
// submits a task nobody waits for: its slot frees itself and only
// `failedTasks` counts a failure.

/// How often outstanding file tasks are polled.
const _pollInterval = Duration(milliseconds: 2);

/// The file tasks of a streaming processor: submitting, polling and
/// draining them.
base mixin _FileTasks on DspProcessor {
  final _tasks = <int, (Completer<int>, String)>{};
  Timer? _poller;

  /// The tasks of this processor waiting for the background file thread or
  /// running there, detached ones included. Never waits.
  int get pendingTasks => bindings.dsp_file_task_pending(handle);

  /// The task calls refused because every task slot was taken. Never
  /// waits.
  int get droppedTasks => bindings.dsp_file_task_dropped(handle);

  /// The tasks that finished failed, detached ones included. Never waits.
  int get failedTasks => bindings.dsp_file_task_failed(handle);

  /// Submits a task: [call] makes the native call with the task id's
  /// address (null when [detach]) and an arena for its arguments. Throws
  /// [YseException] when the engine refuses the call (every slot taken, an
  /// argument it cannot take). [what] names the call in a failure.
  Future<int> _submit(
    String what,
    bool detach,
    YseStatus Function(Pointer<UnsignedInt> task, Arena arena) call,
  ) {
    final id = using((arena) {
      final task = detach ? nullptr : arena<UnsignedInt>();
      checkStatus(call(task, arena), bindings);
      return detach ? 0 : task.value;
    });
    if (detach) return Future.value(0);
    final completer = Completer<int>();
    _tasks[id] = (completer, what);
    _poller ??= Timer.periodic(_pollInterval, (_) => _poll());
    return completer.future;
  }

  /// Takes the result of every task that has finished.
  void _poll() {
    if (isDisposed) return;
    final h = handle;
    using((arena) {
      final value = arena<Int>();
      for (final id in _tasks.keys.toList()) {
        final state = bindings.dsp_file_task_poll(h, id, value);
        if (state == YseDspFileTaskState.YSE_DSP_FILE_TASK_PENDING) continue;
        final (completer, what) = _tasks.remove(id)!;
        switch (state) {
          case YseDspFileTaskState.YSE_DSP_FILE_TASK_DONE:
            completer.complete(value.value);
          case YseDspFileTaskState.YSE_DSP_FILE_TASK_FAILED:
            completer.completeError(YseException('$what failed'));
          default:
            completer.completeError(
              YseException('$what: the engine lost track of the task'),
            );
        }
      }
    });
    if (_tasks.isEmpty) {
      _poller?.cancel();
      _poller = null;
    }
  }

  /// Frees the native processor. Idempotent.
  ///
  /// The engine waits for the task that runs, if one does, and fails the
  /// ones that wait without running them. A task that reported before
  /// completes as it reported; the Future of every other task fails with a
  /// [YseException].
  @override
  void dispose() {
    if (isDisposed) return;
    _poll();
    _poller?.cancel();
    _poller = null;
    final orphans = [..._tasks.values];
    _tasks.clear();
    super.dispose();
    for (final (completer, what) in orphans) {
      completer.completeError(
        YseException('$what: the processor was disposed before it finished'),
      );
    }
  }
}

/// The calls over a list of channels, with the native table of block
/// addresses allocated once.
base mixin _Channels on DspProcessor {
  final _table = DspBlockTable();

  int _span(int? length, List<DspBlock?> blocks, DspBlock? extra) =>
      checkUnsigned(
        length ?? DspBlockTable.shortest([...blocks, extra], 0),
        'length',
      );

  int _processChannels(
    List<DspBlock?> blocks,
    String name,
    int length,
    int Function(Pointer<Pointer<Float>> table, int count) call,
  ) {
    final written = call(_table.fill(blocks, length, name), blocks.length);
    // The table holds raw addresses: keep the blocks reachable until the
    // native call has returned.
    keepAlive(blocks);
    return written;
  }
}

/// A native copy of [values] for the length of [body].
T _withInts<T>(List<int> values, T Function(Pointer<Int> p) body) =>
    using((arena) {
      final p = arena<Int>(values.isEmpty ? 1 : values.length);
      for (var i = 0; i < values.length; i++) {
        p[i] = values[i];
      }
      return body(p);
    });

/// [text] as a native string in [arena], or null for null or empty.
Pointer<Char> _optional(String? text, Arena arena) =>
    text == null || text.isEmpty
    ? nullptr
    : text.toNativeUtf8(allocator: arena).cast();

Pointer<Char> _native(String text, Arena arena) =>
    text.toNativeUtf8(allocator: arena).cast();

// ─── cue tables ─────────────────────────────────────────────────────────

/// One cue of a [FileStreamCues] table: a span of a file, by number.
final class StreamCue {
  StreamCue._(YseDspStreamCue c, this.file)
    : number = c.number,
      startMs = c.start_ms,
      endMs = c.end_ms,
      speed = c.speed,
      startFrame = c.start_frame,
      endFrame = c.end_frame,
      reverse = c.reverse != 0;

  /// The cue's number, from 2 ([FileStreamCues.firstCue]).
  final int number;

  /// The file the cue plays.
  final String file;

  /// Where the span starts, in ms into the file.
  final double startMs;

  /// Where it ends, in ms into the file; 0 or below is the end of the file.
  final double endMs;

  /// The speed the cue plays at.
  final double speed;

  /// The span's first frame, in the file's own frames.
  final int startFrame;

  /// The frame the span ends before, in the file's own frames.
  final int endFrame;

  /// Whether the cue is buffered from its end, for playing backward.
  final bool reverse;

  @override
  String toString() =>
      'StreamCue($number, $file, $startMs .. $endMs ms, speed $speed'
      '${reverse ? ', reverse' : ''})';
}

/// A table of cues a [FileStreamPlayer] plays: numbered spans of sound
/// files. The table behind a patch's `~sflist`.
///
/// **A handle is a share, not the table.** As a [SampleBuffer] is, a table
/// is reference counted: it lives while a handle or a player holds it.
/// [FileStreamCues.named], [find], [share] and
/// [FileStreamPlayer.cueList] each return a new handle, and [dispose] (or
/// the garbage collector, for a handle never disposed) drops exactly that
/// one share. While anybody holds a table, every [FileStreamCues.named] of
/// its name gives the same table, so a player and the host can share one.
///
/// The edits ([open], [preload], [remove], [close], [clear]) lock the
/// table; [open] and [preload] read the file's header on the calling
/// thread. A player follows an edit at its next [FileStreamPlayer.sync]
/// ([FileStreamPlayer.stale] says when one is due). Paths are taken as
/// given, relative to the working directory: they are not routed through
/// the patcher's path resolver.
///
/// Mirrors the engine's `YSE::DSP::fileStreamCues`.
final class FileStreamCues implements Finalizable {
  FileStreamCues._(Pointer<YseDspFileStreamCues> handle) : _handle = handle {
    _finalizer.attach(this, handle.cast(), detach: this);
  }

  static final _finalizer = NativeFinalizer(
    bindings.addresses.dsp_file_stream_cues_destroy.cast(),
  );

  /// The first cue number a table holds; cue 1 is a player's open file.
  static const firstCue = YSE_DSP_STREAM_FIRST_CUE;

  /// The last cue number a table holds.
  static const lastCue = YSE_DSP_STREAM_LAST_CUE;

  /// A new, unnamed table of no cues, only seen by the players it is given
  /// to.
  factory FileStreamCues() => FileStreamCues._(
    _checked(
      bindings.dsp_file_stream_cues_acquire(nullptr),
      'yse_dsp_file_stream_cues_acquire',
    ),
  );

  /// The table called [name], made when nobody holds it.
  factory FileStreamCues.named(String name) => using(
    (arena) => FileStreamCues._(
      _checked(
        bindings.dsp_file_stream_cues_acquire(_native(name, arena)),
        'yse_dsp_file_stream_cues_acquire',
      ),
    ),
  );

  /// A new handle on the table called [name], or null when nobody holds
  /// it. Never makes one.
  static FileStreamCues? find(String name) => using((arena) {
    final h = bindings.dsp_file_stream_cues_find(_native(name, arena));
    return h.address == 0 ? null : FileStreamCues._(h);
  });

  static Pointer<YseDspFileStreamCues> _checked(
    Pointer<YseDspFileStreamCues> handle,
    String constructor,
  ) {
    if (handle.address != 0) return handle;
    final b = bindings;
    final cstr = b.last_error();
    final detail = cstr.address == 0
        ? '$constructor returned null'
        : cstr.cast<Utf8>().toDartString();
    b.clear_last_error();
    throw YseException(detail);
  }

  Pointer<YseDspFileStreamCues> _handle;

  /// Internal: the native handle. Throws [StateError] after [dispose].
  Pointer<YseDspFileStreamCues> get handle {
    final h = _handle;
    if (h.address == 0) {
      throw StateError('FileStreamCues was used after dispose()');
    }
    return h;
  }

  /// Whether [dispose] has run.
  bool get isDisposed => _handle.address == 0;

  /// Drops this handle's share of the table. Idempotent. The table lives
  /// on while another handle or a player holds it.
  void dispose() {
    final h = _handle;
    if (h.address == 0) return;
    _finalizer.detach(this);
    _handle = nullptr;
    bindings.dsp_file_stream_cues_destroy(h);
  }

  /// Another handle on the same table, one more share of it, to dispose on
  /// its own.
  FileStreamCues share() => FileStreamCues._(
    _checked(
      bindings.dsp_file_stream_cues_share(handle),
      'yse_dsp_file_stream_cues_share',
    ),
  );

  /// Whether [other] is a handle on the same table.
  bool isSameTable(FileStreamCues other) =>
      bindings.dsp_file_stream_cues_same(handle, other.handle) != 0;

  /// The table's name; empty for an unnamed one.
  String get name => fetchString(
    (buf, cap) => bindings.dsp_file_stream_cues_get_name(handle, buf, cap),
  );

  /// Makes [file] the open file, the one [preload] uses when it names none.
  /// Reads the file's header on the calling thread. Throws [YseException],
  /// changing nothing, when it cannot be opened.
  void open(String file) {
    final h = handle;
    using(
      (arena) => checkStatus(
        bindings.dsp_file_stream_cues_open(h, _native(file, arena)),
        bindings,
      ),
    );
  }

  /// The open file; empty without one.
  String get file => fetchString(
    (buf, cap) => bindings.dsp_file_stream_cues_get_file(handle, buf, cap),
  );

  /// Defines cue [number] ([firstCue] .. [lastCue]) as [file] (by default
  /// the open file) from [startMs] to [endMs] (0 or below, the default:
  /// the end of the file) at [speed], replacing a cue of that number. With
  /// [normalized] the span is in fractions of the file (0 to 1); with
  /// [reverse] the cue is buffered from its end, for playing backward.
  /// Reads the file's header on the calling thread. Throws [YseException],
  /// changing nothing, for a number out of range, a speed that is not a
  /// number above 0, a file that cannot be opened or a span that holds
  /// nothing.
  void preload(
    int number, {
    String? file,
    double startMs = 0,
    double endMs = 0,
    double speed = 1,
    bool normalized = false,
    bool reverse = false,
  }) {
    final h = handle;
    using(
      (arena) => checkStatus(
        bindings.dsp_file_stream_cues_preload(
          h,
          number,
          _optional(file, arena),
          startMs,
          endMs,
          speed,
          normalized ? 1 : 0,
          reverse ? 1 : 0,
        ),
        bindings,
      ),
    );
  }

  /// Removes cue [number]. False when there was none.
  bool remove(int number) =>
      bindings.dsp_file_stream_cues_remove(handle, number) != 0;

  /// Removes every cue of [file] and forgets it as the open file. Returns
  /// the number of cues removed.
  int close(String file) {
    final h = handle;
    return using(
      (arena) => bindings.dsp_file_stream_cues_close(h, _native(file, arena)),
    );
  }

  /// Removes every cue. Returns the number removed.
  int clear() => bindings.dsp_file_stream_cues_clear(handle);

  /// The cues, by number.
  List<StreamCue> get cues {
    final h = handle;
    final size = bindings.dsp_file_stream_cues_get_cues(h, nullptr, 0);
    if (size == 0) return const [];
    return using((arena) {
      final out = arena<YseDspStreamCue>(size);
      final n = bindings.dsp_file_stream_cues_get_cues(h, out, size);
      return [
        for (var i = 0; i < (n < size ? n : size); i++)
          StreamCue._(out[i], cueFile(out[i].number)),
      ];
    });
  }

  /// The file of cue [number]; empty for no such cue.
  String cueFile(int number) => fetchString(
    (buf, cap) =>
        bindings.dsp_file_stream_cues_get_cue_file(handle, number, buf, cap),
  );

  /// The number of cues.
  int get count => bindings.dsp_file_stream_cues_get_count(handle);

  /// Counts the changes to the table. Never waits.
  int get version => bindings.dsp_file_stream_cues_get_version(handle);
}

// ─── the stream player ──────────────────────────────────────────────────

/// Plays sound files streamed from disk: an open file (cue 1) and the
/// numbered cues of a [FileStreamCues] table, with loops, speed, pitch
/// shift and time stretch. The engine of a patch's `~sfplay`, and Max's
/// `sfplay~`.
///
/// ```dart
/// final player = dsp.FileStreamPlayer(channels: 2);
/// await player.open('loop.wav');
/// player.play(1);
/// player.process([left, right]); // block after block
/// ```
///
/// **Two sides.** The control side opens files and allocates: the file
/// tasks ([open], [close], [preload], [clear], [clearCues], [setCueList],
/// [sync]), and [file], [cueList] and [collect], which take the engine's
/// control lock and may wait while a task runs. The audio side plays,
/// never waits and allocates nothing: the transport ([play], [playList],
/// [seek], [stop], [pause], [resume]), the settings, [process] and the
/// getters of what the last process call did. A transport call takes
/// effect at the start of the next [process].
///
/// **File tasks** run on the engine's background file thread, one at a
/// time in the order they were submitted. Each returns a Future that
/// completes when the task is done and fails with a [YseException] when it
/// fails, and throws [YseException] at once when the engine refuses it
/// (all four task slots taken, counted by [droppedTasks]). A call that
/// needs what a task opens waits for its Future: play cue 1 after
/// `await open(...)`. With `detach: true` nobody waits: the Future
/// completes as soon as the task is submitted and only [failedTasks]
/// counts a failure. The background thread runs without an engine session
/// too, but not while the engine is shut down: between `System.close` and
/// the next `System.init` a task fails at once.
/// [dispose] waits for the task that runs and fails the others.
///
/// Paths are taken as given, relative to the working directory: they are
/// not routed through the patcher's path resolver, so the host resolves a
/// path itself.
///
/// Mirrors the engine's `YSE::DSP::fileStreamPlayer`.
final class FileStreamPlayer extends DspProcessor
    with _FileStreamPlayerGenerated, _FileTasks, _Channels {
  /// A stopped player with [channels] outputs (1 .. 64, held there) and a
  /// cue table of its own.
  FileStreamPlayer({int channels = 1})
    : super.adopt(
        bindings.dsp_file_stream_player_create(
          checkUnsigned(channels, 'channels'),
        ),
        'yse_dsp_file_stream_player_create',
      );

  /// The most cues [playList] plays.
  static const maxList = YSE_DSP_STREAM_MAX_LIST;

  /// A file task: opens [file] as cue 1, replacing the open file.
  Future<void> open(String file, {bool detach = false}) => _submit(
    'FileStreamPlayer.open("$file")',
    detach,
    (task, arena) => bindings.dsp_file_stream_player_open(
      handle,
      _native(file, arena),
      task,
    ),
  );

  /// A file task: closes [file] (by default the open file only): cue 1 if
  /// it is the open file, and its cues in the cue table. Fails when nothing
  /// was closed.
  Future<void> close({String? file, bool detach = false}) => _submit(
    'FileStreamPlayer.close(${file == null ? '' : '"$file"'})',
    detach,
    (task, arena) => bindings.dsp_file_stream_player_close(
      handle,
      _optional(file, arena),
      task,
    ),
  );

  /// A file task: defines cue [number] in the cue table, as
  /// [FileStreamCues.preload] does, and syncs. [file] is by default the
  /// open file.
  Future<void> preload(
    int number, {
    String? file,
    double startMs = 0,
    double endMs = 0,
    double speed = 1,
    bool normalized = false,
    bool reverse = false,
    bool detach = false,
  }) => _submit(
    'FileStreamPlayer.preload($number)',
    detach,
    (task, arena) => bindings.dsp_file_stream_player_preload(
      handle,
      number,
      _optional(file, arena),
      startMs,
      endMs,
      speed,
      normalized ? 1 : 0,
      reverse ? 1 : 0,
      task,
    ),
  );

  /// A file task: removes every cue from the cue table and syncs; the open
  /// file stays.
  Future<void> clear({bool detach = false}) => _submit(
    'FileStreamPlayer.clear()',
    detach,
    (task, _) => bindings.dsp_file_stream_player_clear(handle, task),
  );

  /// A file task: removes the cues [numbers] names from the cue table and
  /// syncs.
  Future<void> clearCues(List<int> numbers, {bool detach = false}) => _submit(
    'FileStreamPlayer.clearCues($numbers)',
    detach,
    (task, _) => _withInts(
      numbers,
      (p) => bindings.dsp_file_stream_player_clear_cues(
        handle,
        p,
        numbers.length,
        task,
      ),
    ),
  );

  /// A file task: plays the cues of [cues] (null: a new table of the
  /// player's own) and syncs. The player takes a share of its own, so
  /// [cues] may be disposed once the call returns.
  Future<void> setCueList(FileStreamCues? cues, {bool detach = false}) {
    final table = cues?.handle ?? nullptr;
    final f = _submit(
      'FileStreamPlayer.setCueList()',
      detach,
      (task, _) =>
          bindings.dsp_file_stream_player_set_cue_list(handle, table, task),
    );
    keepAlive(cues);
    return f;
  }

  /// A file task: opens streams for the cue table as it is now, keeping
  /// those of unchanged cues. Fails when a cue's file no longer opens.
  Future<void> sync({bool detach = false}) => _submit(
    'FileStreamPlayer.sync()',
    detach,
    (task, _) => bindings.dsp_file_stream_player_sync(handle, task),
  );

  /// The open file; empty without one. Takes the control lock.
  String get file => fetchString(
    (buf, cap) => bindings.dsp_file_stream_player_get_file(handle, buf, cap),
  );

  /// The cue table the player plays, as a new handle (a share of it) to
  /// dispose. Takes the control lock.
  FileStreamCues cueList() => FileStreamCues._(
    FileStreamCues._checked(
      bindings.dsp_file_stream_player_get_cue_list(handle),
      'yse_dsp_file_stream_player_get_cue_list',
    ),
  );

  /// Plays [numbers] one after the other (at most [maxList]; the rest is
  /// ignored).
  void playList(List<int> numbers) => _withInts(
    numbers,
    (p) => bindings.dsp_file_stream_player_play_list(handle, p, numbers.length),
  );

  /// Plays [length] samples into [outputs] (by default as many as the
  /// shortest of them and [position] holds): output k plays file channel
  /// k, a null entry is not written and an entry past [channels] is
  /// written as silence. [position] gets where the cue that plays is at
  /// each sample, in ms into its file (0 while stopped). Returns the number
  /// of samples written.
  int process(List<DspBlock?> outputs, {DspBlock? position, int? length}) {
    final n = _span(length, outputs, position);
    final pos = DspBlock.optional(n, position, 'position');
    final written = _processChannels(
      outputs,
      'outputs',
      n,
      (outs, count) =>
          bindings.dsp_file_stream_player_process(handle, outs, count, pos, n),
    );
    keepAlive(position);
    return written;
  }
}

// ─── the playlist ───────────────────────────────────────────────────────

/// One clip of a [FilePlaylist], as [FilePlaylist.clips] reports it.
final class PlaylistClip {
  PlaylistClip._(YseDspPlaylistClip c, this.number, this.file, this.name)
    : lengthMs = c.length_ms,
      startMs = c.start_ms,
      endMs = c.end_ms,
      selected = c.selected != 0,
      settings = {
        for (final s in PlaylistSetting.values)
          if (!c.settings[s.native.value].isNaN) s: c.settings[s.native.value],
      };

  /// The clip's place in the list, from 1.
  final int number;

  /// The file the clip plays.
  final String file;

  /// The name the clip is reported by.
  final String name;

  /// The file's length, in ms.
  final double lengthMs;

  /// Where the selection the clip plays starts, in ms into the file.
  final double startMs;

  /// Where the selection ends, in ms into the file.
  final double endMs;

  /// Whether a selection was set ([FilePlaylist.selection]); without one
  /// the clip plays the whole file.
  final bool selected;

  /// The settings the clip has of its own; the others follow the playlist.
  final Map<PlaylistSetting, double> settings;

  @override
  String toString() => 'PlaylistClip($number, $name, $startMs .. $endMs ms)';
}

/// Sound files played from disk one at a time, as a list of clips with
/// selections and settings of their own. The engine of a patch's
/// `~playlist`, and Max's `playlist~`.
///
/// ```dart
/// final list = dsp.FilePlaylist(channels: 2);
/// final first = await list.append('intro.wav');
/// await list.append('verse.wav');
/// list.play(first);
/// list.process([left, right]); // block after block
/// ```
///
/// **Two sides.** The control side changes the list: the file tasks
/// ([append], [remove], [clear], [move], [selection], [selectionMs],
/// [clearSelection], [setSetting]), and [collect]. The list getters
/// ([clips], [clipFile], [clipName], [count], [version]) take a lock of
/// their own that no file call holds, so they never wait on the disk. The
/// audio side plays, never waits and allocates nothing: the transport
/// ([play], [next], [stop], [pause], [resume]), the settings, [process]
/// and the getters of what the last process call did.
///
/// A clip number is its place in the list, from 1; 0 in [selection],
/// [selectionMs], [clearSelection] and [setSetting] is every clip.
///
/// **File tasks** behave as [FileStreamPlayer]'s do: they run one at a time on
/// the engine's background file thread (not while the engine is shut down)
/// and return a Future that fails with a [YseException] when the task fails (a
/// number that is not a clip, a file that cannot be opened, an empty
/// selection, a value out of range). Paths are taken as given, relative to
/// the working directory.
///
/// Mirrors the engine's `YSE::DSP::filePlaylist`.
final class FilePlaylist extends DspProcessor
    with _FilePlaylistGenerated, _FileTasks, _Channels {
  /// An empty list with [channels] outputs (1 .. 64).
  FilePlaylist({int channels = 1})
    : super.adopt(
        bindings.dsp_file_playlist_create(checkUnsigned(channels, 'channels')),
        'yse_dsp_file_playlist_create',
      );

  /// The most clips a list holds.
  static const maxClips = YSE_DSP_PLAYLIST_MAX_CLIPS;

  /// A file task: adds [file] as a clip at place [at] (0, the default, or
  /// past the end: the end), reported by [name] (by default the last part
  /// of the path). Completes with the clip's number. Fails when the file
  /// cannot be opened or the list is full.
  Future<int> append(
    String file, {
    int at = 0,
    String? name,
    bool detach = false,
  }) => _submit(
    'FilePlaylist.append("$file")',
    detach,
    (task, arena) => bindings.dsp_file_playlist_append(
      handle,
      _native(file, arena),
      at,
      _optional(name, arena),
      task,
    ),
  );

  /// A file task: takes clip [number] out of the list.
  Future<void> remove(int number, {bool detach = false}) => _submit(
    'FilePlaylist.remove($number)',
    detach,
    (task, _) => bindings.dsp_file_playlist_remove(handle, number, task),
  );

  /// A file task: takes every clip out. Completes with how many there
  /// were.
  Future<int> clear({bool detach = false}) => _submit(
    'FilePlaylist.clear()',
    detach,
    (task, _) => bindings.dsp_file_playlist_clear(handle, task),
  );

  /// A file task: puts clip [from] at place [to].
  Future<void> move(int from, int to, {bool detach = false}) => _submit(
    'FilePlaylist.move($from, $to)',
    detach,
    (task, _) => bindings.dsp_file_playlist_move(handle, from, to, task),
  );

  /// A file task: makes clip [number] (0: every clip) play from [start] to
  /// [end], as fractions of the file (0 to 1; an end of 0 or below is the
  /// end).
  Future<void> selection(
    int number,
    double start,
    double end, {
    bool detach = false,
  }) => _submit(
    'FilePlaylist.selection($number)',
    detach,
    (task, _) =>
        bindings.dsp_file_playlist_selection(handle, number, start, end, task),
  );

  /// A file task: [selection] in ms into the file.
  Future<void> selectionMs(
    int number,
    double startMs,
    double endMs, {
    bool detach = false,
  }) => _submit(
    'FilePlaylist.selectionMs($number)',
    detach,
    (task, _) => bindings.dsp_file_playlist_selection_ms(
      handle,
      number,
      startMs,
      endMs,
      task,
    ),
  );

  /// A file task: makes clip [number] (0: every clip) play its whole file
  /// again.
  Future<void> clearSelection(int number, {bool detach = false}) => _submit(
    'FilePlaylist.clearSelection($number)',
    detach,
    (task, _) =>
        bindings.dsp_file_playlist_clear_selection(handle, number, task),
  );

  /// A file task: gives clip [number] (0: every clip) a setting of its own,
  /// or with a null [value] makes it follow the playlist again.
  /// [PlaylistSetting.loop] and [PlaylistSetting.timeStretch] take 0 or not
  /// 0, [PlaylistSetting.speed] and [PlaylistSetting.pitchShiftCents] a
  /// finite number, [PlaylistSetting.pitchShift] a number above 0 and
  /// [PlaylistSetting.quality] 0 to 3.
  Future<void> setSetting(
    int number,
    PlaylistSetting which,
    double? value, {
    bool detach = false,
  }) => _submit(
    'FilePlaylist.setSetting($number, ${which.name}, $value)',
    detach,
    (task, _) => bindings.dsp_file_playlist_set_setting(
      handle,
      number,
      which.native,
      value ?? double.nan,
      task,
    ),
  );

  /// The clips in order. Never waits on the disk.
  List<PlaylistClip> get clips {
    final h = handle;
    final size = bindings.dsp_file_playlist_get_clips(h, nullptr, 0);
    if (size == 0) return const [];
    return using((arena) {
      final out = arena<YseDspPlaylistClip>(size);
      final n = bindings.dsp_file_playlist_get_clips(h, out, size);
      return [
        for (var i = 0; i < (n < size ? n : size); i++)
          PlaylistClip._(out[i], i + 1, clipFile(i + 1), clipName(i + 1)),
      ];
    });
  }

  /// The file of clip [number]; empty for no such clip.
  String clipFile(int number) => fetchString(
    (buf, cap) =>
        bindings.dsp_file_playlist_get_clip_file(handle, number, buf, cap),
  );

  /// The name clip [number] is reported by; empty for no such clip.
  String clipName(int number) => fetchString(
    (buf, cap) =>
        bindings.dsp_file_playlist_get_clip_name(handle, number, buf, cap),
  );

  /// Plays [length] samples into [outputs] (by default as many as the
  /// shortest of them and [position] holds): output k plays file channel
  /// k, a null entry is not written and an entry past [channels] is
  /// written as silence. [position] gets the playhead at each sample: the
  /// clip number plus how far into its file it is (2.5 is halfway through
  /// clip 2's file), 0 while nothing plays. Returns the number of samples
  /// written.
  int process(List<DspBlock?> outputs, {DspBlock? position, int? length}) {
    final n = _span(length, outputs, position);
    final pos = DspBlock.optional(n, position, 'position');
    final written = _processChannels(
      outputs,
      'outputs',
      n,
      (outs, count) =>
          bindings.dsp_file_playlist_process(handle, outs, count, pos, n),
    );
    keepAlive(position);
    return written;
  }
}

// ─── the recorder ───────────────────────────────────────────────────────

/// Records signals to a sound file on disk. The engine of a patch's
/// `~sfrecord`, and Max's `sfrecord~`.
///
/// ```dart
/// final rec = dsp.FileRecorder(inputs: 2);
/// await rec.open('take.wav');
/// rec.record(true);
/// rec.process([left, right]); // block after block
/// rec.record(false);
/// rec.process([left, right]); // the stop takes effect here
/// await rec.close();
/// ```
///
/// The audio side ([process]) copies each block into a ring of
/// [ringFrames] frames and the engine's background thread writes the ring
/// to the file; a ring that fills drops frames ([dropped]) rather than
/// wait. [write] flushes it on the calling thread.
///
/// **Two sides.** The control side: the file tasks ([open], [close]),
/// [write], [file] and [framesWritten] (which take the engine's control
/// lock), and [resize]. The settings of the next file ([sampleType],
/// [byteSwap], [fileChannels], [dither], [quantization], [sortLoop]) and
/// the counters may be read and set at any time. The audio side: [record],
/// [recordFor], [loop], the ramps, [process] and [recording]; a start or
/// stop takes effect at the next [process].
///
/// **File tasks** behave as [FileStreamPlayer]'s do: they run on the
/// engine's background file thread (not while the engine is shut down) and
/// return a Future that fails with a [YseException] when the task fails. The path
/// is taken as given, relative to the working directory: it is not routed
/// through the patcher's path resolver, and the patch-side write
/// confinement of libYSE 3.2 (dart-yse #107) does not apply to a host's
/// recorder.
///
/// Mirrors the engine's `YSE::DSP::fileRecorder`.
final class FileRecorder extends DspProcessor
    with _FileRecorderGenerated, _FileTasks, _Channels {
  /// A recorder for [inputs] inputs (1 .. 64) with a ring of [ringFrames]
  /// frames (0, the default: 65536; a ring shorter than 4096 frames is made
  /// that long).
  FileRecorder({int inputs = 1, int ringFrames = 0})
    : super.adopt(
        bindings.dsp_file_recorder_create(
          checkUnsigned(inputs, 'inputs'),
          checkUnsigned(ringFrames, 'ringFrames'),
        ),
        'yse_dsp_file_recorder_create',
      );

  /// A file task: creates [path] to record into, of [type] (by default from
  /// the extension), closing an open file first. Fails when it cannot be
  /// created (no such folder, a type that does not take the [sampleType]).
  Future<void> open(
    String path, {
    RecorderFileType type = RecorderFileType.auto,
    bool detach = false,
  }) => _submit(
    'FileRecorder.open("$path")',
    detach,
    (task, arena) => bindings.dsp_file_recorder_open(
      handle,
      _native(path, arena),
      type.native,
      task,
    ),
  );

  /// A file task: writes what was recorded and closes the open file,
  /// cutting a recording that still runs. Fails when no file was open.
  Future<void> close({bool detach = false}) => _submit(
    'FileRecorder.close()',
    detach,
    (task, _) => bindings.dsp_file_recorder_close(handle, task),
  );

  /// The open file; empty without one. Takes the control lock.
  String get file => fetchString(
    (buf, cap) => bindings.dsp_file_recorder_get_file(handle, buf, cap),
  );

  /// Records [length] samples of [inputs] (by default as many as the
  /// shortest of them and [time] holds): input k into file channel k, a
  /// null entry recording silence, entries past [inputs] not recorded.
  /// [time] gets how long the recording has run at each sample, in ms.
  /// Returns the number of samples taken.
  int process(List<DspBlock?> inputs, {DspBlock? time, int? length}) {
    final n = _span(length, inputs, time);
    final t = DspBlock.optional(n, time, 'time');
    final taken = _processChannels(
      inputs,
      'inputs',
      n,
      (ins, count) =>
          bindings.dsp_file_recorder_process(handle, ins, count, t, n),
    );
    keepAlive(time);
    return taken;
  }
}

// ─── the SFZ sampler ────────────────────────────────────────────────────

/// A polyphonic SFZ instrument, played by notes, the sustain pedal, the
/// pitch wheel and raw MIDI, with a tuning of its own. The engine of a
/// patch's `~sfizz`.
///
/// ```dart
/// final piano = dsp.SfzSampler();
/// await piano.load('piano.sfz');
/// piano.noteOn(60, 0.8);
/// piano.process(left: left, right: right); // block after block
/// ```
///
/// **Two sides.** The control side: the file tasks ([load], [reload],
/// [setVoices], [setInstrument]) and [file] and [collect], which take the
/// engine's control lock. The audio side: the notes, the controllers, the
/// tuning, [process] and [active]. A new instrument or voice pool plays
/// from the next [process]; notes of the one it replaces stop.
///
/// **File tasks** behave as [FileStreamPlayer]'s do: they run on the
/// engine's background file thread (not while the engine is shut down) and
/// return a Future that fails with a [YseException] when the task fails. Paths are
/// taken as given, relative to the working directory; the sample paths in
/// an `.sfz` file are relative to that file.
///
/// Mirrors the engine's `YSE::DSP::sfzSampler`.
final class SfzSampler extends DspProcessor
    with _SfzSamplerGenerated, _FileTasks {
  /// A sampler with [voices] voices (1 .. 1024) and no instrument: silent
  /// until one is loaded.
  SfzSampler({int voices = defaultVoices})
    : super.adopt(
        bindings.dsp_sfz_sampler_create(checkUnsigned(voices, 'voices')),
        'yse_dsp_sfz_sampler_create',
      );

  /// The voices a sampler holds by default.
  static const defaultVoices = YSE_DSP_SFZ_DEFAULT_VOICES;

  /// The most voices.
  static const maxVoices = YSE_DSP_SFZ_MAX_VOICES;

  /// The most degrees a scale ([setScale]) has, its period included.
  static const maxDegrees = YSE_DSP_SFZ_MAX_DEGREES;

  /// A file task: reads the `.sfz` file [path] and decodes its samples.
  /// Fails, keeping the instrument that plays, when the file cannot be
  /// read or has no playable region.
  Future<void> load(String path, {bool detach = false}) => _submit(
    'SfzSampler.load("$path")',
    detach,
    (task, arena) =>
        bindings.dsp_sfz_sampler_load(handle, _native(path, arena), task),
  );

  /// A file task: reads the file [load] read last again. Fails without
  /// one.
  Future<void> reload({bool detach = false}) => _submit(
    'SfzSampler.reload()',
    detach,
    (task, _) => bindings.dsp_sfz_sampler_reload(handle, task),
  );

  /// A file task: makes the sampler hold [count] voices (held to 1 ..
  /// [maxVoices]). Completes with whether that changed the count.
  Future<bool> setVoices(int count, {bool detach = false}) => _submit(
    'SfzSampler.setVoices($count)',
    detach,
    (task, _) => bindings.dsp_sfz_sampler_set_voices(
      handle,
      checkUnsigned(count, 'count'),
      task,
    ),
  ).then((changed) => changed != 0);

  /// A file task: plays [instrument], loaded with [SfzInstrument.load] or
  /// [SfzInstrument.fromSample]. The sampler takes a share of its own, so
  /// [instrument] may be disposed once the call returns. [name] is what
  /// [file] says. Fails for an instrument that is not valid; throws
  /// [StateError] for a disposed one.
  Future<void> setInstrument(
    SfzInstrument instrument, {
    String? name,
    bool detach = false,
  }) {
    final inst = instrument.handle;
    if (inst.address == 0) {
      throw StateError('SfzInstrument was used after dispose()');
    }
    final f = _submit(
      'SfzSampler.setInstrument()',
      detach,
      (task, arena) => bindings.dsp_sfz_sampler_set_instrument(
        handle,
        inst,
        _optional(name, arena),
        task,
      ),
    );
    keepAlive(instrument);
    return f;
  }

  /// The file of the instrument handed over last; empty without one. Takes
  /// the control lock.
  String get file => fetchString(
    (buf, cap) => bindings.dsp_sfz_sampler_get_file(handle, buf, cap),
  );

  /// One pitch of a Scala scale in cents: a number with a decimal point is
  /// cents, an integer or `a/b` a ratio. Null when [text] is no pitch.
  static double? scalaPitch(String text) => using((arena) {
    final bytes = utf8.encode(text);
    final p = arena<Uint8>(bytes.isEmpty ? 1 : bytes.length);
    p.asTypedList(bytes.length).setAll(0, bytes);
    final cents = arena<Float>();
    final ok = bindings.dsp_sfz_scala_pitch(p.cast(), bytes.length, cents);
    return ok == 0 ? null : cents.value;
  });

  /// The degrees of the text of a Scala `.scl` file, in cents, for
  /// [setScale]; null when [text] is no scale.
  static Float32List? scalaDegrees(String text) => using((arena) {
    final t = _native(text, arena);
    final size = bindings.dsp_sfz_scala_degrees(t, nullptr, 0);
    if (size == 0) return null;
    final out = arena<Float>(size);
    final n = bindings.dsp_sfz_scala_degrees(t, out, size);
    return Float32List.fromList(out.asTypedList(n < size ? n : size));
  });
}
