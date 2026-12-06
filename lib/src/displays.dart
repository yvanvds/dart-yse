// What the engine's display objects publish for a host to draw (#115): the
// meters, the oscilloscope, the spectrum analyser, the plot, the signal
// number box and the waveform view. The patcher objects (`~meter`, `~scope`,
// ...) hand their state over as a GUI value, a line of space-separated
// numbers; the decoders here turn one such line into a value class, reading
// the bytes the engine wrote without building a Dart string or splitting it.
//
// The value classes do not depend on where the numbers came from, so the
// standalone analysis processors (levelMeter, scopeCapture,
// spectrumAnalyzer, plotData) can produce the same ones.

import 'dart:typed_data';

import 'enums.dart';

/// What a peak meter (`~meter`) or an RMS level meter (`~levelmeter`)
/// shows.
///
/// Read from a patcher with [PHandle.readMeter] or [PHandle.readLevelMeter].
final class MeterState {
  /// A reading of [level], [heldPeak] and [clip].
  const MeterState({
    required this.level,
    required this.heldPeak,
    required this.clip,
  });

  /// The level. For a `~meter` the peak amplitude of the last update
  /// interval (1 is 0 dBFS); for a `~levelmeter` the RMS reading in dB
  /// relative to its offset, -200 for silence.
  final double level;

  /// The highest [level] within the hold time, in the same unit.
  final double heldPeak;

  /// Whether a sample went above 1 in magnitude since the last `clear`.
  final bool clip;

  @override
  bool operator ==(Object other) =>
      other is MeterState &&
      other.level == level &&
      other.heldPeak == heldPeak &&
      other.clip == clip;

  @override
  int get hashCode => Object.hash(level, heldPeak, clip);

  @override
  String toString() =>
      'MeterState(level: $level, heldPeak: $heldPeak, clip: $clip)';
}

/// What a grid of level meters (`~gridmeter`) shows: a brightness and a
/// mute state per cell, one cell per signal inlet.
///
/// Read from a patcher with [PHandle.readGridMeter].
final class GridMeterState {
  /// A grid of [levels] and [muted] states, one each per cell.
  GridMeterState({required this.levels, required this.muted})
    : assert(levels.length == muted.length);

  /// Each cell's brightness: 0 at the bottom of the meter's range
  /// (`-range` dB), 1 at 0 dB, above 1 when the signal is louder than
  /// 0 dB.
  final Float32List levels;

  /// Each cell's mute state, `true` for muted.
  final List<bool> muted;

  /// How many cells the grid has.
  int get cells => levels.length;

  @override
  String toString() => 'GridMeterState(levels: $levels, muted: $muted)';
}

/// What a signal number box (`~number`) shows.
///
/// Read from a patcher with [PHandle.readSignalNumber].
final class SignalNumberState {
  /// A reading of the number box.
  const SignalNumberState({
    required this.value,
    required this.monitoring,
    required this.canOutput,
    required this.canMonitor,
  });

  /// The number shown: the monitored sample in monitor mode, the last
  /// number sent in output mode.
  final double value;

  /// `true` in monitor mode (the box shows a sample of its input signal),
  /// `false` in output mode (it shows the number it sends out).
  final bool monitoring;

  /// Whether output mode is allowed (`allow` 1 or 3).
  final bool canOutput;

  /// Whether monitor mode is allowed (`allow` 2 or 3).
  final bool canMonitor;

  @override
  bool operator ==(Object other) =>
      other is SignalNumberState &&
      other.value == value &&
      other.monitoring == monitoring &&
      other.canOutput == canOutput &&
      other.canMonitor == canMonitor;

  @override
  int get hashCode => Object.hash(value, monitoring, canOutput, canMonitor);

  @override
  String toString() =>
      'SignalNumberState(value: $value, monitoring: $monitoring, '
      'canOutput: $canOutput, canMonitor: $canMonitor)';
}

