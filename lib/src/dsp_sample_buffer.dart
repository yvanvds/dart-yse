import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart' show SampleFile, SampleWindow;
import 'exception.dart';
import 'ffi_helpers.dart' show fetchString;
import 'library.dart';

part 'dsp_sample_buffer.g.dart';

// The shared sample buffers (yse_dsp_sample_buffer.h, #123): the memory
// behind a patch's `~buffer name`, shared in one flat namespace between the
// host and every patch, the numbered sets of `~polybuffer`, and the sample
// reader and writer that read and write a buffer one call at a time. The
// processors that play, record and look up buffers are in dsp_sampling.dart.
//
// A SampleBuffer and a SampleSet are not processors: they are shares of a
// reference-counted engine object, released with their own destroy. The
// reader and writer are processors (dsp_sample_buffer.g.dart holds their
// plain accessors).

/// A shared sample buffer: a block of samples in one or more channels that
/// the host, patches and processors all read and write. The memory behind
/// a patch's `~buffer drums`, and Max's `buffer~`.
///
/// ```dart
/// final drums = dsp.SampleBuffer.named('drums')..replace('drums.wav');
/// // A patch's [~play drums] or [~groove drums] now plays it.
/// ```
///
/// **A handle is a share, not the buffer.** A buffer is reference counted:
/// it lives while anything holds a share of it, a [SampleBuffer] handle, a
/// processor bound to it ([BufferPlayer.setBuffer], ...), a [SampleReader]
/// or [SampleWriter], a [SampleSet] or a patch. [SampleBuffer.named],
/// [find], [findById] and [share] each return a new handle, and [dispose]
/// (or the garbage collector, for a handle never disposed) drops exactly
/// that one share. So disposing a handle never frees samples a patch or a
/// processor still reads: a `~play drums` goes on playing after the host's
/// last handle on `drums` is gone. A name is free again once the last
/// share of its buffer is.
///
/// **Names.** [SampleBuffer.named] reaches the same flat namespace as a
/// patch's `~buffer`, `~play`, `~groove`, `~record` (and every other
/// sampling object), in every patch: the host can load a file into `drums`
/// for a patch to play, or read back what a patch recorded. A
/// [SampleBuffer.new] buffer is private: it has no name and only the
/// processors it is given to see it.
///
/// **Changes are safe while others read.** A change (a file load, a resize,
/// an edit) builds new storage and publishes it at once; a reader in the
/// middle of a block finishes it on the old storage and hears the change
/// from the next block, never half of it. The old storage is freed later,
/// by [collect], [collectAll] or a session's `System.update`, once no reader
/// holds it. Every call that changes the buffer, reads or writes a file,
/// copies samples or computes peaks may allocate, lock or touch the disk:
/// keep it off a real-time loop. The shape getters ([channels], [frames],
/// [sampleRate], [lengthMs], [version], [id], [name]) and [writes] never
/// wait; read one by one they can disagree for a moment during a change,
/// which a [SampleReader.shape] never does.
///
/// **Files.** [read], [replace] and [write] take the path as given, relative
/// to the process's working directory: they are not routed through the
/// patcher's path resolver, so the host resolves a path itself. A patch's
/// own `~buffer` reads and writes go through the patcher's file rules;
/// since libYSE 3.2 a patch writes only inside its working directory unless
/// the host installs a `Patcher.pathResolver`.
///
/// **[DspBuffer] and `Sound.fromBuffer`.** A [DspBuffer] is a separate,
/// single-channel engine buffer that a [Sound] plays; a sample buffer is
/// what patches and the sampling processors use. They share no memory and
/// there is no native copy between them: copy through a [Float32List],
/// `sampleBuffer.copyIn(0, dspBuffer.read())` one way and
/// `dspBuffer.write(sampleBuffer.copyOut(0))` the other.
///
/// A handle is used by the isolate that made it (it is [Finalizable] and
/// cannot be sent), but the buffer it shares is the engine's, the same from
/// every isolate. No engine session is needed.
///
/// Mirrors the engine's `YSE::DSP::sampleBuffer`.
final class SampleBuffer implements Finalizable {
  SampleBuffer._(Pointer<YseDspSampleBuffer> handle, this.created)
    : _handle = handle {
    _finalizer.attach(this, handle.cast(), detach: this);
  }

  static final _finalizer = NativeFinalizer(
    bindings.addresses.dsp_sample_buffer_destroy.cast(),
  );

