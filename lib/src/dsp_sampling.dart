import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'dsp_sample_buffer.dart';
import 'enums.dart'
    show
        GrooveLoop,
        StretchMarkerError,
        StretchMode,
        StretchQuality,
        TableExtend,
        TableInterp,
        TableMode,
        TableTrigger,
        WaveInterp,
        WaveformMode,
        WaveformMouse,
        WaveformOutput,
        WaveformSnap,
        WaveformUnit;
import 'exception.dart';
import 'library.dart';

part 'dsp_sampling.g.dart';

// The processors that read and write shared sample buffers
// (yse_dsp_sampling.h, #123): index access, table and transfer lookups, a
// wave reader, a FIR filter with taps from a buffer, a stutter, a recorder,
// two players, an offline time stretch and a waveform display's state. The
// plain accessors come from dsp_sampling.g.dart
// (tool/gen_dsp_processors.dart); this file holds the constructors, the
// calls over several channels, the calls that take a sample reader or
// writer, the time stretch's markers and renders, and the waveform view's
// calls that report what they changed.
//
// A processor that reads or writes a buffer block after block BINDS it
// (setBuffer, generated): it takes a share of its own, so it goes on with
// the buffer after every SampleBuffer handle on it is disposed. A call that
// touches a buffer once (SampleAccess, Stutter.copyTo, WaveformView.mouse)
// takes a SampleReader or SampleWriter for that call and holds nothing.
//
// Several channels cross as lists of blocks: output k is the processor's
// output k; a null entry is not written, and an entry past the processor's
// channels is written as silence. A null input reads as silence. The native
// arrays of block addresses (DspBlockTable) are allocated once per
// processor, so a call allocates nothing.

/// The calls over a list of output channels, with the table allocated once.
base mixin _Outputs on DspProcessor {
  final _outputs = DspBlockTable();

  /// [length], or the shortest of [blocks] and [outputs].
  int _span(int? length, List<DspBlock?> blocks, List<DspBlock?> outputs) =>
      checkUnsigned(
        length ?? DspBlockTable.shortest([...blocks, ...outputs], 0),
        'length',
      );

  int _processOutputs(
    List<DspBlock?> outputs,
    int length,
    int Function(Pointer<Pointer<Float>> outputs, int count) call,
  ) {
    final table = _outputs;
    final written = call(
      table.fill(outputs, length, 'outputs'),
      outputs.length,
    );
    // The table holds raw addresses: keep the blocks reachable until the
    // native call has returned.
    keepAlive(outputs);
    return written;
  }
}

/// One sample at a time at an index of a [SampleBuffer], read and written
/// through a [SampleWriter] given to each call: Max's `peek~`.
///
/// Mirrors the engine's `YSE::DSP::sampleAccess`.
final class SampleAccess extends DspProcessor with _SampleAccessGenerated {
  /// An accessor of channel 0, clipping what it writes.
  SampleAccess()
    : super.adopt(
        bindings.dsp_sample_access_create(),
        'yse_dsp_sample_access_create',
      );

  /// The sample at [index] of the [channel], through [writer]; null outside
  /// the buffer.
  double? read(SampleWriter writer, int index) {
    final h = handle;
    return using((arena) {
      final out = arena<Float>();
      final ok = bindings.dsp_sample_access_read(h, writer.handle, index, out);
      return ok == 0 ? null : out.value;
    });
  }

  /// Writes [value] at [index] of the [channel] through [writer], limited
  /// to -1 .. 1 first when [clip] is on. False, writing nothing, outside
  /// the buffer.
  bool write(SampleWriter writer, int index, double value) =>
      bindings.dsp_sample_access_write(handle, writer.handle, index, value) !=
      0;
}

