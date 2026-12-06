import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_envelopes.g.dart';

// The envelopes, ramps and sequencers (yse_dsp_envelopes.h, #120). The
// plain accessors come from dsp_envelopes.g.dart
// (tool/gen_dsp_processors.dart); this file holds the constructors and the
// members with a shape of their own.

/// An ADSR envelope with its times in milliseconds, triggered by calls
/// ([trigger]) or by a gate signal ([processGate]): the standard synth
/// envelope.
///
/// A trigger with a non-zero amplitude starts it: the level rises in a line
/// to the amplitude over [attack], falls to [sustain] times the amplitude
/// over [decay] and holds there. A release (a trigger of 0) takes it down to
/// 0 over [release]. [stage] tells the segment it is in, [started] and
/// [finished] what the last process call did.
///
/// Mirrors the engine's `YSE::DSP::adsr`.
final class Adsr extends DspProcessor with _AdsrGenerated {
  /// An envelope at rest, every time 0 and the sustain 1.
  Adsr() : super.adopt(bindings.dsp_adsr_create(), 'yse_dsp_adsr_create');
}

/// Plays a list of segments back to back, each a target, a time in
/// milliseconds and a curvature: envelopes, fades and glides that bend.
///
/// [setSegments] starts a list from the current value; each segment starts
/// from the previous target. Mirrors the engine's `YSE::DSP::curveSegments`.
final class CurveSegments extends DspProcessor with _CurveSegmentsGenerated {
  /// Room for [capacity] segments in a list (clamped to 4096).
  CurveSegments({int capacity = 128})
    : super.adopt(
        bindings.dsp_curve_segments_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_curve_segments_create',
      );

  /// Plays the segments to [targets] over [times] (ms), bent by [curves]
  /// (-1 .. 1; all 0, straight, when left out), from the current value.
  /// The lists must be as long as each other.
  ///
  /// Returns how many segments were taken (a list past the [capacity] is
  /// cut); 0, changing nothing, for an empty list or a target that is not
  /// finite.
  int setSegments(
    List<double> targets,
    List<double> times, {
    List<double>? curves,
  }) {
    _checkLengths(targets.length, {'times': times, 'curves': ?curves});
    return withFloats(
      targets,
      (t) => withFloats(
        times,
        (d) => curves == null
            ? bindings.dsp_curve_segments_set(
                handle,
                t,
                d,
                nullptr,
                targets.length,
              )
            : withFloats(
                curves,
                (c) => bindings.dsp_curve_segments_set(
                  handle,
                  t,
                  d,
                  c,
                  targets.length,
                ),
              ),
      ),
    );
  }
}

/// Plays a list of straight segments back to back, each a target and a time
/// in milliseconds: envelopes, fades and glides. The class behind `~line`.
///
/// Mirrors the engine's `YSE::DSP::lineSegments`.
final class LineSegments extends DspProcessor with _LineSegmentsGenerated {
  /// Room for [capacity] segments in a list (clamped to 4096).
  LineSegments({int capacity = 128})
    : super.adopt(
        bindings.dsp_line_segments_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_line_segments_create',
      );

  /// Plays the segments to [targets] over [times] (ms), from the current
  /// value. The lists must be as long as each other.
  ///
  /// Returns how many segments were taken (a list past the [capacity] is
  /// cut); 0, changing nothing, for an empty list or a target that is not
  /// finite.
  int setSegments(List<double> targets, List<double> times) {
    _checkLengths(targets.length, {'times': times});
    return withFloats(
      targets,
      (t) => withFloats(
        times,
        (d) => bindings.dsp_line_segments_set(handle, t, d, targets.length),
      ),
    );
  }
}