  /// A private buffer, in no registry: [channels] channels of [frames]
  /// samples of silence at [sampleRate] Hz (0, the default: the engine
  /// rate, whatever it is when read).
  factory SampleBuffer({
    int channels = 1,
    int frames = 0,
    double sampleRate = 0,
  }) => SampleBuffer._(
    _checked(
      bindings.dsp_sample_buffer_create(
        checkUnsigned(channels, 'channels'),
        checkUnsigned(frames, 'frames'),
        sampleRate,
      ),
      'yse_dsp_sample_buffer_create',
    ),
    true,
  );

  /// The buffer called [name], shared with every patch and every other
  /// handle of that name. When nobody holds it yet it is created empty (one
  /// channel, no samples) and [created] is true.
  factory SampleBuffer.named(String name) => using((arena) {
    final created = arena<Int>();
    final h = bindings.dsp_sample_buffer_acquire(
      name.toNativeUtf8(allocator: arena).cast(),
      created,
    );
    return SampleBuffer._(
      _checked(h, 'yse_dsp_sample_buffer_acquire'),
      created.value != 0,
    );
  });

  /// A new handle on the buffer called [name], or null when nobody holds
  /// it. Never creates one.
  static SampleBuffer? find(String name) => using((arena) {
    final h = bindings.dsp_sample_buffer_find(
      name.toNativeUtf8(allocator: arena).cast(),
    );
    return h.address == 0 ? null : SampleBuffer._(h, false);
  });

  /// A new handle on the buffer whose [id] this is, named or not, or null
  /// when it no longer exists.
  static SampleBuffer? findById(int id) {
    if (id < 0) return null;
    final h = bindings.dsp_sample_buffer_find_by_id(id);
    return h.address == 0 ? null : SampleBuffer._(h, false);
  }

  /// How many named buffers exist.
  static int get namedCount => bindings.dsp_sample_buffer_registry_count();

  /// Frees the old storage of every buffer that no reader holds any more.
  /// An engine session's `System.update` already does this; call it when
  /// buffers change without a session.
  static void collectAll() => bindings.dsp_sample_buffer_registry_collect();