/// Writes a signal into a [SampleBuffer] at the indexes another signal
/// gives: Max's `poke~`.
///
/// Mirrors the engine's `YSE::DSP::sampleIndexWriter`.
final class SampleIndexWriter extends DspProcessor
    with _SampleIndexWriterGenerated {
  /// An unbound writer of channel 0.
  SampleIndexWriter()
    : super.adopt(
        bindings.dsp_sample_index_writer_create(),
        'yse_dsp_sample_index_writer_create',
      );

  /// Writes sample i of [values] at the frame sample i of [indexes] gives
  /// (truncated; below 0, NaN or past the end writes nothing), for
  /// [length] samples (by default as many as [values] holds). Returns how
  /// many samples were written.
  int process(DspBlock values, DspBlock indexes, {int? length}) {
    final n = DspBlock.span(length, values);
    DspBlock.check(n, indexes, 'indexes');
    return bindings.dsp_sample_index_writer_process(
      handle,
      values.pointer,
      indexes.pointer,
      n,
    );
  }

  /// [process] with one constant [value] at the per-sample [indexes].
  int processValue(double value, DspBlock indexes, {int? length}) {
    final n = DspBlock.span(length, indexes);
    return bindings.dsp_sample_index_writer_process_value(
      handle,
      value,
      indexes.pointer,
      n,
    );
  }

  /// [process] with per-sample [values] at one [index]: each engine block
  /// of 128 samples writes its last value, so the call leaves the last of
  /// [values] there.
  int processIndex(DspBlock values, double index, {int? length}) {
    final n = DspBlock.span(length, values);
    return bindings.dsp_sample_index_writer_process_index(
      handle,
      values.pointer,
      index,
      n,
    );
  }

  /// Writes [value] at [index]. False when nothing was written.
  bool write(double value, double index) =>
      bindings.dsp_sample_index_writer_write(handle, value, index) != 0;
}

/// Reads a [SampleBuffer] at the indexes a signal gives: Max's `index~`.
///
/// Mirrors the engine's `YSE::DSP::sampleIndexReader`.
final class SampleIndexReader extends DspProcessor
    with _SampleIndexReaderGenerated {
  /// An unbound reader of channel 0.
  SampleIndexReader()
    : super.adopt(
        bindings.dsp_sample_index_reader_create(),
        'yse_dsp_sample_index_reader_create',
      );
}

/// A [SampleBuffer] as a table at signal rate, read by index, stepped by
/// triggers or drawn at random in proportion to its values: Max's
/// `table`, at signal rate.
///
/// Mirrors the engine's `YSE::DSP::tableLookup`.
final class TableLookup extends DspProcessor with _TableLookupGenerated {
  /// An unbound lookup of channel 0, [TableMode.lookup], no interpolation,
  /// 0 outside the table.
  TableLookup()
    : super.adopt(
        bindings.dsp_table_lookup_create(),
        'yse_dsp_table_lookup_create',
      );
}

/// A [SampleBuffer] as a transfer function: an input in -1 .. 1 reads the
/// table from [offset] to [size], for waveshaping. Max's `lookup~`.
///
/// Mirrors the engine's `YSE::DSP::transferLookup`.
final class TransferLookup extends DspProcessor with _TransferLookupGenerated {
  /// An unbound lookup of channel 0, a table of 512 frames.
  TransferLookup()
    : super.adopt(
        bindings.dsp_transfer_lookup_create(),
        'yse_dsp_transfer_lookup_create',
      );
}

/// A region of a [SampleBuffer] read as one cycle at the phases a signal
/// gives (a [Phasor] output), optionally cut into rows a second phase picks
/// from: wavetable synthesis from a buffer. Max's `wave~` and `2d.wave~`.
///
/// Mirrors the engine's `YSE::DSP::waveReader`.
final class WaveReader extends DspProcessor
    with _WaveReaderGenerated, _Outputs {
  /// An unbound reader with [channels] outputs (1 .. 64, held there),
  /// output k reading buffer channel k.
  WaveReader({int channels = 1})
    : super.adopt(
        bindings.dsp_wave_reader_create(checkUnsigned(channels, 'channels')),
        'yse_dsp_wave_reader_create',
      );

  /// Reads [length] samples at the phases of [phase] (by default as many
  /// as it holds), in the first row, into [outputs]. Returns the number of
  /// samples written.
  int process(DspBlock phase, List<DspBlock?> outputs, {int? length}) {
    final n = DspBlock.span(length, phase);
    return _processOutputs(
      outputs,
      n,
      (outs, count) => bindings.dsp_wave_reader_process(
        handle,
        phase.pointer,
        outs,
        count,
        n,
      ),
    );
  }

  /// [process] in the rows [rowPhase] (0 .. 1) picks, sample by sample.
  int processRows(
    DspBlock phase,
    DspBlock rowPhase,
    List<DspBlock?> outputs, {
    int? length,
  }) {
    final n = DspBlock.span(length, phase);
    DspBlock.check(n, rowPhase, 'rowPhase');
    return _processOutputs(
      outputs,
      n,
      (outs, count) => bindings.dsp_wave_reader_process_rows(
        handle,
        phase.pointer,
        rowPhase.pointer,
        outs,
        count,
        n,
      ),
    );
  }
}