/// One finished oscilloscope trace (`~scope`).
///
/// A trace is [points] points, each a pair: in [ScopeMode.waveform] the
/// minimum and maximum of the samples the point stands for, in
/// [ScopeMode.xy] the X sample and the Y sample beside it. [first] and
/// [second] hold the two halves of every pair; [mins] / [maxs] and [xs] /
/// [ys] are the same lists under the names that fit the mode.
///
/// Before the first trace finishes, [traceNumber] is 0 and the trace has
/// no points ([isEmpty]).
///
/// Read from a patcher with [PHandle.readScope], or from a standalone
/// `dsp.ScopeCapture` (`package:yse/dsp.dart`).
final class ScopeTrace {
  /// A trace of `first.length` points.
  ScopeTrace({
    required this.mode,
    required this.traceNumber,
    required this.first,
    required this.second,
  }) : assert(first.length == second.length);

  /// What the points hold.
  final ScopeMode mode;

  /// Counts the traces the scope has finished, from 1; 0 before the first.
  /// A host that sees the same number twice is looking at the same trace.
  final int traceNumber;

  /// The first value of every point: the minimum, or X.
  final Float32List first;

  /// The second value of every point: the maximum, or Y.
  final Float32List second;

  /// How many points the trace has.
  int get points => first.length;

  /// Whether this is the empty trace a scope reports before its first.
  bool get isEmpty => traceNumber == 0;

  /// [first], named for [ScopeMode.waveform]: each point's minimum.
  Float32List get mins => first;

  /// [second], named for [ScopeMode.waveform]: each point's maximum.
  Float32List get maxs => second;

  /// [first], named for [ScopeMode.xy]: each point's X.
  Float32List get xs => first;

  /// [second], named for [ScopeMode.xy]: each point's Y.
  Float32List get ys => second;

  @override
  String toString() =>
      'ScopeTrace(mode: ${mode.name}, traceNumber: $traceNumber, '
      'points: $points)';
}

/// One spectrum analyser frame (`~spectroscope`).
///
/// [bins] holds `fftSize / 2 + 1` values, DC first; bin `j` is
/// [binFrequency]`(j)` Hz. Before the first frame finishes, [frameNumber]
/// is 0 and there are no bins ([isEmpty]).
///
/// Read from a patcher with [PHandle.readSpectrum], or from a standalone
/// `dsp.SpectrumAnalyzer` (`package:yse/dsp.dart`).
final class SpectrumFrame {
  /// A frame of `bins.length` bins.
  SpectrumFrame({
    required this.mode,
    required this.fftSize,
    required this.frameNumber,
    required this.sampleRate,
    required this.bins,
  });

  /// What the bins hold.
  final SpectrumMode mode;

  /// The FFT size the frame was taken with.
  final int fftSize;

  /// Counts the frames the analyser has finished, from 1; 0 before the
  /// first. A sonogram that draws one column per frame can tell from the
  /// jump how many it missed.
  final int frameNumber;

  /// The sample rate the frame was taken at, in Hz.
  final int sampleRate;

  /// One amplitude (or phase, in radians) per bin, DC first.
  final Float32List bins;

  /// Whether this is the empty frame an analyser reports before its first.
  bool get isEmpty => frameNumber == 0;

  /// The frequency of bin [bin] in Hz: `bin * sampleRate / fftSize`.
  double binFrequency(int bin) => fftSize == 0 ? 0 : bin * sampleRate / fftSize;

  @override
  String toString() =>
      'SpectrumFrame(mode: ${mode.name}, fftSize: $fftSize, '
      'frameNumber: $frameNumber, sampleRate: $sampleRate, '
      'bins: ${bins.length})';
}

/// One axis of a [PlotSubplot]: the span it shows and how it is spread.
final class PlotAxis {
  /// An axis from [start] to [end].
  const PlotAxis({required this.start, required this.end, required this.scale});

  /// Where the axis starts.
  final double start;

  /// Where the axis ends.
  final double end;