/// A list of points, each a value and a time in milliseconds (its delta,
/// the time a forward ramp takes to reach it), played as straight ramps
/// forward or backward at any [speed], looped, and edited while it plays.
///
/// Mirrors the engine's `YSE::DSP::zigzag`.
final class Zigzag extends DspProcessor with _ZigzagGenerated {
  /// Room for [capacity] points (clamped to 65536).
  Zigzag({int capacity = 2048})
    : super.adopt(
        bindings.dsp_zigzag_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_zigzag_create',
      );

  /// Replaces the list with points of [values] and [deltas] (ms), and
  /// stops. The lists must be as long as each other.
  ///
  /// Returns how many points were taken; 0, changing nothing, when a value
  /// is not finite.
  int setLine(List<double> values, List<double> deltas) =>
      _line(values, deltas, play: false);

  /// [setLine], then [play] when points were taken.
  int line(List<double> values, List<double> deltas) =>
      _line(values, deltas, play: true);

  int _line(List<double> values, List<double> deltas, {required bool play}) {
    _checkLengths(values.length, {'deltas': deltas});
    return withFloats(
      values,
      (v) => withFloats(
        deltas,
        (d) => play
            ? bindings.dsp_zigzag_line(handle, v, d, values.length)
            : bindings.dsp_zigzag_set_line(handle, v, d, values.length),
      ),
    );
  }

  /// Adds a point of [value] and delta [ms] at the end; with [trigger],
  /// ramps to it over [ms]. False when the list is full or the value is not
  /// finite.
  bool append(double value, {double ms = 0, bool trigger = false}) =>
      bindings.dsp_zigzag_append(handle, value, ms, trigger ? 1 : 0) != 0;
}

/// A step sequencer read by a 0 .. 1 phase signal (a `Phasor` output): per
/// step a pitch, an amplitude, a pitch slide and attack and decay shapes,
/// for drum patterns and acid lines at sample accuracy.
///
/// Mirrors the engine's `YSE::DSP::techno`.
final class Techno extends DspProcessor with _TechnoGenerated {
  /// Room for [capacity] steps (clamped to 1024).
  Techno({int capacity = 16})
    : super.adopt(
        bindings.dsp_techno_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_techno_create',
      );
}

/// Stores events, each a short text at a phase position in a numbered
/// sequence, and fires them, sample-accurately, when a driving phase
/// signal crosses them. Records and overdubs too.
///
/// [process] runs the phase and collects what fired in [firedEvents].
/// Mirrors the engine's `YSE::DSP::eventSequencer`.
final class EventSequencer extends DspProcessor with _EventSequencerGenerated {
  /// Room for [capacity] events over all sequences (clamped to 65536) and
  /// [firedCapacity] events fired per 128-sample block.
  EventSequencer({int capacity = 1024, int firedCapacity = 256})
    : super.adopt(
        bindings.dsp_event_sequencer_create(
          checkUnsigned(capacity, 'capacity'),
          checkUnsigned(firedCapacity, 'firedCapacity'),
        ),
        'yse_dsp_event_sequencer_create',
      );

  static final _bufferFinalizer = NativeFinalizer(calloc.nativeFree);

  /// The native array [process] copies the fired events into; grown to the
  /// most a call can fire.
  Pointer<YseDspEventFiring> _fired = nullptr;
  int _firedRoom = 0;

  /// The longest text an event holds, in UTF-8 bytes.
  static const maxTextLength = 127;

  List<({int offset, double phase, String text})> _firedEvents = const [];

  /// The events the last [process] call fired, in the order they fired:
  /// the sample of the call that fired each, its phase and its text.
  List<({int offset, double phase, String text})> get firedEvents =>
      _firedEvents;

  /// Stores [text] at [phase] in [sequence]. False, changing nothing, when
  /// the store is full, the phase is not finite, or the text is empty,
  /// holds a line break or a 0 character, or is longer than
  /// [maxTextLength] bytes.
  bool add(int sequence, double phase, String text) => _withText(
    text,
    (p, n) => bindings.dsp_event_sequencer_add(handle, sequence, phase, p, n),
  );