  static Pointer<YseDspSampleBuffer> _checked(
    Pointer<YseDspSampleBuffer> handle,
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

  Pointer<YseDspSampleBuffer> _handle;

  /// Whether the call that made this handle created the buffer: always for
  /// [SampleBuffer.new], for [SampleBuffer.named] when nobody held the name
  /// yet, and never for [find], [findById] and [share].
  final bool created;

  /// Internal: the native handle. Throws [StateError] after [dispose].
  Pointer<YseDspSampleBuffer> get handle {
    final h = _handle;
    if (h.address == 0) {
      throw StateError('SampleBuffer was used after dispose()');
    }
    return h;
  }

  /// Whether [dispose] has run.
  bool get isDisposed => _handle.address == 0;

  /// Drops this handle's share of the buffer. Idempotent.
  ///
  /// The buffer itself lives on while anything else holds a share of it:
  /// another handle, a bound processor, a reader or writer, a set or a
  /// patch. Only the last share frees the samples.
  void dispose() {
    final h = _handle;
    if (h.address == 0) return;
    _finalizer.detach(this);
    _handle = nullptr;
    bindings.dsp_sample_buffer_destroy(h);
  }

  /// Another handle on the same buffer, one more share of it, to dispose
  /// on its own.
  SampleBuffer share() => SampleBuffer._(
    _checked(
      bindings.dsp_sample_buffer_share(handle),
      'yse_dsp_sample_buffer_share',
    ),
    false,
  );

  /// Whether [other] is a handle on the same buffer.
  bool isSameBuffer(SampleBuffer other) =>
      bindings.dsp_sample_buffer_same(handle, other.handle) != 0;

  // ─── state ──────────────────────────────────────────────────────────────

  /// The name patches reach the buffer by; empty for a private buffer.
  String get name => fetchString(
    (buf, cap) => bindings.dsp_sample_buffer_get_name(handle, buf, cap),
  );

  /// A number no other buffer in the process has, from 1.
  int get id => bindings.dsp_sample_buffer_get_id(handle);

  /// The number of channels.
  int get channels => bindings.dsp_sample_buffer_get_channels(handle);

  /// The length in frames (samples per channel).
  int get frames => bindings.dsp_sample_buffer_get_frames(handle);

  /// The rate the samples are at, in Hz: a file's after [read] or
  /// [replace], else the engine's.
  ///
  /// Setting it relabels the samples without changing them; 0 is the
  /// engine's rate.
  double get sampleRate => bindings.dsp_sample_buffer_get_sample_rate(handle);
  set sampleRate(double rate) => checkStatus(
    bindings.dsp_sample_buffer_set_sample_rate(handle, rate),
    bindings,
  );

  /// The length in milliseconds at [sampleRate].
  double get lengthMs => bindings.dsp_sample_buffer_get_length_ms(handle);

  /// How many times the buffer has changed; 0 before the first change. A
  /// [SampleWriter]'s writes do not count: those move [writes].
  int get version => bindings.dsp_sample_buffer_get_version(handle);

  /// How many times the samples were written in place, by a [SampleWriter]
  /// or a processor that writes a buffer ([BufferRecorder], ...), or by a
  /// patch's `~record`, `~poke`, `~peek` or `~waveform`; 0 before the first
  /// such write. Each call or block that writes at least one sample counts
  /// once. Such a write does not move [version], and a change of the buffer
  /// does not count here.
  ///
  /// A host that draws the buffer ([peaksMs]) redraws when [version] or
  /// [writes] differs from what it last drew. Read both before taking the
  /// peaks, so a write made meanwhile shows as a difference next time.
  int get writes => bindings.dsp_sample_buffer_get_writes(handle);

  /// The shape, rate and file details, all taken at one moment.
  SampleBufferInfo get info {
    final h = handle;
    return using((arena) {
      final out = arena<YseDspSampleBufferInfo>();
      bindings.dsp_sample_buffer_get_info(h, out);
      return SampleBufferInfo._(out.ref);
    });
  }

  /// The path of the file last read into the buffer, as it was given;
  /// empty without one.
  String get filePath => fetchString(
    (buf, cap) => bindings.dsp_sample_buffer_get_file_path(handle, buf, cap),
  );

  /// The part of [filePath] after its last slash or backslash.
  String get fileName => fetchString(
    (buf, cap) => bindings.dsp_sample_buffer_get_file_name(handle, buf, cap),
  );

  // ─── files ──────────────────────────────────────────────────────────────

  /// Reads the audio file at [path] into the buffer (Max's `read`), from
  /// [startMs] into the file. The buffer takes the file's sample rate.
  ///
  /// Without a [durationMs] the file is read to its end and the buffer
  /// resized to fit; with one the buffer keeps its length, cleared and then
  /// filled from the start. [channels] 0 (the default) takes the file's
  /// channel count, a negative number keeps the buffer's and a positive one
  /// sets it.
  ///
  /// [path] is not resolved against a patch's search paths (see the class
  /// doc). Throws [YseException] when the file cannot be read; the buffer
  /// is then unchanged.
  void read(
    String path, {
    double startMs = 0,
    double? durationMs,
    int channels = 0,
  }) => using((arena) {
    checkStatus(
      bindings.dsp_sample_buffer_read(
        handle,
        path.toNativeUtf8(allocator: arena).cast(),
        startMs,
        durationMs ?? -1,
        channels,
      ),
      bindings,
    );
  });

  /// Reads the whole audio file at [path] and takes its length, channels
  /// and rate (Max's `replace`). Throws [YseException] when the file cannot
  /// be read; the buffer is then unchanged.
  void replace(String path) => using((arena) {
    checkStatus(
      bindings.dsp_sample_buffer_replace(
        handle,
        path.toNativeUtf8(allocator: arena).cast(),
      ),
      bindings,
    );
  });

  /// Saves every channel to an audio file at [path], as [format] says (by
  /// default from the extension). Throws [YseException] when the buffer is
  /// empty or the file cannot be written.
  void write(String path, {SampleFile format = SampleFile.auto}) =>
      using((arena) {
        checkStatus(
          bindings.dsp_sample_buffer_write(
            handle,
            path.toNativeUtf8(allocator: arena).cast(),
            format.native,
          ),
          bindings,
        );
      });

  // ─── changes ────────────────────────────────────────────────────────────

  /// Sets the length to [frames] and, when given, the channel count to
  /// [channels]. What fits is kept; new samples are 0.
  void resize(int frames, {int? channels}) => checkStatus(
    bindings.dsp_sample_buffer_set_size(
      handle,
      checkUnsigned(frames, 'frames'),
      _channels(channels),
    ),
    bindings,
  );

  /// [resize] in milliseconds at [sampleRate].
  void resizeMs(double ms, {int? channels}) => checkStatus(
    bindings.dsp_sample_buffer_set_size_ms(handle, ms, _channels(channels)),
    bindings,
  );

  static int _channels(int? channels) {
    if (channels == null) return -1;
    RangeError.checkValueInInterval(channels, 0, 0x7FFFFFFF, 'channels');
    return channels;
  }

  /// Keeps frames [start] up to (not including) [end]. Throws
  /// [YseException], changing nothing, when the range holds no frame.
  void crop(int start, int end) => checkStatus(
    bindings.dsp_sample_buffer_crop(
      handle,
      checkUnsigned(start, 'start'),
      checkUnsigned(end, 'end'),
    ),
    bindings,
  );

  /// [crop] in milliseconds at [sampleRate].
  void cropMs(double startMs, double endMs) => checkStatus(
    bindings.dsp_sample_buffer_crop_ms(handle, startMs, endMs),
    bindings,
  );

  /// Sets every sample to 0, keeping the shape.
  void clear() =>
      checkStatus(bindings.dsp_sample_buffer_clear(handle), bindings);

  /// Sets every sample to [value].
  void fill(double value) =>
      checkStatus(bindings.dsp_sample_buffer_fill(handle, value), bindings);

  /// Fills every channel with [cycles] / [divisor] cycles of a sine, or of
  /// a cosine when [cosine].
  void fillSine({double cycles = 1, double divisor = 1, bool cosine = false}) =>
      checkStatus(
        bindings.dsp_sample_buffer_fill_sine(
          handle,
          cycles,
          divisor,
          cosine ? 1 : 0,
        ),
        bindings,
      );

  /// Multiplies every channel by [window]; with [half] by its second half
  /// only (a fade out). [beta] shapes [SampleWindow.kaiser].
  void applyWindow(SampleWindow window, {bool half = false, double beta = 6}) =>
      checkStatus(
        bindings.dsp_sample_buffer_apply_window(
          handle,
          window.native,
          half ? 1 : 0,
          beta,
        ),
        bindings,
      );

  /// Multiplies every sample by [gain].
  void applyGain(double gain) => checkStatus(
    bindings.dsp_sample_buffer_apply_gain(handle, gain),
    bindings,
  );

  /// Adds [offset] to every sample.
  void applyOffset(double offset) => checkStatus(
    bindings.dsp_sample_buffer_apply_offset(handle, offset),
    bindings,
  );

  /// Makes each sample its difference from the one before.
  void applyDeltas() =>
      checkStatus(bindings.dsp_sample_buffer_apply_deltas(handle), bindings);

  /// Scales the samples so the largest absolute one is [peak]; silence
  /// stays silent.
  void normalize([double peak = 1]) =>
      checkStatus(bindings.dsp_sample_buffer_normalize(handle, peak), bindings);

  /// Takes the shape, rate, samples and file details of [source] (Max's
  /// `duplicate`).
  void copyFrom(SampleBuffer source) => checkStatus(
    bindings.dsp_sample_buffer_copy_from(handle, source.handle),
    bindings,
  );

  /// Copies [values] into [channel] from frame [start] on; what falls
  /// outside the buffer is dropped. The shape does not change.
  void copyIn(int channel, List<double> values, {int start = 0}) {
    final h = handle;
    withFloats(
      values,
      (p) => checkStatus(
        bindings.dsp_sample_buffer_set_samples(
          h,
          checkUnsigned(channel, 'channel'),
          checkUnsigned(start, 'start'),
          p,
          values.length,
        ),
        bindings,
      ),
    );
  }

  /// Replaces the shape and every sample in one change: [channels]
  /// channels of [frames] frames, from [samples] (planar: channel after
  /// channel, `channels * frames` values), or silence without them. The
  /// rate and file details stay. Returns the [version] the change was
  /// published as.
  int setContents({
    required int channels,
    required int frames,
    List<double>? samples,
  }) {
    final c = checkUnsigned(channels, 'channels');
    final f = checkUnsigned(frames, 'frames');
    if (samples != null && samples.length != c * f) {
      throw ArgumentError.value(
        samples.length,
        'samples',
        'must hold channels * frames = ${c * f} values',
      );
    }
    final h = handle;
    final version = samples == null
        ? bindings.dsp_sample_buffer_set_contents(h, c, f, nullptr)
        : withFloats(
            samples,
            (p) => bindings.dsp_sample_buffer_set_contents(h, c, f, p),
          );
    if (version == 0) {
      checkStatus(YseStatus.YSE_ERR_EXCEPTION, bindings);
    }
    return version;
  }

  /// A copy of [count] samples of [channel] from frame [start] (by default
  /// to the end), all of one moment: fewer at the end of the buffer, none
  /// for a channel the buffer lacks.
  Float32List copyOut(int channel, {int start = 0, int? count}) {
    checkUnsigned(channel, 'channel');
    checkUnsigned(start, 'start');
    final h = handle;
    final n = count ?? frames - start;
    if (n <= 0) return Float32List(0);
    checkUnsigned(n, 'count');
    return using((arena) {
      final out = arena<Float>(n);
      final got = bindings.dsp_sample_buffer_get_samples(
        h,
        channel,
        start,
        out,
        n,
      );
      return Float32List.fromList(out.asTypedList(got));
    });
  }

  /// The smallest and largest sample of each of [buckets] equal parts of
  /// [frames] frames of [channel] from frame [start] (by default to the
  /// end): the columns of a waveform display. Empty lists for a channel the
  /// buffer lacks or no frames.
  ({Float32List minima, Float32List maxima}) peaks(
    int channel, {
    required int buckets,
    int start = 0,
    int? frames,
  }) {
    checkUnsigned(channel, 'channel');
    checkUnsigned(start, 'start');
    final h = handle;
    final n = frames ?? this.frames - start;
    return _peaks(
      buckets,
      (min, max) => bindings.dsp_sample_buffer_peaks(
        h,
        channel,
        start,
        n < 0 ? 0 : checkUnsigned(n, 'frames'),
        buckets,
        min,
        max,
      ),
    );
  }

  /// [peaks] over [lengthMs] from [startMs] (to the end when 0 or less).
  ({Float32List minima, Float32List maxima}) peaksMs(
    int channel, {
    required int buckets,
    double startMs = 0,
    double lengthMs = 0,
  }) {
    checkUnsigned(channel, 'channel');
    final h = handle;
    return _peaks(
      buckets,
      (min, max) => bindings.dsp_sample_buffer_peaks_ms(
        h,
        channel,
        startMs,
        lengthMs,
        buckets,
        min,
        max,
      ),
    );
  }

  static ({Float32List minima, Float32List maxima}) _peaks(
    int buckets,
    int Function(Pointer<Float> minima, Pointer<Float> maxima) get,
  ) {
    checkUnsigned(buckets, 'buckets');
    if (buckets == 0) {
      return (minima: Float32List(0), maxima: Float32List(0));
    }
    return using((arena) {
      final min = arena<Float>(buckets);
      final max = arena<Float>(buckets);
      final n = get(min, max);
      return (
        minima: Float32List.fromList(min.asTypedList(n)),
        maxima: Float32List.fromList(max.asTypedList(n)),
      );
    });
  }

  /// Frees the old storage of this buffer that no reader holds any more.
  void collect() => bindings.dsp_sample_buffer_collect(handle);

  /// How many old storages wait for [collect]. Diagnostics.
  int get retiredCount => bindings.dsp_sample_buffer_get_retired_count(handle);

  @override
  String toString() => isDisposed
      ? 'SampleBuffer(disposed)'
      : 'SampleBuffer(${name.isEmpty ? '#$id' : name}, $channels x $frames '
            '@ $sampleRate Hz)';
}

/// A [SampleBuffer]'s shape, rate and file details, taken at one moment.
final class SampleBufferInfo {
  SampleBufferInfo._(YseDspSampleBufferInfo info)
    : channels = info.channels,
      frames = info.frames,
      sampleRate = info.sample_rate,
      lengthMs = info.length_ms,
      version = info.version$1,
      hasFile = info.has_file != 0,
      fileChannels = info.file_channels,
      instrument = info.instrument.defined == 0
          ? null
          : SampleInstrument._(info.instrument);