  /// Whether the axis is linear or logarithmic.
  final PlotScale scale;

  @override
  bool operator ==(Object other) =>
      other is PlotAxis &&
      other.start == start &&
      other.end == end &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(start, end, scale);

  @override
  String toString() => 'PlotAxis($start..$end, ${scale.name})';
}

/// One subplot of a [PlotFrame]: its axes and its values.
final class PlotSubplot {
  /// A subplot showing [values].
  const PlotSubplot({
    required this.domain,
    required this.range,
    required this.xOrigin,
    required this.yOrigin,
    required this.filter,
    required this.values,
  });

  /// The horizontal axis, 0 to 1 unless `definedomain` set it.
  final PlotAxis domain;

  /// The vertical axis, -1 to 1 unless `definerange` set it.
  final PlotAxis range;

  /// Where the vertical axis crosses the horizontal one.
  final double xOrigin;

  /// Where the horizontal axis crosses the vertical one.
  final double yOrigin;

  /// Whether [values] are shown as they are or in decibels.
  final PlotFilter filter;

  /// The values, spread evenly across [domain].
  final Float32List values;

  @override
  String toString() =>
      'PlotSubplot(domain: $domain, range: $range, filter: ${filter.name}, '
      'values: ${values.length})';
}

/// One frame of a 2-D plot (`~plot`): every subplot's axes and values.
///
/// Read from a patcher with [PHandle.readPlot], or from a standalone
/// `dsp.PlotData` (`package:yse/dsp.dart`).
final class PlotFrame {
  /// A frame of [subplots], each [points] values long.
  PlotFrame({
    required this.points,
    required this.frameNumber,
    required this.subplots,
  });

  /// How many values each subplot has.
  final int points;

  /// Counts the frames published, from 1: it goes up with every change of
  /// data or settings.
  final int frameNumber;

  /// The subplots, in inlet order.
  final List<PlotSubplot> subplots;

  @override
  String toString() =>
      'PlotFrame(subplots: ${subplots.length}, points: $points, '
      'frameNumber: $frameNumber)';
}

/// The state of a waveform display (`~waveform`): the buffer and part of it
/// shown, the selection, and what the mouse does. The host draws the
/// samples; every time is in milliseconds at the buffer's own sample rate.
///
/// Read from a patcher with [PHandle.readWaveform].
final class WaveformViewState {
  /// A waveform view state.
  const WaveformViewState({
    required this.changeNumber,
    required this.bufferId,
    required this.channel,
    required this.displayStart,
    required this.displayLength,
    required this.selectionStart,
    required this.selectionEnd,
    required this.line,
    required this.mode,
    required this.unit,
    required this.snap,
    required this.grid,
    required this.ticks,
    required this.offset,
    required this.bpm,
    required this.beats,
    required this.verticalZoom,
    required this.verticalOffset,
  });

  /// Counts the changes to the view, edits of the buffer included. A host
  /// that sees the same number twice need not redraw.
  final int changeNumber;

  /// The engine's id of the buffer shown, 0 for none.
  final int bufferId;

  /// The channel shown, counted from 1.
  final int channel;

  /// The start of the part shown.
  final double displayStart;

  /// The length of the part shown; 0 shows the whole buffer.
  final double displayLength;

  /// The start of the selection.
  final double selectionStart;

  /// The end of the selection.
  final double selectionEnd;

  /// The play-position line, counted in [unit]; negative when hidden.
  final double line;

  /// What a mouse gesture does.
  final WaveformMode mode;

  /// What [grid] and [line] are counted in.
  final WaveformUnit unit;

  /// What a selection snaps to.
  final WaveformSnap snap;

  /// The grid step, in milliseconds.
  final double grid;

  /// How many ticks divide a grid step; 0 for none.
  final int ticks;

  /// Where the grid starts, in milliseconds.
  final double offset;

  /// The tempo for [WaveformUnit.bpm].
  final double bpm;

  /// The beats in a bar for [WaveformUnit.bpm].
  final int beats;