/// A FIR filter whose taps are read from a [SampleBuffer] at the start of
/// every block: convolution with a short kernel the host or a patch can
/// change while it runs. Max's `buffir~`.
///
/// Mirrors the engine's `YSE::DSP::firFilter`.
final class FirFilter extends DspProcessor with _FirFilterGenerated {
  /// An unbound filter of no taps (silence until [size] is set).
  FirFilter()
    : super.adopt(
        bindings.dsp_fir_filter_create(),
        'yse_dsp_fir_filter_create',
      );
}

/// Records its input all the time and, on a trigger, copies the last
/// [size] samples into a fragment its outputs replay at the phases they
/// are given: stutter and glitch effects. Max's `stutter~`.
///
/// Mirrors the engine's `YSE::DSP::stutter`.
final class Stutter extends DspProcessor with _StutterGenerated, _Outputs {
  /// A stutter with a record buffer of [capacity] samples (1 .. 4194304)
  /// and [outputs] outputs and phases (1 .. 30), both held in range.
  /// Allocates the record buffer.
  Stutter({int capacity = 88200, int outputs = 1})
    : super.adopt(
        bindings.dsp_stutter_create(
          checkUnsigned(capacity, 'capacity'),
          checkUnsigned(outputs, 'outputs'),
        ),
        'yse_dsp_stutter_create',
      );

  final _phases = DspBlockTable();