  /// The number of channels.
  final int channels;

  /// The length in frames (samples per channel).
  final int frames;

  /// The rate the samples are at, in Hz; never 0.
  final double sampleRate;

  /// The length in milliseconds.
  final double lengthMs;

  /// How many times the buffer had changed.
  final int version;

  /// Whether a file was read into the buffer.
  final bool hasFile;

  /// The channels of that file; 0 without one.
  final int fileChannels;

  /// The instrument data the file carries (an AIFF `INST` or a WAV `smpl`
  /// chunk), or null when it has none.
  final SampleInstrument? instrument;

  @override
  String toString() =>
      'SampleBufferInfo($channels x $frames @ $sampleRate Hz, '
      'version $version${hasFile ? ', file of $fileChannels channels' : ''})';
}

/// The instrument data a sound file carries: an AIFF `INST` or a WAV
/// `smpl` chunk.
final class SampleInstrument {
  SampleInstrument._(YseDspSampleInstrument i)
    : baseNote = i.base_note,
      detune = i.detune,
      keyLow = i.key_low,
      keyHigh = i.key_high,
      velocityLow = i.velocity_low,
      velocityHigh = i.velocity_high,
      gain = i.gain,
      sustainLoop = SampleLoop._of(i.sustain_loop),
      releaseLoop = SampleLoop._of(i.release_loop);