  /// The vertical magnification.
  final double verticalZoom;

  /// Where the zero line sits, from -1 (bottom) to 1 (top).
  final double verticalOffset;

  @override
  String toString() =>
      'WaveformViewState(changeNumber: $changeNumber, bufferId: $bufferId, '
      'display: $displayStart+$displayLength, '
      'selection: $selectionStart..$selectionEnd, mode: ${mode.name})';
}

// ─── decoders ───────────────────────────────────────────────────────────────
//
// Each takes the bytes of one GUI value, as the engine formats it (see the
// object's GetGuiValue in the pinned YseEngine/patcher sources), and throws a
// FormatException when they do not have the documented shape.

/// Decodes a `~meter` or `~levelmeter` GUI value: `level heldPeak clip`.
MeterState decodeMeterState(Uint8List bytes) {
  final r = _NumberReader(bytes, 'meter');
  final state = MeterState(
    level: r.nextDouble(),
    heldPeak: r.nextDouble(),
    clip: r.nextDouble() != 0,
  );
  r.expectEnd();
  return state;
}

/// Decodes a `~gridmeter` GUI value: a brightness per cell, then a mute
/// state per cell.
GridMeterState decodeGridMeterState(Uint8List bytes) {
  final r = _NumberReader(bytes, 'gridmeter');
  final count = r.count();
  if (count.isOdd) r.fail('$count numbers: not a level and a mute per cell');
  final cells = count ~/ 2;
  final levels = Float32List(cells);
  for (var i = 0; i < cells; i++) {
    levels[i] = r.nextDouble();
  }
  final muted = List<bool>.filled(cells, false);
  for (var i = 0; i < cells; i++) {
    muted[i] = r.nextDouble() != 0;
  }
  r.expectEnd();
  return GridMeterState(levels: levels, muted: muted);
}

/// Decodes a `~number` GUI value: `value mode allow`, the mode 1 (output)
/// or 2 (monitor), the allowed modes 1, 2 or 3 as bits.
SignalNumberState decodeSignalNumberState(Uint8List bytes) {
  final r = _NumberReader(bytes, 'number');
  final value = r.nextDouble();
  final mode = r.nextInt();
  final allow = r.nextInt();
  r.expectEnd();
  if (mode != 1 && mode != 2) r.fail('mode $mode is not 1 or 2');
  return SignalNumberState(
    value: value,
    monitoring: mode == 2,
    canOutput: allow & 1 != 0,
    canMonitor: allow & 2 != 0,
  );
}

/// Decodes a `~scope` GUI value: `mode points traceNumber`, then two
/// numbers per point. `0 0 0` before the first trace.
ScopeTrace decodeScopeTrace(Uint8List bytes) {
  final r = _NumberReader(bytes, 'scope');
  final mode = r.nextEnum(ScopeMode.values, (e) => e.native.value);
  final points = r.nextCount();
  final traceNumber = r.nextInt();
  final first = Float32List(points);
  final second = Float32List(points);
  for (var i = 0; i < points; i++) {
    first[i] = r.nextDouble();
    second[i] = r.nextDouble();
  }
  r.expectEnd();
  return ScopeTrace(
    mode: mode,
    traceNumber: traceNumber,
    first: first,
    second: second,
  );
}

/// Decodes a `~spectroscope` GUI value: `mode fftSize bins frameNumber
/// sampleRate`, then one number per bin. `0 0 0 0 0` before the first
/// frame.
SpectrumFrame decodeSpectrumFrame(Uint8List bytes) {
  final r = _NumberReader(bytes, 'spectroscope');
  final mode = r.nextEnum(SpectrumMode.values, (e) => e.native.value);
  final fftSize = r.nextInt();
  final count = r.nextCount();
  final frameNumber = r.nextInt();
  final sampleRate = r.nextInt();
  final bins = Float32List(count);
  for (var i = 0; i < count; i++) {
    bins[i] = r.nextDouble();
  }
  r.expectEnd();
  return SpectrumFrame(
    mode: mode,
    fftSize: fftSize,
    frameNumber: frameNumber,
    sampleRate: sampleRate,
    bins: bins,
  );
}