  /// Deletes the events of [sequence] with a phase from [from] to [to]
  /// (either order, both included), and only those of [text] when it is
  /// given. Returns how many went.
  int remove(int sequence, double from, double to, {String? text}) {
    if (text == null) {
      return bindings.dsp_event_sequencer_remove(
        handle,
        sequence,
        from,
        to,
        nullptr,
        0,
      );
    }
    final bytes = utf8.encode(text);
    return using((arena) {
      final p = arena<Uint8>(bytes.isEmpty ? 1 : bytes.length);
      p.asTypedList(bytes.length).setAll(0, bytes);
      return bindings.dsp_event_sequencer_remove(
        handle,
        sequence,
        from,
        to,
        p.cast(),
        bytes.length,
      );
    });
  }

  /// Whether the current sequence ([selected]) plays; off by default.
  bool get playing => bindings.dsp_event_sequencer_is_playing(handle) != 0;
  set playing(bool value) =>
      bindings.dsp_event_sequencer_set_play(handle, value ? 1 : 0);

  /// Whether the sequencer records into the current sequence, which is
  /// emptied first when recording starts; off by default.
  bool get recording => bindings.dsp_event_sequencer_is_recording(handle) != 0;
  set recording(bool value) =>
      bindings.dsp_event_sequencer_set_record(handle, value ? 1 : 0);

  /// Whether the sequencer records into the current sequence, keeping what
  /// is there; off by default.
  bool get overdubbing =>
      bindings.dsp_event_sequencer_is_overdubbing(handle) != 0;
  set overdubbing(bool value) =>
      bindings.dsp_event_sequencer_set_overdub(handle, value ? 1 : 0);

  /// Stores [text] in the current sequence at the phase of the last sample,
  /// while [recording] or [overdubbing]. False otherwise, or for the reasons
  /// [add] gives.
  bool recordEvent(String text) => _withText(
    text,
    (p, n) => bindings.dsp_event_sequencer_record_event(handle, p, n),
  );

  /// The text of stored event [index] (0 .. [size] - 1, in the order of
  /// [eventSequence]); empty past the end.
  String eventText(int index) {
    final i = checkUnsigned(index, 'index');
    final size = bindings.dsp_event_sequencer_get_event_text(
      handle,
      i,
      nullptr,
      0,
    );
    if (size == 0) return '';
    return using((arena) {
      final buf = arena<Char>(size + 1);
      bindings.dsp_event_sequencer_get_event_text(handle, i, buf, size + 1);
      return buf.cast<Utf8>().toDartString(length: size);
    });
  }

  /// Runs [length] samples of [phase] (by default all of it) through the
  /// sequencer: events the phase crosses fire, and [firedEvents] lists
  /// them. A sample that is not finite holds the previous phase. Writes no
  /// samples; returns the number of samples read.
  int process(DspBlock phase, {int? length}) {
    final n = DspBlock.span(length, phase);
    final blocks = (n + 127) ~/ 128;
    final room = blocks * firedCapacity;
    if (room > _firedRoom) _grow(room);
    final read = bindings.dsp_event_sequencer_process(
      handle,
      phase.pointer,
      _fired,
      _firedRoom,
      n,
    );
    final count = fired < _firedRoom ? fired : _firedRoom;
    _firedEvents = count == 0
        ? const []
        : [
            for (var i = 0; i < count; i++)
              (
                offset: (_fired + i).ref.offset,
                phase: (_fired + i).ref.phase,
                text: _text((_fired + i).ref),
              ),
          ];
    return read;
  }

  static String _text(YseDspEventFiring e) {
    final bytes = <int>[for (var i = 0; i < e.length; i++) e.text[i] & 0xFF];
    return utf8.decode(bytes, allowMalformed: true);
  }