  /// The MIDI note the sample sounds at.
  final int baseNote;

  /// The detune in cents.
  final int detune;

  /// The lowest MIDI note the sample is for.
  final int keyLow;

  /// The highest MIDI note the sample is for.
  final int keyHigh;

  /// The lowest velocity the sample is for.
  final int velocityLow;

  /// The highest velocity the sample is for.
  final int velocityHigh;

  /// The gain: decibels in AIFF, 1 for WAV.
  final int gain;

  /// The sustain loop, or null when the file defines none.
  final SampleLoop? sustainLoop;

  /// The release loop, or null when the file defines none.
  final SampleLoop? releaseLoop;
}

/// A loop a sound file defines, in frames of that file.
final class SampleLoop {
  /// A loop from [start] to [end].
  const SampleLoop(this.start, this.end);

  static SampleLoop? _of(YseDspSampleLoop loop) =>
      loop.defined == 0 ? null : SampleLoop(loop.start, loop.end);

  /// The first frame.
  final int start;

  /// The frame the loop ends at.
  final int end;

  @override
  String toString() => 'SampleLoop($start, $end)';
}

/// The shape of the storage one call of a [SampleReader] or [SampleWriter]
/// saw: channels, frames, rate and version from the same moment.
final class SampleShape {
  SampleShape._(YseDspSampleShape s)
    : channels = s.channels,
      frames = s.frames,
      sampleRate = s.sample_rate,
      version = s.version$1;