/// The numbers before a subplot's values in a `~plot` GUI value.
const int _plotAxes = 9;

/// Decodes a `~plot` GUI value: `subplots points frameNumber`, then per
/// subplot nine axis numbers and its values.
///
/// Every subplot's values are a view of one list, read in one pass.
PlotFrame decodePlotFrame(Uint8List bytes) {
  final r = _NumberReader(bytes, 'plot');
  final plots = r.nextCount();
  final points = r.nextCount();
  final frameNumber = r.nextInt();
  final per = _plotAxes + points;
  if (plots * per > bytes.length) r.fail('$plots subplots of $points points');
  final cells = Float32List(plots * per);
  for (var i = 0; i < cells.length; i++) {
    cells[i] = r.nextDouble();
  }
  r.expectEnd();

  PlotScale scale(double v) => v != 0 ? PlotScale.log : PlotScale.linear;
  final subplots = List<PlotSubplot>.generate(plots, (p) {
    final at = p * per;
    return PlotSubplot(
      domain: PlotAxis(
        start: cells[at],
        end: cells[at + 1],
        scale: scale(cells[at + 2]),
      ),
      range: PlotAxis(
        start: cells[at + 3],
        end: cells[at + 4],
        scale: scale(cells[at + 5]),
      ),
      xOrigin: cells[at + 6],
      yOrigin: cells[at + 7],
      filter: cells[at + 8] != 0 ? PlotFilter.atodb : PlotFilter.none,
      values: Float32List.sublistView(cells, at + _plotAxes, at + per),
    );
  }, growable: false);
  return PlotFrame(
    points: points,
    frameNumber: frameNumber,
    subplots: subplots,
  );
}

/// Decodes a `~waveform` GUI value, its 18 numbers: `changeNumber bufferId
/// channel displayStart displayLength selectionStart selectionEnd line mode
/// unit snap grid ticks offset bpm beats verticalZoom verticalOffset`.
WaveformViewState decodeWaveformViewState(Uint8List bytes) {
  final r = _NumberReader(bytes, 'waveform');
  final state = WaveformViewState(
    changeNumber: r.nextInt(),
    bufferId: r.nextInt(),
    channel: r.nextInt(),
    displayStart: r.nextDouble(),
    displayLength: r.nextDouble(),
    selectionStart: r.nextDouble(),
    selectionEnd: r.nextDouble(),
    line: r.nextDouble(),
    mode: r.nextEnum(WaveformMode.values, (e) => e.native.value),
    unit: r.nextEnum(WaveformUnit.values, (e) => e.native.value),
    snap: r.nextEnum(WaveformSnap.values, (e) => e.native.value),
    grid: r.nextDouble(),
    ticks: r.nextInt(),
    offset: r.nextDouble(),
    bpm: r.nextDouble(),
    beats: r.nextInt(),
    verticalZoom: r.nextDouble(),
    verticalOffset: r.nextDouble(),
  );
  r.expectEnd();
  return state;
}

/// Exact powers of ten: a mantissa below 2^53 scaled by one of these is
/// correctly rounded (the fast path of Clinger's algorithm).
const List<double> _pow10 = [
  1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, //
  1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21, 1e22,
];

const int _space = 0x20;
const int _minus = 0x2D;
const int _plus = 0x2B;
const int _dot = 0x2E;
const int _zero = 0x30;
const int _nine = 0x39;

/// Reads space-separated numbers in the engine's formatting straight from
/// the bytes: an int is digits, a float has a decimal point or a C-style
/// exponent (`0.`, `0.5`, `-1.25`, `4.6417117e-06`, `1e+10`). No strings
/// are built except to fall back on [double.parse] for a number with more
/// digits than the fast path takes.
final class _NumberReader {
  _NumberReader(this._b, this._what);