  void _grow(int room) {
    if (_firedRoom > 0) {
      _bufferFinalizer.detach(this);
      calloc.free(_fired);
    }
    _fired = calloc<YseDspEventFiring>(room);
    _firedRoom = room;
    _bufferFinalizer.attach(this, _fired.cast(), detach: this);
  }

  bool _withText(String text, int Function(Pointer<Char> p, int n) call) {
    final bytes = utf8.encode(text);
    if (bytes.isEmpty) return false;
    return using((arena) {
      final p = arena<Uint8>(bytes.length);
      p.asTypedList(bytes.length).setAll(0, bytes);
      return call(p.cast(), bytes.length) != 0;
    });
  }

  @override
  void dispose() {
    if (!isDisposed && _firedRoom > 0) {
      _bufferFinalizer.detach(this);
      calloc.free(_fired);
      _fired = nullptr;
      _firedRoom = 0;
    }
    super.dispose();
  }
}

/// A trapezoid envelope driven by a ramp (a `Phasor` output) or a gate,
/// whose rise and fall take a fixed time ([up], [down]) however fast the
/// ramp runs.
///
/// Mirrors the engine's `YSE::DSP::updown`.
final class Updown extends DspProcessor with _UpdownGenerated {
  /// An envelope rising and falling in 10 ms.
  Updown() : super.adopt(bindings.dsp_updown_create(), 'yse_dsp_updown_create');
}

/// A breakpoint envelope whose length follows the ramp that plays it: one
/// `Phasor` cycle is one pass through the envelope, however long it takes.
///
/// The envelope is an initial value followed by breakpoints, each a target
/// value, a time in milliseconds to reach it and a curvature. Mirrors the
/// engine's `YSE::DSP::shapeEnvelope`.
final class ShapeEnvelope extends DspProcessor with _ShapeEnvelopeGenerated {
  /// Room for [capacity] breakpoints (clamped to 4096).
  ShapeEnvelope({int capacity = 256})
    : super.adopt(
        bindings.dsp_shape_envelope_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_shape_envelope_create',
      );

  /// Sets the envelope: [initial], then breakpoints of [values], [times]
  /// (ms) and [curves] (-1 .. 1; all 0 when left out). The lists must be as
  /// long as each other.
  ///
  /// False, changing nothing, when there are more breakpoints than the
  /// [capacity] or a value is not finite.
  bool setBreakpoints(
    double initial,
    List<double> values,
    List<double> times, {
    List<double>? curves,
  }) {
    _checkLengths(values.length, {'times': times, 'curves': ?curves});
    return withFloats(
          values,
          (v) => withFloats(
            times,
            (t) => curves == null
                ? bindings.dsp_shape_envelope_set_breakpoints(
                    handle,
                    initial,
                    v,
                    t,
                    nullptr,
                    values.length,
                  )
                : withFloats(
                    curves,
                    (c) => bindings.dsp_shape_envelope_set_breakpoints(
                      handle,
                      initial,
                      v,
                      t,
                      c,
                      values.length,
                    ),
                  ),
          ),
        ) !=
        0;
  }
}

/// A one-shot ramp from [start] to [end] over [duration] milliseconds,
/// started sample-accurately when a trigger signal goes from 0 to non-zero.
///
/// Mirrors the engine's `YSE::DSP::triggeredRamp`.
final class TriggeredRamp extends DspProcessor with _TriggeredRampGenerated {
  /// A ramp from 0 to 1 over 100 ms.
  TriggeredRamp()
    : super.adopt(
        bindings.dsp_triggered_ramp_create(),
        'yse_dsp_triggered_ramp_create',
      );
}

/// Throws [ArgumentError] unless every list in [others] holds [length]
/// values.
void _checkLengths(int length, Map<String, List<double>> others) {
  for (final MapEntry(key: name, value: list) in others.entries) {
    if (list.length != length) {
      throw ArgumentError.value(
        list,
        name,
        'holds ${list.length} values, not $length',
      );
    }
  }
}