  /// The number of channels; 0 when unbound or empty.
  final int channels;

  /// The length in frames; 0 when unbound or empty.
  final int frames;

  /// The rate in Hz; 0 when unbound.
  final double sampleRate;

  /// The buffer's version.
  final int version;

  @override
  String toString() =>
      'SampleShape($channels x $frames @ $sampleRate Hz, version $version)';
}

/// A numbered set of [SampleBuffer]s that share a name, Max's
/// `polybuffer~`: the set called `kit` holds the named buffers `kit.1`,
/// `kit.2`, ... in the order they were added, each an ordinary buffer a
/// patch's `~play kit.2` or [SampleBuffer.named] reaches. Indexes count
/// from 1.
///
/// Like a [SampleBuffer], a handle is one share of the set: every
/// `~polybuffer` of the same name, in any patch, and the host share one
/// set, which lives while anything holds a share. [dispose] drops this
/// handle's.
///
/// Every call but [name], [id], [length] and [version] may allocate, lock
/// or touch the disk: keep it off a real-time loop.
///
/// Mirrors the engine's `YSE::DSP::sampleBufferSet`.
final class SampleSet implements Finalizable {
  SampleSet._(Pointer<YseDspSampleSet> handle, this.created)
    : _handle = handle {
    _finalizer.attach(this, handle.cast(), detach: this);
  }

  static final _finalizer = NativeFinalizer(
    bindings.addresses.dsp_sample_set_destroy.cast(),
  );

  /// The set called [name], created empty when nobody holds it (and then
  /// [created] is true). An empty name makes a new set with a name of its
  /// own (`polybuffer-` and its id).
  factory SampleSet.named(String name) => using((arena) {
    final created = arena<Int>();
    final h = bindings.dsp_sample_set_acquire(
      name.toNativeUtf8(allocator: arena).cast(),
      created,
    );
    if (h.address == 0) {
      SampleBuffer._checked(nullptr, 'yse_dsp_sample_set_acquire');
    }
    return SampleSet._(h, created.value != 0);
  });

  /// A new handle on the set called [name], or null when nobody holds it.
  static SampleSet? find(String name) => using((arena) {
    final h = bindings.dsp_sample_set_find(
      name.toNativeUtf8(allocator: arena).cast(),
    );
    return h.address == 0 ? null : SampleSet._(h, false);
  });

  /// A new handle on the set whose [id] this is, or null when it no longer
  /// exists.
  static SampleSet? findById(int id) {
    if (id < 0) return null;
    final h = bindings.dsp_sample_set_find_by_id(id);
    return h.address == 0 ? null : SampleSet._(h, false);
  }