  final Uint8List _b;
  final String _what;
  int _i = 0;

  Never fail(String why) => throw FormatException(
    'not a ~$_what GUI value: $why',
    String.fromCharCodes(_b),
  );

  void _skipSpaces() {
    while (_i < _b.length && _b[_i] == _space) {
      _i++;
    }
  }

  /// How many numbers are left, without consuming them.
  int count() {
    var n = 0;
    var inToken = false;
    for (var i = _i; i < _b.length; i++) {
      final isSpace = _b[i] == _space;
      if (!isSpace && !inToken) n++;
      inToken = !isSpace;
    }
    return n;
  }

  void expectEnd() {
    _skipSpaces();
    if (_i < _b.length) fail('more numbers than its header announces');
  }

  /// The next number as an int; it must have no fraction.
  int nextInt() {
    final v = nextDouble();
    final i = v.toInt();
    if (i != v) fail('$v is not a whole number');
    return i;
  }

  /// The next number as a count of what follows: a whole number, not
  /// negative, and no more than the bytes left could hold.
  int nextCount() {
    final n = nextInt();
    if (n < 0 || n > _b.length - _i) fail('$n is not a count');
    return n;
  }

  /// The next number as the enum value whose native value it is.
  T nextEnum<T>(List<T> values, int Function(T) native) {
    final v = nextInt();
    for (final e in values) {
      if (native(e) == v) return e;
    }
    fail('$v is not a valid ${T.toString()}');
  }

  double nextDouble() {
    _skipSpaces();
    final b = _b;
    final end = b.length;
    final start = _i;
    if (_i >= end) fail('fewer numbers than its header announces');

    var negative = false;
    if (b[_i] == _minus || b[_i] == _plus) {
      negative = b[_i] == _minus;
      _i++;
    }
    var mantissa = 0;
    var digits = 0; // significant digits taken into the mantissa
    var exponent = 0;
    var any = false;
    var overflow = false; // a digit past the 18 the mantissa takes

    while (_i < end && b[_i] >= _zero && b[_i] <= _nine) {
      final d = b[_i++] - _zero;
      any = true;
      if (digits < 18) {
        if (mantissa != 0 || d != 0) digits++;
        mantissa = mantissa * 10 + d;
      } else {
        overflow = true;
        exponent++;
      }
    }
    if (_i < end && b[_i] == _dot) {
      _i++;
      while (_i < end && b[_i] >= _zero && b[_i] <= _nine) {
        final d = b[_i++] - _zero;
        any = true;
        if (digits < 18) {
          if (mantissa != 0 || d != 0) digits++;
          mantissa = mantissa * 10 + d;
          exponent--;
        } else {
          overflow = true;
        }
      }
    }
    if (!any) fail('no number at byte $start');
    if (_i < end && (b[_i] | 0x20) == 0x65) {
      // 'e' or 'E'
      _i++;
      var expNegative = false;
      if (_i < end && (b[_i] == _minus || b[_i] == _plus)) {
        expNegative = b[_i] == _minus;
        _i++;
      }
      var e = 0;
      var expDigits = 0;
      while (_i < end && b[_i] >= _zero && b[_i] <= _nine) {
        if (e < 100000) e = e * 10 + (b[_i] - _zero);
        _i++;
        expDigits++;
      }
      if (expDigits == 0) fail('no exponent at byte $_i');
      exponent += expNegative ? -e : e;
    }
    if (_i < end && b[_i] != _space) fail('unexpected byte at $_i');

    double value;
    if (mantissa == 0) {
      value = 0;
    } else if (!overflow &&
        mantissa < 9007199254740992 &&
        exponent.abs() < _pow10.length) {
      value = exponent >= 0
          ? mantissa * _pow10[exponent]
          : mantissa / _pow10[-exponent];
    } else {
      return double.parse(String.fromCharCodes(b, start, _i));
    }
    return negative ? -value : value;
  }
}
