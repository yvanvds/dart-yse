// The dynamics processors of package:yse/dsp.dart (#122): the limiter holds
// its ceiling on one channel and several (linked, one gain for all), the
// multiband compressor is flat with nothing to compress and compresses a
// loud band, the fader follows its log taper, and the normalizer scales to
// its target over the peak so far.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened, so
// every processor runs at the default 48000 Hz.
@TestOn('vm')
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;

import 'support/engine_pin.dart';

const _rate = 48000;

/// A sine of [hz] at [amplitude], [length] samples from phase 0.
List<double> _sine(double hz, int length, {double amplitude = 1}) => [
  for (var i = 0; i < length; i++)
    amplitude * math.sin(2 * math.pi * hz * i / _rate),
];

double _peak(Iterable<double> samples) =>
    samples.fold(0, (a, b) => math.max(a, b.abs()));

double _rms(List<double> samples) =>
    math.sqrt(samples.fold<double>(0, (a, b) => a + b * b) / samples.length);

/// Runs [channels] (one list each, all as long) through [process] in
/// 128-sample blocks and returns every output channel.
List<List<double>> _renderChannels(
  List<List<double>> channels,
  int Function(List<dsp.DspBlock?> inputs, List<dsp.DspBlock?> outputs) process,
) {
  final ins = [for (final _ in channels) dsp.DspBlock(128)];
  final outs = [for (final _ in channels) dsp.DspBlock(128)];
  final result = [for (final _ in channels) <double>[]];
  for (var start = 0; start < channels.first.length; start += 128) {
    for (var c = 0; c < channels.length; c++) {
      ins[c].samples.setAll(0, channels[c].sublist(start, start + 128));
    }
    expect(process(ins, outs), 128);
    for (var c = 0; c < channels.length; c++) {
      result[c].addAll(outs[c].samples);
    }
  }
  return result;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every dynamics processor disposes twice without harm', () {
    final all = <dsp.DspProcessor Function()>[
      dsp.Limiter.new,
      dsp.MultibandCompressor.new,
      dsp.GainFader.new,
      dsp.Normalize.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
      expect(() => p.handle, throwsStateError);
    }
  });

  group('Limiter', () {
    test('no output sample passes the threshold', () {
      final limiter = dsp.Limiter()..threshold = -6;
      expect(limiter.channels, 1);
      expect(limiter.maxLookahead, 512);
      expect(limiter.lookahead, 100);
      expect(limiter.latency, 100);
      final ceiling = math.pow(10, -6 / 20).toDouble();
      final input = dsp.DspBlock(128);
      final output = dsp.DspBlock(128);
      final source = _sine(1000, 96 * 128);
      final out = <double>[];
      for (var start = 0; start < source.length; start += 128) {
        input.samples.setAll(0, source.sublist(start, start + 128));
        expect(limiter.process(input, output), 128);
        out.addAll(output.samples);
      }
      expect(_peak(out), lessThanOrEqualTo(ceiling + 1e-6));
      // It limits rather than silences: the peaks reach the ceiling.
      expect(_peak(out.sublist(out.length ~/ 2)), greaterThan(ceiling * 0.95));
      expect(limiter.gainReduction, lessThan(-5));
      expect(limiter.gain, lessThan(0.6));
      limiter.clear();
      expect(limiter.gain, 1);
      expect(limiter.gainReduction, 0);
      limiter.dispose();
    });

    test('channels are linked: one gain for all', () {
      final limiter = dsp.Limiter(channels: 2)..threshold = -3;
      final loud = _sine(500, 4096);
      final quiet = [for (final s in loud) s * 0.1];
      final out = _renderChannels([
        loud,
        quiet,
      ], (i, o) => limiter.processChannels(i, o));
      final ceiling = math.pow(10, -3 / 20).toDouble();
      expect(_peak(out[0]), lessThanOrEqualTo(ceiling + 1e-6));
      expect(_peak(out[0]), greaterThan(ceiling * 0.9));
      for (var i = 0; i < out[0].length; i++) {
        expect(out[1][i], closeTo(out[0][i] * 0.1, 1e-5));
      }
      limiter.dispose();
    });

    test('null and missing channels, and more than before', () {
      final limiter = dsp.Limiter(channels: 3)..lookahead = 0;
      final a = dsp.DspBlock.fromList([0.5, -0.5]);
      final out = [dsp.DspBlock(2), dsp.DspBlock(2), dsp.DspBlock(2)];
      out[1].fill(9);
      // One input, the outputs not written for a null entry.
      expect(limiter.processChannels([a], [out[0], null, out[2]]), 2);
      expect(out[0].samples, [0.5, -0.5]);
      expect(out[1].samples, [9, 9]);
      expect(out[2].samples, [0, 0]);
      // Five entries: past the channels, ignored.
      expect(
        limiter.processChannels(
          [a, a, a, a, a],
          [out[0], out[1], out[2], dsp.DspBlock(2), null],
        ),
        2,
      );
      expect(out[1].samples, [0.5, -0.5]);
      expect(
        () => limiter.processChannels([a], [dsp.DspBlock(1)], length: 2),
        throwsRangeError,
      );
      limiter.dispose();
    });

    test('a frame limits every channel with one gain', () {
      final limiter = dsp.Limiter(channels: 2)..lookahead = 0;
      expect(limiter.latency, 0);
      final input = dsp.DspBlock.fromList([2, 0.5]);
      final output = dsp.DspBlock(2);
      expect(limiter.processFrame(input, output), 2);
      expect(output.samples[0], closeTo(1, 1e-4));
      expect(output.samples[1], closeTo(0.25, 1e-4));
      expect(
        () => limiter.processFrame(dsp.DspBlock(1), output),
        throwsRangeError,
      );
      limiter.dispose();
    });

    test('settings round-trip', () {
      final limiter = dsp.Limiter()
        ..release = 250
        ..preamp = 3
        ..postamp = -2
        ..mode = dsp.LimiterMode.linear
        ..dcBlock = true
        ..bypass = true;
      expect(limiter.release, 250);
      expect(limiter.preamp, 3);
      expect(limiter.postamp, -2);
      expect(limiter.mode, dsp.LimiterMode.linear);
      expect(limiter.dcBlock, isTrue);
      expect(limiter.bypass, isTrue);
      for (final m in dsp.LimiterMode.values) {
        limiter.mode = m;
        expect(limiter.mode, m);
      }
      limiter.lookahead = 10000;
      expect(limiter.lookahead, 512);
      limiter.dispose();
    });
  });

  group('MultibandCompressor', () {
    test('the default crossovers', () {
      expect(
        [
          for (var i = 0; i < 3; i++)
            dsp.MultibandCompressor.defaultCrossover(4, i),
        ],
        [200, 1000, 5000],
      );
      expect(dsp.MultibandCompressor.defaultCrossover(2, 0), 1000);
      expect(dsp.MultibandCompressor.defaultCrossover(9, 0), 0);
      final c = dsp.MultibandCompressor(bands: 3, channels: 1);
      expect(c.bands, 3);
      expect(c.channels, 1);
      expect([c.crossover(0), c.crossover(1)], [300, 3000]);
      expect(c.detector, dsp.CompressorDetector.peak);
      c.dispose();
    });

    test('adds back up flat with nothing to compress', () {
      final c = dsp.MultibandCompressor(channels: 1);
      for (var b = 0; b < c.bands; b++) {
        c.setRatio(b, 1);
      }
      for (final hz in [100.0, 1000.0, 8000.0]) {
        final source = _sine(hz, 8192, amplitude: 0.5);
        final out = _renderChannels([source], (i, o) => c.process(i, o));
        expect(
          _rms(out[0].sublist(4096)),
          closeTo(_rms(source.sublist(4096)), 0.01),
          reason: '$hz Hz',
        );
      }
      c.dispose();
    });

    test('compresses the band a loud tone is in', () {
      final c = dsp.MultibandCompressor(channels: 2);
      final source = _sine(2000, 8192);
      final out = _renderChannels([source, source], (i, o) => c.process(i, o));
      // 2000 Hz is band 2 (1000 .. 5000 Hz).
      expect(c.gainReduction(2), lessThan(-3));
      expect(c.gainReduction(0), greaterThan(-1));
      expect(_rms(out[0].sublist(4096)), lessThan(_rms(source) * 0.8));
      expect(out[1], out[0]);
      final band = c.bandSignal(2, 0);
      expect(band, hasLength(128));
      expect(c.bandSignal(9, 0), isEmpty);
      c.bypass = true;
      final through = _renderChannels([
        source.sublist(0, 256),
        source.sublist(0, 256),
      ], (i, o) => c.process(i, o));
      expect(through[0], Float32List.fromList(source.sublist(0, 256)));
      c.dispose();
    });

    test('per-band settings round-trip and clamp', () {
      final c = dsp.MultibandCompressor()
        ..setThreshold(1, -30)
        ..setAttack(1, 5)
        ..setRelease(1, 50)
        ..setMakeup(1, 6)
        ..setDrive(1, 3)
        ..setLevel(1, -3)
        ..setCrossover(0, 150)
        ..output = 2
        ..detector = dsp.CompressorDetector.rms;
      expect(c.threshold(1), -30);
      expect(c.attack(1), 5);
      expect(c.release(1), 50);
      expect(c.makeup(1), 6);
      expect(c.drive(1), 3);
      expect(c.level(1), -3);
      expect(c.crossover(0), 150);
      expect(c.output, 2);
      expect(c.detector, dsp.CompressorDetector.rms);
      c.setRatio(1, 100);
      expect(c.ratio(1), 20);
      expect(c.ratio(9), 1);
      c.dispose();
    });
  });

  group('GainFader', () {
    test('follows the log taper and ramps to a new gain', () {
      expect(dsp.GainFader.gainOf(128), closeTo(1, 1e-3));
      expect(dsp.GainFader.gainOf(0), 0);
      expect(dsp.GainFader.positionOf(3.7, 10), 3);
      expect(dsp.GainFader.positionOf(20, 10), 9);
      expect(dsp.GainFader.sizeOf(1), 2);
      final fader = dsp.GainFader();
      expect(fader.size, dsp.GainFader.defaultSize);
      expect(fader.position, 0);
      fader.position = 128.9;
      expect(fader.position, 128);
      expect(fader.gain, closeTo(1, 1e-3));
      final input = dsp.DspBlock(128)..fill(1);
      final output = dsp.DspBlock(128);
      // The 10 ms ramp from silence: 480 samples.
      fader.process(input, output);
      expect(output.samples[0], lessThan(0.01));
      for (var i = 0; i < 4; i++) {
        fader.process(input, output);
      }
      expect(output.samples.last, closeTo(1, 1e-3));
      expect(fader.value, closeTo(1, 1e-3));
      fader.position = 1000;
      expect(fader.position, 157);
      fader.size = 100;
      expect(fader.size, 100);
      expect(fader.position, 99);
      fader.dispose();
    });
  });

  group('Normalize', () {
    test('scales to the amplitude over the peak so far', () {
      final n = dsp.Normalize()..amplitude = 0.5;
      final input = dsp.DspBlock.fromList([0.1, 0.4, 0.2, -0.4]);
      final output = dsp.DspBlock(4);
      expect(n.process(input, output), 4);
      expect(output.samples[0], closeTo(0.5, 1e-6));
      expect(output.samples[1], closeTo(0.5, 1e-6));
      expect(output.samples[2], closeTo(0.25, 1e-6));
      expect(output.samples[3], closeTo(-0.5, 1e-6));
      expect(n.peak, closeTo(0.4, 1e-6));
      expect(n.processSample(0.1), closeTo(0.125, 1e-6));
      n.peak = -2;
      expect(n.peak, 2);
      n.reset();
      expect(n.peak, closeTo(0.000001, 1e-9));
      final amplitude = dsp.DspBlock.fromList([1, 1, 1, 2]);
      n.processSignal(input, output, amplitude: amplitude);
      expect(n.amplitude, 2);
      n.dispose();
    });
  });
}