  /// The name the buffer at [index] of the set called [setName] has,
  /// without a handle: `setName.index`.
  static String nameOf(String setName, int index) {
    RangeError.checkNotNegative(index, 'index');
    return using((arena) {
      final n = setName.toNativeUtf8(allocator: arena).cast<Char>();
      return fetchString(
        (buf, cap) => bindings.dsp_sample_set_name_of(n, index, buf, cap),
      );
    });
  }

  Pointer<YseDspSampleSet> _handle;

  /// Whether the call that made this handle created the set.
  final bool created;

  /// Internal: the native handle. Throws [StateError] after [dispose].
  Pointer<YseDspSampleSet> get handle {
    final h = _handle;
    if (h.address == 0) {
      throw StateError('SampleSet was used after dispose()');
    }
    return h;
  }

  /// Whether [dispose] has run.
  bool get isDisposed => _handle.address == 0;

  /// Drops this handle's share of the set. Idempotent. The set and its
  /// buffers live on while anything else holds a share.
  void dispose() {
    final h = _handle;
    if (h.address == 0) return;
    _finalizer.detach(this);
    _handle = nullptr;
    bindings.dsp_sample_set_destroy(h);
  }

  /// The set's name.
  String get name => fetchString(
    (buf, cap) => bindings.dsp_sample_set_get_name(handle, buf, cap),
  );

  /// A number no other set in the process has.
  int get id => bindings.dsp_sample_set_get_id(handle);

  /// How many buffers the set holds.
  int get length => bindings.dsp_sample_set_get_count(handle);

  /// Counts the changes to the set (a buffer added, the set cleared).
  int get version => bindings.dsp_sample_set_get_version(handle);

  /// A new handle on the buffer at [index] (from 1), or null past
  /// [length] or for 0. Dispose it on its own.
  SampleBuffer? buffer(int index) {
    if (index < 0) return null;
    final h = bindings.dsp_sample_set_get_buffer(handle, index);
    return h.address == 0 ? null : SampleBuffer._(h, false);
  }

  /// The name of the buffer at [index] (`kit.3`), whether or not the set
  /// holds that many.
  String bufferName(int index) {
    RangeError.checkNotNegative(index, 'index');
    return fetchString(
      (buf, cap) =>
          bindings.dsp_sample_set_get_buffer_name(handle, index, buf, cap),
    );
  }

  /// The name of the file read into the buffer at [index], without its
  /// folder and extension; empty when none was read or there is no such
  /// buffer.
  String shortName(int index) {
    RangeError.checkNotNegative(index, 'index');
    return fetchString(
      (buf, cap) =>
          bindings.dsp_sample_set_get_short_name(handle, index, buf, cap),
    );
  }

  /// The bytes the buffers' samples take.
  int get memoryBytes => bindings.dsp_sample_set_get_memory_bytes(handle);

  /// Reads the sound file at [path] into a new buffer at the end (Max's
  /// `append`) and returns a handle on it. Throws [YseException] when the
  /// file cannot be read; the set is then unchanged.
  SampleBuffer append(String path) => using((arena) {
    final h = bindings.dsp_sample_set_append(
      handle,
      path.toNativeUtf8(allocator: arena).cast(),
    );
    return SampleBuffer._(
      SampleBuffer._checked(h, 'yse_dsp_sample_set_append'),
      true,
    );
  });

  /// Adds a buffer of [ms] milliseconds of silence at the engine rate, in
  /// [channels] channels (at least 1), at the end, and returns a handle on
  /// it.
  SampleBuffer appendEmpty(double ms, {int channels = 1}) => SampleBuffer._(
    SampleBuffer._checked(
      bindings.dsp_sample_set_append_empty(
        handle,
        ms,
        checkUnsigned(channels, 'channels'),
      ),
      'yse_dsp_sample_set_append_empty',
    ),
    true,
  );

  /// Reads every sound file in [folder], in the natural order of their
  /// names, into new buffers at the end. Returns how many were added.
  int readFolder(String folder) => using(
    (arena) => bindings.dsp_sample_set_read_folder(
      handle,
      folder.toNativeUtf8(allocator: arena).cast(),
    ),
  );

  /// Writes every buffer to a file in [folder] (made when missing), as
  /// [format] says. Returns how many files were written.
  int writeToFolder(String folder, {SampleFile format = SampleFile.auto}) =>
      using(
        (arena) => bindings.dsp_sample_set_write_to_folder(
          handle,
          folder.toNativeUtf8(allocator: arena).cast(),
          format.native,
        ),
      );