  /// Records [length] samples of [input] (by default all of it), tests
  /// [trigger] for edges (none without it), and plays output k at the
  /// phases of `phases[k]` (0 .. 1 over the fragment; a null entry, or one
  /// past the list, reads phase 0) into `outputs[k]`. Returns the number of
  /// samples written.
  int process(
    DspBlock input,
    List<DspBlock?> outputs, {
    DspBlock? trigger,
    List<DspBlock?> phases = const [],
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final phaseTable = _phases;
    final written = _processOutputs(
      outputs,
      n,
      (outs, count) => bindings.dsp_stutter_process(
        handle,
        input.pointer,
        DspBlock.optional(n, trigger, 'trigger'),
        phaseTable.fill(phases, n, 'phases'),
        phases.length,
        outs,
        count,
        n,
      ),
    );
    keepAlive(trigger);
    keepAlive(phases);
    return written;
  }

  /// [process] with one [phase] for every output (phase 0 without it).
  int processPhase(
    DspBlock input,
    List<DspBlock?> outputs, {
    DspBlock? trigger,
    DspBlock? phase,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    final written = _processOutputs(
      outputs,
      n,
      (outs, count) => bindings.dsp_stutter_process_phase(
        handle,
        input.pointer,
        DspBlock.optional(n, trigger, 'trigger'),
        DspBlock.optional(n, phase, 'phase'),
        outs,
        count,
        n,
      ),
    );
    keepAlive(trigger);
    keepAlive(phase);
    return written;
  }

  /// Writes the fragment into [channel] from [frame] through [writer]
  /// (Max's `setbuf`). Returns how many samples were written.
  int copyTo(SampleWriter writer, {int channel = 0, int frame = 0}) =>
      bindings.dsp_stutter_copy_to(
        handle,
        writer.handle,
        checkUnsigned(channel, 'channel'),
        checkUnsigned(frame, 'frame'),
      );
}

/// Records signals into a [SampleBuffer] between loop points, once or in
/// a loop, with a sync signal that ramps from 0 to 1 over the recording:
/// live looping and sampling. Max's `record~`.
///
/// Mirrors the engine's `YSE::DSP::bufferRecorder`.
final class BufferRecorder extends DspProcessor with _BufferRecorderGenerated {
  /// An unbound recorder, stopped, over the whole buffer.
  BufferRecorder()
    : super.adopt(
        bindings.dsp_buffer_recorder_create(),
        'yse_dsp_buffer_recorder_create',
      );

  final _inputs = DspBlockTable();

  /// The loop points in frames of the bound buffer, as the next block uses
  /// them.
  ({int start, int end}) get region {
    final h = handle;
    return using((arena) {
      final start = arena<UnsignedInt>();
      final end = arena<UnsignedInt>();
      bindings.dsp_buffer_recorder_get_region(h, start, end);
      return (start: start.value, end: end.value);
    });
  }

  /// Records [length] samples of [inputs] (by default the shortest), input
  /// i into buffer channel i (a null entry records silence; inputs past 64
  /// are dropped). [sync] gets the sync signal. Returns the number of
  /// samples taken.
  int processChannels(List<DspBlock?> inputs, {DspBlock? sync, int? length}) {
    final n = checkUnsigned(
      length ?? DspBlockTable.shortest([...inputs, sync], 0),
      'length',
    );
    final table = _inputs;
    final written = bindings.dsp_buffer_recorder_process_channels(
      handle,
      table.fill(inputs, n, 'inputs'),
      inputs.length,
      DspBlock.optional(n, sync, 'sync'),
      n,
    );
    keepAlive(inputs);
    keepAlive(sync);
    return written;
  }
}

/// Plays a [SampleBuffer] from a start to an end point at normal speed or
/// over a given time, forward or backward, once or in a loop, or at the
/// positions a signal gives. Max's `play~`.
///
/// Mirrors the engine's `YSE::DSP::bufferPlayer`.
final class BufferPlayer extends DspProcessor
    with _BufferPlayerGenerated, _Outputs {
  /// A stopped, unbound player with [channels] outputs (1 .. 64, held
  /// there), output k playing buffer channel k.
  BufferPlayer({int channels = 1})
    : super.adopt(
        bindings.dsp_buffer_player_create(checkUnsigned(channels, 'channels')),
        'yse_dsp_buffer_player_create',
      );

  /// Plays from [startMs] to [endMs] (below 0, the default: the end of the
  /// buffer) over [durationMs] (0 or below, the default: at normal speed).
  /// An end before the start plays backward.
  void start({double startMs = 0, double endMs = -1, double durationMs = 0}) =>
      bindings.dsp_buffer_player_start(handle, startMs, endMs, durationMs);

  /// Plays [length] samples on its own into [outputs] (by default as many
  /// as the shortest holds). Returns the number of samples written.
  int process(List<DspBlock?> outputs, {int? length}) {
    final n = _span(length, const [], outputs);
    return _processOutputs(
      outputs,
      n,
      (outs, count) =>
          bindings.dsp_buffer_player_process(handle, outs, count, n),
    );
  }

  /// Plays [length] samples at the positions of [positionsMs] (ms into the
  /// buffer; by default as many as it holds) into [outputs]. Playback on
  /// its own neither moves nor ends meanwhile.
  int processPositions(
    DspBlock positionsMs,
    List<DspBlock?> outputs, {
    int? length,
  }) {
    final n = DspBlock.span(length, positionsMs);
    return _processOutputs(
      outputs,
      n,
      (outs, count) => bindings.dsp_buffer_player_process_positions(
        handle,
        positionsMs.pointer,
        outs,
        count,
        n,
      ),
    );
  }
}

/// Plays a [SampleBuffer] at the speed of a signal, forward or backward,
/// between loop points it can loop or swing back and forth over, with a
/// sync signal that ramps from 0 to 1 over the loop: a sampler voice.
/// Max's `groove~`, and with [processPhase] `phasegroove~`.
///
/// Mirrors the engine's `YSE::DSP::groovePlayer`.
final class GroovePlayer extends DspProcessor
    with _GroovePlayerGenerated, _Outputs {
  /// An unbound player at position 0 with [channels] outputs (1 .. 64,
  /// held there), playing as soon as its speed is not 0.
  GroovePlayer({int channels = 1})
    : super.adopt(
        bindings.dsp_groove_player_create(checkUnsigned(channels, 'channels')),
        'yse_dsp_groove_player_create',
      );

  int _grooved(
    List<DspBlock?> outputs,
    DspBlock? sync,
    int n,
    int Function(Pointer<Pointer<Float>> outs, int count, Pointer<Float> sync)
    call,
  ) {
    final written = _processOutputs(
      outputs,
      n,
      (outs, count) => call(outs, count, DspBlock.optional(n, sync, 'sync')),
    );
    keepAlive(sync);
    return written;
  }

  /// Plays [length] samples at the speeds of [speed] (1 is normal speed,
  /// negative backward; by default as many as it holds) into [outputs], and
  /// the sync signal (0 .. 1 over the loop) into [sync]. Returns the number
  /// of samples written.
  int process(
    DspBlock speed,
    List<DspBlock?> outputs, {
    DspBlock? sync,
    int? length,
  }) {
    final n = DspBlock.span(length, speed);
    return _grooved(
      outputs,
      sync,
      n,
      (outs, count, s) => bindings.dsp_groove_player_process(
        handle,
        speed.pointer,
        outs,
        count,
        s,
        n,
      ),
    );
  }

  /// [process] at the constant [speed]; [length] is by default the
  /// shortest of [outputs] and [sync].
  int processSpeed(
    double speed,
    List<DspBlock?> outputs, {
    DspBlock? sync,
    int? length,
  }) {
    final n = _span(length, [sync], outputs);
    return _grooved(
      outputs,
      sync,
      n,
      (outs, count, s) => bindings.dsp_groove_player_process_speed(
        handle,
        speed,
        outs,
        count,
        s,
        n,
      ),
    );
  }

  /// Plays [length] samples read where [phases] says, as a fraction of the
  /// loop (Max's `phasegroove~`; by default as many as it holds).
  int processPhase(
    DspBlock phases,
    List<DspBlock?> outputs, {
    DspBlock? sync,
    int? length,
  }) {
    final n = DspBlock.span(length, phases);
    return _grooved(
      outputs,
      sync,
      n,
      (outs, count, s) => bindings.dsp_groove_player_process_phase(
        handle,
        phases.pointer,
        outs,
        count,
        s,
        n,
      ),
    );
  }

  /// [processPhase] at the constant phase [at]: holds the sample there.
  int processPhaseValue(
    double at,
    List<DspBlock?> outputs, {
    DspBlock? sync,
    int? length,
  }) {
    final n = _span(length, [sync], outputs);
    return _grooved(
      outputs,
      sync,
      n,
      (outs, count, s) => bindings.dsp_groove_player_process_phase_value(
        handle,
        at,
        outs,
        count,
        s,
        n,
      ),
    );
  }
}

/// One point of a [TimeStretch]'s time map: source frame [source] lands on
/// result frame [destination], and the pitch is [pitch] times the original
/// up to the next marker (0: the stretch's own [TimeStretch.pitch]).
/// Frames at the buffer's own rate.
final class StretchMarker {
  /// A marker.
  const StretchMarker(this.source, this.destination, {this.pitch = 0});

  /// The source frame.
  final double source;

  /// The result frame [source] lands on.
  final double destination;

  /// The pitch factor up to the next marker; 0 for the stretch's own.
  final double pitch;

  @override
  bool operator ==(Object other) =>
      other is StretchMarker &&
      other.source == source &&
      other.destination == destination &&
      other.pitch == pitch;

  @override
  int get hashCode => Object.hash(source, destination, pitch);

  @override
  String toString() => 'StretchMarker($source -> $destination, pitch: $pitch)';
}

/// Offline time stretching and pitch shifting of whole buffers: longer or
/// shorter without a change of pitch, or another pitch without a change of
/// length, by one factor or a time map of [StretchMarker]s. Max's
/// `stretch~`.
///
/// The settings are plain values. [render] and [process] allocate and run
/// as long as the audio is long: call them on a worker isolate or off any
/// real-time loop, never in an audio callback. Their `onProgress` callback
/// is called on the calling isolate, during the call, with the share done
/// (0 .. 1); it returns false to stop.
///
/// Mirrors the engine's `YSE::DSP::timeStretch`.
final class TimeStretch extends DspProcessor with _TimeStretchGenerated {
  /// A stretch of factor 1 and pitch 1, [StretchQuality.better].
  TimeStretch()
    : super.adopt(
        bindings.dsp_time_stretch_create(),
        'yse_dsp_time_stretch_create',
      );

  /// The shortest [stretch]: 0.0625.
  static const double minStretch = 0.0625;

  /// The longest [stretch]: 16.
  static const double maxStretch = 16;

  /// The lowest [pitch]: 0.25.
  static const double minPitch = 0.25;

  /// The highest [pitch]: 4.
  static const double maxPitch = 4;

  /// [error] in words, for a log line.
  static String describe(StretchMarkerError error) => bindings
      .dsp_time_stretch_describe(error.native)
      .cast<Utf8>()
      .toDartString();

  /// Uses [markers] as the time map instead of the one [stretch] factor,
  /// in source order; an empty list clears it.
  ///
  /// Returns null when applied. When a marker breaks a rule the list is
  /// refused, the markers stay as they were, and the result says why and
  /// at which marker. Throws [YseException] when out of memory.
  ({StretchMarkerError error, int index})? setMarkers(
    List<StretchMarker> markers,
  ) {
    final h = handle;
    return using((arena) {
      final native = arena<YseDspStretchMarker>(
        markers.isEmpty ? 1 : markers.length,
      );
      for (var i = 0; i < markers.length; i++) {
        native[i]
          ..source = markers[i].source
          ..destination = markers[i].destination
          ..pitch = markers[i].pitch;
      }
      final error = arena<UnsignedInt>();
      final at = arena<Size>();
      final ok = bindings.dsp_time_stretch_set_markers(
        h,
        native,
        markers.length,
        error,
        at,
      );
      if (ok != 0) return null;
      final reason = StretchMarkerError.fromNative(
        YseDspStretchMarkerError.fromValue(error.value),
      );
      if (reason == StretchMarkerError.ok) {
        checkStatus(YseStatus.YSE_ERR_EXCEPTION, bindings);
      }
      return (error: reason, index: at.value);
    });
  }

  /// The time map; empty when the one [stretch] factor applies.
  List<StretchMarker> get markers {
    final h = handle;
    final size = bindings.dsp_time_stretch_get_markers(h, nullptr, 0);
    if (size == 0) return const [];
    return using((arena) {
      final out = arena<YseDspStretchMarker>(size);
      final n = bindings.dsp_time_stretch_get_markers(h, out, size);
      return [
        for (var i = 0; i < (n < size ? n : size); i++)
          StretchMarker(out[i].source, out[i].destination, pitch: out[i].pitch),
      ];
    });
  }

  /// Runs [body] with a native progress callback that calls [onProgress],
  /// or none; rethrows what [onProgress] threw, after the call.
  T _withProgress<T>(
    bool Function(double done)? onProgress,
    T Function(
      Pointer<NativeFunction<Int Function(Float, Pointer<Void>)>> callback,
      bool Function() stopped,
    )
    body,
  ) {
    if (onProgress == null) return body(nullptr, () => false);
    Object? error;
    StackTrace? trace;
    var stopped = false;
    final callable =
        NativeCallable<Int Function(Float, Pointer<Void>)>.isolateLocal((
          double done,
          Pointer<Void> _,
        ) {
          if (error != null) return 0;
          try {
            if (onProgress(done)) return 1;
          } catch (e, s) {
            error = e;
            trace = s;
          }
          stopped = true;
          return 0;
        }, exceptionalReturn: 0);
    try {
      final result = body(callable.nativeFunction, () => stopped);
      if (error != null) Error.throwWithStackTrace(error!, trace!);
      return result;
    } finally {
      callable.close();
    }
  }

  /// Stretches one channel: [frames] samples of [input] (by default all
  /// of it) at [rate] Hz, the result into [output] up to its length.
  ///
  /// Returns the result's full length ([outputFrames]), which may be more
  /// than [output] holds (the rest is dropped), or 0 when there is no input
  /// or [onProgress] stopped it (nothing written then). Throws
  /// [YseException] when the stretch failed.
  int render(
    DspBlock input,
    DspBlock output, {
    required double rate,
    int? frames,
    bool Function(double done)? onProgress,
  }) {
    final n = DspBlock.span(frames, input);
    final h = handle;
    final b = bindings;
    return _withProgress(onProgress, (callback, stopped) {
      b.clear_last_error();
      final r = b.dsp_time_stretch_render(
        h,
        input.pointer,
        n,
        rate,
        output.pointer,
        output.length,
        callback,
        nullptr,
      );
      if (r == 0 && n > 0 && !stopped()) {
        final cstr = b.last_error();
        if (cstr.address != 0 && cstr.cast<Utf8>().toDartString().isNotEmpty) {
          checkStatus(YseStatus.YSE_ERR_EXCEPTION, b);
        }
      }
      return r;
    });
  }

  /// Stretches every channel of [source] into [target] in one change (they
  /// may be the same buffer): readers of the target hear the old samples
  /// until the new ones are published, never a mix.
  ///
  /// Returns false when [onProgress] stopped it, leaving [target] as it
  /// was. Throws [YseException] for an empty source or another failure.
  bool process(
    SampleBuffer source,
    SampleBuffer target, {
    bool Function(double done)? onProgress,
  }) {
    final h = handle;
    final s = source.handle;
    final t = target.handle;
    return _withProgress(onProgress, (callback, stopped) {
      final status = bindings.dsp_time_stretch_process(
        h,
        s,
        t,
        callback,
        nullptr,
      );
      if (status != YseStatus.YSE_OK && stopped()) {
        bindings.clear_last_error();
        return false;
      }
      checkStatus(status, bindings);
      return true;
    });
  }
}

/// What a [WaveformView] call changed, and so what a display should
/// report and redraw.
final class WaveformEvent {
  WaveformEvent._(YseDspWaveformEvent e)
    : display = e.display != 0,
      selection = e.selection != 0,
      link = e.link != 0,
      mouse = e.mouse != 0,
      edited = e.edited != 0,
      tempo = e.tempo != 0,
      x = e.x,
      y = e.y,
      state = WaveformMouse.fromNative(e.state);

  /// Report the display start and length.
  final bool display;

  /// Report the selection start and end.
  final bool selection;

  /// Report all four together, as a linked view does.
  final bool link;

  /// Report the mouse ([x], [y] and [state]).
  final bool mouse;

  /// Samples were written ([WaveformMode.draw]).
  final bool edited;

  /// The tempo changed.
  final bool tempo;

  /// The mouse across the display, 0 .. 1.
  final double x;

  /// The amplitude under the mouse.
  final double y;

  /// The mouse state.
  final WaveformMouse state;

  @override
  String toString() {
    final what = [
      if (display) 'display',
      if (selection) 'selection',
      if (link) 'link',
      if (mouse) 'mouse',
      if (edited) 'edited',
      if (tempo) 'tempo',
    ];
    return 'WaveformEvent(${what.join(', ')})';
  }
}

/// The state behind a waveform display, Max's `waveform~`: the part of a
/// buffer shown, a selection made with the mouse, a grid and a play line,
/// and drawing into the buffer. The host draws; this keeps the state and
/// says, after every call that may change what is shown, what changed
/// ([WaveformEvent]). Times are milliseconds at the buffer's own rate.
///
/// [setShape] gives the buffer's length and rate; a [SampleWriter] passed
/// to [mouse] gives them too, and is what [WaveformMode.draw] writes and a
/// [WaveformSnap.zero] snap reads. Nothing allocates.
///
/// Mirrors the engine's `YSE::DSP::waveformView`.
final class WaveformView extends DspProcessor with _WaveformViewGenerated {
  /// A view of an empty buffer: the whole of it shown, no selection,
  /// [WaveformMode.select].
  WaveformView()
    : super.adopt(
        bindings.dsp_waveform_view_create(),
        'yse_dsp_waveform_view_create',
      );

  WaveformEvent _event(
    int Function(Pointer<YseDspProcessor> h, Pointer<YseDspWaveformEvent> e)
    call,
  ) {
    final h = handle;
    return using((arena) {
      final e = arena<YseDspWaveformEvent>();
      call(h, e);
      return WaveformEvent._(e.ref);
    });
  }

  /// Shows the buffer from [ms] on.
  WaveformEvent setDisplayStart(double ms) =>
      _event((h, e) => bindings.dsp_waveform_view_set_display_start(h, ms, e));

  /// Shows [ms] of the buffer; 0 or less shows the whole buffer.
  WaveformEvent setDisplayLength(double ms) =>
      _event((h, e) => bindings.dsp_waveform_view_set_display_length(h, ms, e));

  /// Moves the start of the selection to [ms].
  WaveformEvent setSelectionStart(double ms) => _event(
    (h, e) => bindings.dsp_waveform_view_set_selection_start(h, ms, e),
  );

  /// Moves the end of the selection to [ms].
  WaveformEvent setSelectionEnd(double ms) =>
      _event((h, e) => bindings.dsp_waveform_view_set_selection_end(h, ms, e));

  /// Sets the display and the selection together, as a linked view reports
  /// them; one left out stays as it is.
  WaveformEvent link({
    double? start,
    double? length,
    double? selectionStart,
    double? selectionEnd,
  }) => _event(
    (h, e) => bindings.dsp_waveform_view_link(
      h,
      start ?? double.nan,
      length ?? double.nan,
      selectionStart ?? double.nan,
      selectionEnd ?? double.nan,
      e,
    ),
  );

  /// Shows the whole buffer from 0, with an empty selection at 0.
  WaveformEvent reset() =>
      _event((h, e) => bindings.dsp_waveform_view_reset(h, e));

  /// Swaps the selection with the one before its last change.
  WaveformEvent undo() =>
      _event((h, e) => bindings.dsp_waveform_view_undo(h, e));

  /// Sets the tempo that makes the selection one bar; the [unit] becomes
  /// [WaveformUnit.bpm].
  WaveformEvent fitTempo() =>
      _event((h, e) => bindings.dsp_waveform_view_fit_tempo(h, e));

  /// One mouse event at [x] across the display (0 .. 1) and [y] up it
  /// (-1 .. 1), doing what [mode] says. [writer], a writer of the buffer
  /// shown, gives its shape, is what [WaveformMode.draw] writes and what a
  /// [WaveformSnap.zero] snap reads.
  WaveformEvent mouse(
    double x,
    double y,
    WaveformMouse state, {
    SampleWriter? writer,
  }) {
    final w = writer?.handle ?? nullptr;
    final event = _event(
      (h, e) => bindings.dsp_waveform_view_mouse(h, x, y, state.native, w, e),
    );
    keepAlive(writer);
    return event;
  }

  /// Shows the play line at [position], counted in [lineUnit]; negative or
  /// NaN hides it.
  void setLine(double position) =>
      bindings.dsp_waveform_view_set_line(handle, position);

  /// The play line in ms; -1 when hidden.
  double get line => bindings.dsp_waveform_view_get_line(handle);

  /// [ms] snapped as [snap] says and held within the buffer; a
  /// [WaveformSnap.zero] snap reads [writer].
  double snapped(double ms, {SampleWriter? writer}) {
    final r = bindings.dsp_waveform_view_snapped(
      handle,
      ms,
      writer?.handle ?? nullptr,
    );
    keepAlive(writer);
    return r;
  }
}
