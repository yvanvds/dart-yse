// The signal analysers and meters of package:yse/dsp.dart (#121): a pitch
// tracker on a sine, a loudness meter on a known level, edge counts and
// positions on a square wave (and reports that do not fit), scope traces of
// a ramp, a spectrum of a sine, a level meter's reading, a plot's published
// frame, and the simpler detectors' counts.
//
// The sample rate is measured with an MsToSamples block, and test signals
// are built for it.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// The live sample rate.
double _sampleRate() {
  final m = MsToSamples();
  final out = DspBlock(1);
  m.process(DspBlock.fromList([1000]), out);
  m.dispose();
  return out.samples[0];
}

/// [length] samples of a sine of [hz] and [amplitude] at [rate].
DspBlock _sine(double hz, double amplitude, int length, double rate) {
  final b = DspBlock(length);
  for (var i = 0; i < length; i++) {
    b.samples[i] = amplitude * math.sin(2 * math.pi * hz * i / rate);
  }
  return b;
}

/// A square wave between 0 and 1, high for the first half of every
/// [period] samples.
DspBlock _square(int period, int length) {
  final b = DspBlock(length);
  for (var i = 0; i < length; i++) {
    b.samples[i] = i % period < period ~/ 2 ? 1 : 0;
  }
  return b;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  late double rate;
  setUpAll(() => rate = _sampleRate());

  test('every analyser disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      Direction.new,
      EdgeDetector.new,
      SchmittTrigger.new,
      SpikeDetector.new,
      ZeroCrossing.new,
      PeakTracker.new,
      MovingAverage.new,
      MinMax.new,
      LoudnessMeter.new,
      PitchTracker.new,
      SampleCapture.new,
      LevelMeter.new,
      ScopeCapture.new,
      SpectrumAnalyzer.new,
      PlotData.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('a pitch tracker', () {
    test('finds the pitch of a sine', () {
      final t = PitchTracker();
      expect(t.size, 2048);
      expect(t.period, 512);
      final taken = t.process(_sine(440, 0.5, rate.round(), rate));
      expect(taken, rate.round());
      expect(t.analyses, greaterThan(10));
      expect(t.pitches, greaterThan(0));
      expect(t.isVoiced, isTrue);
      expect(t.frequency, closeTo(440, 1));
      expect(t.amplitude, closeTo(0.5, 0.01));
      expect(t.clarity, greaterThan(0.9));
      expect(t.latency, t.size ~/ 2);
      t.dispose();
    });

    test('reports nothing below the gate', () {
      final t = PitchTracker()..threshold = 0.5;
      t.process(_sine(440, 0.1, 8192, rate));
      expect(t.reports, 0);
      expect(t.frequency, 0);
      t
        ..size = 1000
        ..reset();
      expect(t.size, 512, reason: 'rounded down to a power of two');
      t.dispose();
    });
  });

  group('a loudness meter', () {
    test('reads a full-scale 997 Hz sine at -3.01 LUFS', () {
      final m = LoudnessMeter();
      expect(m.channels, 1);
      final signal = _sine(997, 1, rate.round() * 4, rate);
      expect(m.process(signal), signal.length);
      expect(m.momentary, closeTo(-3.01, 0.1));
      expect(m.shortTerm, closeTo(-3.01, 0.1));
      expect(m.integrated, closeTo(-3.01, 0.1));
      expect(m.peak(0), closeTo(0, 0.01));
      expect(m.gatedBlocks, greaterThan(0));
      m.reset();
      expect(m.integrated, LoudnessMeter.silence);
      m.dispose();
    });

    test('weighs and measures several channels at once', () {
      final m = LoudnessMeter(channels: 2);
      m.setWeight(1, 0);
      expect(m.weight(1), 0);
      expect(m.weight(0), 1);
      final left = _sine(997, 1, rate.round() * 4, rate);
      // The second channel is muted by its weight: the reading is the left
      // channel's alone. A null entry reads as silence.
      expect(m.processChannels([left, left]), left.length);
      expect(m.momentary, closeTo(-3.01, 0.1));
      m.reset();
      m.processChannels([left, null]);
      expect(m.momentary, closeTo(-3.01, 0.1));
      m.dispose();
    });

    test('gives the K-weighting coefficients', () {
      final shelf = LoudnessMeter.shelf(48000);
      // BS.1770's high shelf at 48 kHz.
      expect(shelf[0], closeTo(1.53512485958697, 1e-9));
      expect(LoudnessMeter.highPass(48000)[0], closeTo(1, 1e-9));
    });
  });

  group('an edge detector', () {
    test('counts and places the edges of a square wave', () {
      final e = EdgeDetector();
      final rises = DspReports(16);
      final falls = DspReports(16);
      final taken = e.process(_square(100, 1000), rises: rises, falls: falls);
      expect(taken, 1000);
      expect(e.rises, 10);
      expect(e.falls, 10);
      expect(rises.count, 10);
      expect(rises.truncated, isFalse);
      expect(rises.positions, [for (var i = 0; i < 10; i++) i * 100]);
      expect(falls.positions, [for (var i = 0; i < 10; i++) i * 100 + 50]);
      expect(e.isHigh, isFalse);
      e.dispose();
    });

    test('says when the reports do not fit', () {
      final e = EdgeDetector();
      final rises = DspReports(4);
      e.process(_square(100, 1000), rises: rises);
      expect(rises.count, 10);
      expect(rises.truncated, isTrue);
      expect(rises.length, 4);
      expect(rises.positions, [0, 100, 200, 300]);
      // Without reports the count is still there.
      e.reset();
      e.process(_square(100, 1000));
      expect(e.rises, 10);
      e.setHigh(true);
      expect(e.isHigh, isTrue);
      expect(e.rises, 0, reason: 'setting the state clears the reports');
      e.dispose();
    });

    test('one sample at a time', () {
      final e = EdgeDetector();
      expect(
        [
          for (final x in <double>[0, 1, 1, 0, 1]) e.processSample(x),
        ],
        [0, 1, 0, -1, 1],
      );
      e.dispose();
    });
  });

  group('a scope capture', () {
    test('traces a ramp as waveform points', () {
      final s = ScopeCapture(capacity: 64)
        ..size = 16
        ..period = 4;
      expect(s.capacity, 64);
      expect(s.acquire().isEmpty, isTrue);
      final ramp = DspBlock(256);
      for (var i = 0; i < ramp.length; i++) {
        ramp.samples[i] = i / 256;
      }
      expect(s.process(ramp), 256);
      expect(s.traces, greaterThan(0));
      final trace = s.acquire();
      expect(trace.mode, ScopeMode.waveform);
      expect(trace.traceNumber, greaterThan(0));
      expect(trace.points, 16);
      const step = 1 / 256;
      for (var i = 0; i < trace.points; i++) {
        // Each point is the minimum and maximum of its 4 samples.
        expect(trace.maxs[i] - trace.mins[i], closeTo(3 * step, 1e-6));
        if (i > 0) {
          expect(trace.mins[i] - trace.mins[i - 1], closeTo(4 * step, 1e-6));
        }
      }
      expect(s.held().traceNumber, trace.traceNumber);
      s.dispose();
    });

    test('traces an X/Y pair', () {
      final s = ScopeCapture(capacity: 32)
        ..size = 8
        ..period = 2;
      final x = DspBlock(64);
      final y = DspBlock(64);
      for (var i = 0; i < 64; i++) {
        x.samples[i] = i / 64;
        y.samples[i] = 2 * i / 64;
      }
      s.processXy(x: x, y: y);
      final trace = s.acquire();
      expect(trace.mode, ScopeMode.xy);
      expect(trace.points, 8);
      for (var i = 0; i < trace.points; i++) {
        expect(trace.ys[i], closeTo(2 * trace.xs[i], 1e-6));
      }
      s.dispose();
    });
  });

  test('a spectrum analyser finds the bin of a sine', () {
    final a = SpectrumAnalyzer(capacity: 1024)..interval = 10;
    expect(a.size, 1024);
    expect(a.acquire().isEmpty, isTrue);
    // A sine centred on bin 32.
    final hz = 32 * rate / 1024;
    a.process(_sine(hz, 0.5, rate.round() ~/ 4, rate));
    expect(a.frames, greaterThan(0));
    final frame = a.acquire();
    expect(frame.mode, SpectrumMode.amplitude);
    expect(frame.fftSize, 1024);
    expect(frame.sampleRate, rate.round());
    expect(frame.bins, hasLength(513));
    var peak = 0;
    for (var j = 1; j < frame.bins.length; j++) {
      if (frame.bins[j] > frame.bins[peak]) peak = j;
    }
    expect(peak, 32);
    expect(frame.binFrequency(peak), closeTo(hz, 1e-6));
    expect(frame.bins[peak], closeTo(0.5, 0.1));
    expect(a.held().frameNumber, frame.frameNumber);
    a.dispose();
  });

  group('a level meter', () {
    test('reads a steady level, a clip and the standard ballistics', () {
      final m = LevelMeter();
      final half = DspBlock(rate.round() ~/ 10)..fill(0.5);
      m.process(half);
      expect(m.reports, greaterThan(0));
      expect(m.level, closeTo(0.5, 1e-6));
      expect(m.levelDb, closeTo(-6.02, 0.01));
      final reading = m.read();
      expect(reading.level, m.level);
      expect(reading.levelDb, m.levelDb);
      expect(reading.clipped, isFalse);
      m.setLevel(1.5);
      expect(m.read().clipped, isTrue);
      m.clear();
      expect(m.isClipped, isFalse);
      expect(LevelMeter.ballisticsSettings(LevelBallistics.vu), (
        attack: 330.0,
        release: 330.0,
        offset: -20.0,
      ));
      m.setBallistics(LevelBallistics.vu);
      expect(m.offset, -20);
      expect(LevelMeter.position(-30, -60, 0), closeTo(0.5, 1e-6));
      m.dispose();
    });

    test('ends a window per interval', () {
      final m = LevelMeter()..interval = 10;
      final samples = (rate / 100).round();
      expect(m.processSample(0.1), isFalse);
      m.process(DspBlock(samples * 3));
      expect(m.reports, inInclusiveRange(2, 3));
      m.dispose();
    });
  });

  test('a plot publishes its values and axes', () {
    final p = PlotData(plots: 2, capacity: 8)..points = 4;
    expect(p.plots, 2);
    expect(p.points, 4);
    expect(p.setValues(1, [1, 2, 3, 4]), isTrue);
    expect(p.setValues(2, [1]), isFalse, reason: 'past the plots');
    expect(p.value(1, 2), 3);
    p
      ..setDomain(1, start: 0, end: 10, scale: PlotScale.log)
      ..setFilter(1, PlotFilter.atodb);
    expect(
      p.domain(1),
      const PlotAxis(start: 0, end: 10, scale: PlotScale.log),
    );
    expect(p.filter(1), PlotFilter.atodb);
    final before = p.acquire().frameNumber;
    expect(p.publish(), isTrue);
    expect(p.publish(), isFalse, reason: 'nothing changed');
    final frame = p.acquire();
    expect(frame.frameNumber, greaterThan(before));
    expect(frame.points, 4);
    expect(frame.subplots, hasLength(2));
    final sub = frame.subplots[1];
    expect(sub.domain.end, 10);
    expect(sub.filter, PlotFilter.atodb);
    // Shown in dB: 20 log10 of the values.
    expect(sub.values[0], closeTo(0, 1e-4));
    expect(sub.values[3], closeTo(12.04, 0.01));
    expect(frame.subplots[0].values, [0, 0, 0, 0]);
    expect(p.held().frameNumber, frame.frameNumber);
    p.dispose();
  });

  group('the simpler analysers', () {
    test('a spike detector measures the time between rises', () {
      final s = SpikeDetector();
      final spikes = DspReports(8);
      final period = (rate / 100).round(); // 10 ms
      s.process(_square(period, period * 5), spikes: spikes);
      expect(s.spikes, spikes.count);
      expect(spikes.count, greaterThanOrEqualTo(4));
      // The first rise has no interval before it to report; the others are
      // 10 ms apart.
      expect(spikes.values.last, closeTo(10, 0.1));
      expect(s.lastInterval, closeTo(10, 0.1));
      s.dispose();
    });

    test('a zero crossing counts and clicks', () {
      final z = ZeroCrossing();
      final clicks = DspBlock(8);
      final crossings = DspReports(8);
      z.process(
        DspBlock.fromList([1, -1, 1, -1, 1, 1, 1, 1]),
        clicks: clicks,
        crossings: crossings,
      );
      expect(z.crossings, 4);
      expect(crossings.positions, [1, 2, 3, 4]);
      expect(clicks.samples, [0, 1, 1, 1, 1, 0, 0, 0]);
      z.dispose();
    });

    test('a peak tracker reports at its interval and on take', () {
      final t = PeakTracker();
      expect(t.processSample(-0.8), isFalse);
      t.processSample(0.5);
      expect(t.peak, closeTo(0.8, 1e-6));
      expect(t.take(), closeTo(0.8, 1e-6));
      t
        ..isSigned = true
        ..interval = 10;
      expect(t.isSigned, isTrue);
      final reports = DspReports(8);
      final signal = DspBlock((rate / 100 * 3).round())..fill(-0.25);
      t.process(signal, reports: reports);
      expect(t.reports, inInclusiveRange(2, 3));
      expect(reports.values.first, closeTo(-0.25, 1e-6));
      t.dispose();
    });

    test('a schmitt trigger has hysteresis', () {
      final s = SchmittTrigger()
        ..low = 0.2
        ..high = 0.8;
      expect(
        [
          for (final x in <double>[0.5, 0.9, 0.5, 0.1, 0.5]) s.processSample(x),
        ],
        [0, 1, 1, 0, 0],
      );
      s.setOn(true);
      expect(s.isOn, isTrue);
      s.dispose();
    });

    test('a direction, a moving average and a min/max', () {
      final d = Direction();
      final out = DspBlock(4);
      d.process(DspBlock.fromList([1, 2, 2, 1]), out);
      expect(out.samples, [1, 1, 0, -1]);
      expect(d.previous, 1);
      d.dispose();

      final a = MovingAverage(capacity: 8)..length = 4;
      expect(a.capacity, 8);
      final averages = DspBlock(6);
      a.process(DspBlock.fromList([4, 4, 4, 4, 0, 0]), averages);
      expect(averages.samples, [1, 2, 3, 4, 3, 2]);
      expect(a.value, 2);
      // The accumulation counts every sample since the last take, the
      // processed ones too; accumulate feeds it alone.
      expect(a.accumulatedSamples, 6);
      expect(a.take(), closeTo(16 / 6, 1e-6));
      a.accumulate(DspBlock.fromList([1, 3]));
      expect(a.value, 2, reason: 'the window does not see them');
      expect(a.accumulatedSamples, 2);
      expect(a.take(), 2);
      a.dispose();

      final m = MinMax();
      expect(m.isEmpty, isTrue);
      final maximum = DspBlock(3);
      m.process(DspBlock.fromList([2, -1, 3]), maximum: maximum);
      expect((m.minimum, m.maximum), (-1, 3));
      expect(maximum.samples, [2, 2, 3]);
      m.dispose();
    });

    test('a sample capture keeps the most recent samples', () {
      final c = SampleCapture(capacity: 8);
      c.process(DspBlock.fromList([for (var i = 0; i < 20; i++) i.toDouble()]));
      expect(c.isFull, isTrue);
      expect(c.size, 8);
      expect(c.samples(), [for (var i = 12; i < 20; i++) i.toDouble()]);
      expect(c.sample(0), 12);
      c.indices = [5, 1, 1];
      expect(c.indices, [1, 5]);
      c
        ..clear()
        ..process(
          DspBlock.fromList([for (var i = 0; i < 8; i++) i.toDouble()]),
        );
      expect(c.samples(), [1, 5]);
      c.indices = [];
      expect(c.indices, isEmpty);
      c.dispose();
    });
  });
}