  /// Empties every buffer and lets go of them; the next one added is
  /// `name.1` again.
  void clear() => checkStatus(bindings.dsp_sample_set_clear(handle), bindings);

  @override
  String toString() =>
      isDisposed ? 'SampleSet(disposed)' : 'SampleSet($name, $length)';
}

/// One claim to read a [SampleBuffer] on a processing loop, Max's
/// `buffer~` read side: every call takes the buffer's current storage,
/// reads it and lets it go before it returns, allocating nothing and taking
/// no lock. Separate calls may see different storage when the buffer
/// changes between them; one call never sees half a change.
///
/// The reader holds a share of the buffer it reads ([setBuffer]), so the
/// buffer lives while the reader does. Unbound, it reads silence. It is
/// also what [PlotData.processBuffer] takes.
///
/// Mirrors the engine's `YSE::DSP::sampleBufferReader`.
final class SampleReader extends DspProcessor with _SampleReaderGenerated {
  /// A reader of [buffer], or an unbound one.
  factory SampleReader([SampleBuffer? buffer]) {
    final h = bindings.dsp_sample_reader_create(buffer?.handle ?? nullptr);
    keepAlive(buffer);
    return SampleReader._(h);
  }

  SampleReader._(Pointer<YseDspProcessor> handle)
    : super.adopt(handle, 'yse_dsp_sample_reader_create');

  /// The shape of the storage this call sees.
  SampleShape get shape {
    final h = handle;
    return using((arena) {
      final out = arena<YseDspSampleShape>();
      bindings.dsp_sample_reader_get_shape(h, out);
      return SampleShape._(out.ref);
    });
  }

  /// Copies [length] samples (by default as many as [output] holds) of
  /// [channel] from frame [start] into [output], all from one storage.
  /// Returns how many: fewer at the end of the buffer, 0 for a channel it
  /// lacks or when unbound.
  int read(int channel, DspBlock output, {int start = 0, int? length}) =>
      bindings.dsp_sample_reader_read(
        handle,
        checkUnsigned(channel, 'channel'),
        checkUnsigned(start, 'start'),
        output.pointer,
        DspBlock.span(length, output),
      );
}

/// One claim to write a [SampleBuffer] in place on a processing loop:
/// every call takes the buffer's current storage, writes into it and lets
/// it go, allocating nothing and taking no lock. Every reader sees a write
/// at once. A write keeps the buffer's shape (what falls outside it is
/// dropped) and does not change its [SampleBuffer.version], but counts in
/// [SampleBuffer.writes]; a change of the buffer made meanwhile wins.
///
/// The writer holds a share of the buffer it writes ([setBuffer]). It also
/// reads, and is what [SampleAccess], [Stutter.copyTo] and [WaveformView]
/// take.
///
/// Mirrors the engine's `YSE::DSP::sampleBufferWriter`.
final class SampleWriter extends DspProcessor with _SampleWriterGenerated {
  /// A writer of [buffer], or an unbound one.
  factory SampleWriter([SampleBuffer? buffer]) {
    final h = bindings.dsp_sample_writer_create(buffer?.handle ?? nullptr);
    keepAlive(buffer);
    return SampleWriter._(h);
  }

  SampleWriter._(Pointer<YseDspProcessor> handle)
    : super.adopt(handle, 'yse_dsp_sample_writer_create');

  /// The shape of the storage this call sees.
  SampleShape get shape {
    final h = handle;
    return using((arena) {
      final out = arena<YseDspSampleShape>();
      bindings.dsp_sample_writer_get_shape(h, out);
      return SampleShape._(out.ref);
    });
  }

  /// Copies [length] samples (by default as many as [output] holds) of
  /// [channel] from frame [start] into [output], all from one storage.
  /// Returns how many: fewer at the end of the buffer, 0 for a channel it
  /// lacks or when unbound.
  int read(int channel, DspBlock output, {int start = 0, int? length}) =>
      bindings.dsp_sample_writer_read(
        handle,
        checkUnsigned(channel, 'channel'),
        checkUnsigned(start, 'start'),
        output.pointer,
        DspBlock.span(length, output),
      );

  /// Writes [length] samples (by default all) of [values] into [channel]
  /// from frame [start]. Returns how many: fewer at the end of the buffer,
  /// 0 for a channel it lacks or when unbound.
  int write(int channel, DspBlock values, {int start = 0, int? length}) =>
      bindings.dsp_sample_writer_write(
        handle,
        checkUnsigned(channel, 'channel'),
        checkUnsigned(start, 'start'),
        values.pointer,
        DspBlock.span(length, values),
      );
}
