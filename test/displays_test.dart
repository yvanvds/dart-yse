// Unit tests for the display-object decoders (#115): the GUI value layouts of
// ~meter, ~levelmeter, ~gridmeter, ~number, ~scope, ~spectroscope, ~plot and
// ~waveform, decoded from bytes. Pure Dart; the strings are what the pinned
// engine formats (see test/patcher_test.dart for the same objects rendered).
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:yse/src/displays.dart';
import 'package:yse/yse.dart';

Uint8List _b(String s) => ascii.encode(s);

void main() {
  group('number formatting', () {
    double one(String text) => decodeMeterState(_b('$text 0. 0')).level;

    test('the engine spellings of a float', () {
      expect(one('0.'), 0);
      expect(one('1.'), 1);
      expect(one('-200.'), -200);
      expect(one('0.5'), 0.5);
      expect(one('-1.25'), -1.25);
      expect(one('14.975093'), 14.975093);
      expect(one('4.6417117e-06'), 4.6417117e-06);
      expect(one('1e+10'), 1e10);
      expect(one('1.5E-3'), 1.5e-3);
      expect(one('6.123234262925839e-17'), 6.123234262925839e-17);
    });

    test('decodes to the same double as double.parse', () {
      for (final text in [
        '0.1',
        '0.3',
        '0.50208336',
        '0.99999994',
        '123456.79',
        '3.4028235e+38',
        '1.17549435e-38',
        '0.000123456789',
        '12345678901234567890.5',
      ]) {
        expect(one(text), double.parse(text), reason: text);
      }
    });

    test('several spaces between numbers are one separator', () {
      expect(
        decodeMeterState(_b('  0.5   1.  1 ')),
        const MeterState(level: 0.5, heldPeak: 1, clip: true),
      );
    });

    test('malformed text is a FormatException', () {
      for (final text in ['', '0.5 1.', '0.5 1. 0 7', 'x 1. 0', '1e 1. 0']) {
        expect(
          () => decodeMeterState(_b(text)),
          throwsFormatException,
          reason: '"$text"',
        );
      }
      expect(() => decodeMeterState(_b('0.5,1 1. 0')), throwsFormatException);
    });
  });

  test('~meter / ~levelmeter: level heldPeak clip', () {
    expect(
      decodeMeterState(_b('0. 0. 0')),
      const MeterState(level: 0, heldPeak: 0, clip: false),
    );
    expect(
      decodeMeterState(_b('-200. -200. 0')),
      const MeterState(level: -200, heldPeak: -200, clip: false),
    );
    expect(decodeMeterState(_b('1.2 1.5 1')).clip, isTrue);
  });

  test('~gridmeter: levels, then mutes', () {
    final g = decodeGridMeterState(_b('0.9718537 0. 0 1'));
    expect(g.cells, 2);
    expect(g.levels, [closeTo(0.9718537, 1e-6), 0]);
    expect(g.muted, [false, true]);
    expect(() => decodeGridMeterState(_b('0.5 0.5 0')), throwsFormatException);
  });

  test('~number: value mode allow', () {
    expect(
      decodeSignalNumberState(_b('0. 2 3')),
      const SignalNumberState(
        value: 0,
        monitoring: true,
        canOutput: true,
        canMonitor: true,
      ),
    );
    final out = decodeSignalNumberState(_b('0.25 1 1'));
    expect(out.value, 0.25);
    expect(out.monitoring, isFalse);
    expect(out.canOutput, isTrue);
    expect(out.canMonitor, isFalse);
    expect(() => decodeSignalNumberState(_b('0. 0 3')), throwsFormatException);
  });

  group('~scope', () {
    test('0 0 0 before the first trace', () {
      final t = decodeScopeTrace(_b('0 0 0'));
      expect(t.isEmpty, isTrue);
      expect(t.mode, ScopeMode.waveform);
      expect(t.points, 0);
      expect(t.first, isEmpty);
      expect(t.second, isEmpty);
    });

    test('pairs split into first and second', () {
      final t = decodeScopeTrace(_b('0 3 54 0.5 0.52 0.54 0.56 0.58 0.6'));
      expect(t.isEmpty, isFalse);
      expect(t.traceNumber, 54);
      expect(t.points, 3);
      expect(t.mins, [0.5, 0.54, 0.58].map((v) => closeTo(v, 1e-6)));
      expect(t.maxs, [0.52, 0.56, 0.6].map((v) => closeTo(v, 1e-6)));
    });

    test('X/Y mode', () {
      final t = decodeScopeTrace(_b('1 2 7 0.1 -0.1 0.2 -0.2'));
      expect(t.mode, ScopeMode.xy);
      expect(t.xs, [closeTo(0.1, 1e-6), closeTo(0.2, 1e-6)]);
      expect(t.ys, [closeTo(-0.1, 1e-6), closeTo(-0.2, 1e-6)]);
    });

    test('a point count that does not match is a FormatException', () {
      expect(
        () => decodeScopeTrace(_b('0 2 1 0.1 0.2 0.3')),
        throwsFormatException,
      );
      expect(
        () => decodeScopeTrace(_b('0 1 1 0.1 0.2 0.3')),
        throwsFormatException,
      );
      expect(() => decodeScopeTrace(_b('2 0 0')), throwsFormatException);
      expect(() => decodeScopeTrace(_b('0 -1 1')), throwsFormatException);
      expect(
        () => decodeScopeTrace(_b('0 99999 1 0.1')),
        throwsFormatException,
      );
    });
  });

  group('~spectroscope', () {
    test('0 0 0 0 0 before the first frame', () {
      final f = decodeSpectrumFrame(_b('0 0 0 0 0'));
      expect(f.isEmpty, isTrue);
      expect(f.bins, isEmpty);
      expect(f.binFrequency(3), 0);
    });

    test('header and bins', () {
      final f = decodeSpectrumFrame(
        _b('1 16 9 26 48000 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 4.6417117e-06'),
      );
      expect(f.mode, SpectrumMode.phase);
      expect(f.fftSize, 16);
      expect(f.frameNumber, 26);
      expect(f.sampleRate, 48000);
      expect(f.bins, hasLength(9));
      expect(f.bins.last, closeTo(4.6417117e-06, 1e-12));
      expect(f.binFrequency(1), 3000);
    });

    test('a bin count that does not match is a FormatException', () {
      expect(
        () => decodeSpectrumFrame(_b('0 16 9 1 48000 0.1')),
        throwsFormatException,
      );
    });
  });

  group('~plot', () {
    test('axes and values per subplot', () {
      final f = decodePlotFrame(
        _b(
          '2 2 10 '
          '0. 1. 0. -1. 1. 0. 0. 0. 0. -0.5 0.25 '
          '20. 20000. 1. 0. 10. 1. 0.5 0.25 1. 1. 2.',
        ),
      );
      expect(f.points, 2);
      expect(f.frameNumber, 10);
      expect(f.subplots, hasLength(2));
      final a = f.subplots[0];
      expect(
        a.domain,
        const PlotAxis(start: 0, end: 1, scale: PlotScale.linear),
      );
      expect(
        a.range,
        const PlotAxis(start: -1, end: 1, scale: PlotScale.linear),
      );
      expect(a.filter, PlotFilter.none);
      expect(a.values, [-0.5, 0.25]);
      final b = f.subplots[1];
      expect(
        b.domain,
        const PlotAxis(start: 20, end: 20000, scale: PlotScale.log),
      );
      expect(b.range.scale, PlotScale.log);
      expect(b.xOrigin, 0.5);
      expect(b.yOrigin, 0.25);
      expect(b.filter, PlotFilter.atodb);
      expect(b.values, [1, 2]);
    });

    test('a cell count that does not match is a FormatException', () {
      expect(
        () => decodePlotFrame(_b('1 2 1 0. 1. 0. -1. 1. 0. 0. 0. 0. 0.5')),
        throwsFormatException,
      );
    });
  });

  test('~waveform: the 18 cells', () {
    final w = decodeWaveformViewState(
      _b('3 2 1. 5. 250. 10. 20. -1. 4. 3. 2. 1000. 4. 0. 120. 4. 1.5 0.25'),
    );
    expect(w.changeNumber, 3);
    expect(w.bufferId, 2);
    expect(w.channel, 1);
    expect(w.displayStart, 5);
    expect(w.displayLength, 250);
    expect(w.selectionStart, 10);
    expect(w.selectionEnd, 20);
    expect(w.line, -1);
    expect(w.mode, WaveformMode.draw);
    expect(w.unit, WaveformUnit.bpm);
    expect(w.snap, WaveformSnap.tick);
    expect(w.grid, 1000);
    expect(w.ticks, 4);
    expect(w.offset, 0);
    expect(w.bpm, 120);
    expect(w.beats, 4);
    expect(w.verticalZoom, 1.5);
    expect(w.verticalOffset, 0.25);
    expect(
      () => decodeWaveformViewState(_b('3 2 1. 5. 250.')),
      throwsFormatException,
    );
  });
}
