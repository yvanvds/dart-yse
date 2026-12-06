// The spectral processors of package:yse/dsp.dart (#125): a streaming FFT
// then inverse FFT gives a sine back, a bin-magnitude peak lands on the
// expected bin, an STFT whose callback leaves the frames alone reproduces
// its input after its latency, a callback that zeroes the bins gives
// silence, the callback's frame is valid only during the callback and is
// the same object every frame, a frame loop of your own (analysis and
// synthesis on a frame clock) reproduces its input, the frame classes and
// shifters run on frames of their own and in a callback, and what a
// callback costs per frame.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened, so
// every processor runs at the default 48000 Hz.
@TestOn('vm')
library;

// ignore_for_file: avoid_print

import 'dart:isolate';
import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;

import 'support/engine_pin.dart';

const _rate = 48000;

/// [p], disposed after the test.
T _p<T extends dsp.DspProcessor>(T p) {
  addTearDown(p.dispose);
  return p;
}

/// A sine of [hz] at [amplitude], [length] samples from phase 0.
List<double> _sine(double hz, int length, {double amplitude = 0.5}) => [
  for (var i = 0; i < length; i++)
    amplitude * math.sin(2 * math.pi * hz * i / _rate),
];

/// The frequency of [samples] from their rising zero crossings.
double _frequency(List<double> samples) {
  final crossings = <double>[];
  for (var i = 1; i < samples.length; i++) {
    final a = samples[i - 1];
    final b = samples[i];
    if (a < 0 && b >= 0) crossings.add(i - 1 + a / (a - b));
  }
  if (crossings.length < 2) return 0;
  return (crossings.length - 1) * _rate / (crossings.last - crossings.first);
}

double _peak(Iterable<double> samples) =>
    samples.fold(0.0, (m, s) => math.max(m, s.abs()));

/// Runs [input] through [stft] in blocks of [block] samples, with
/// [onFrame], and returns the output.
List<double> _runStft(
  dsp.Stft stft,
  List<double> input, {
  void Function(dsp.StftFrame frame)? onFrame,
  int block = 128,
}) {
  final i = dsp.DspBlock(block);
  final o = dsp.DspBlock(block);
  final out = <double>[];
  for (var at = 0; at < input.length; at += block) {
    final n = math.min(block, input.length - at);
    i.samples.setRange(0, n, input, at);
    expect(stft.process(i, o, length: n, onFrame: onFrame), n);
    out.addAll(o.samples.take(n));
  }
  return out;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  group('streaming transforms', () {
    test('fit sizes and intervals as the engine does', () {
      expect(dsp.StreamingTransform.fitSize(100), 128);
      expect(dsp.StreamingTransform.fitSize(1), 16);
      expect(dsp.StreamingTransform.fitInterval(0, 64), 64);
      expect(dsp.StreamingTransform.fitInterval(100, 64), 128);
      final fft = _p(dsp.StreamingFft(size: 100, offset: 3));
      expect(fft.size, 128);
      expect(fft.interval, 128);
      expect(fft.offset, 3);
      expect(fft.latency, 128);
      fft.offset = 130;
      expect(fft.offset, 2);
    });

    test('an FFT then an inverse FFT gives a sine back, size times larger '
        'and two frames later', () {
      const size = 64;
      final fft = _p(dsp.StreamingFft(size: size));
      final ifft = _p(dsp.StreamingInverseFft(size: size));
      final input = _sine(1000, 2048);
      final out = <double>[];
      final x = dsp.DspBlock(128);
      final re = dsp.DspBlock(128);
      final im = dsp.DspBlock(128);
      final y = dsp.DspBlock(128);
      for (var at = 0; at < input.length; at += 128) {
        x.samples.setRange(0, 128, input, at);
        fft.process(real: x, realOut: re, imaginaryOut: im);
        ifft.process(real: re, imaginary: im, realOut: y);
        out.addAll(y.samples);
      }
      for (var n = 0; n < input.length - 2 * size; n++) {
        expect(out[n + 2 * size], closeTo(size * input[n], 1e-3), reason: '$n');
      }
    });

    test('a cosine of c cycles per frame peaks in bins c and size - c', () {
      const size = 64;
      const c = 5;
      final fft = _p(dsp.StreamingFft(size: size));
      final x = dsp.DspBlock(2 * size);
      for (var n = 0; n < 2 * size; n++) {
        x.samples[n] = math.cos(2 * math.pi * c * n / size);
      }
      final re = dsp.DspBlock(2 * size);
      final im = dsp.DspBlock(2 * size);
      final sync = dsp.DspBlock(2 * size);
      fft.process(real: x, realOut: re, imaginaryOut: im, syncOut: sync);
      // The first frame is put out over samples size .. 2 * size - 1.
      final mags = [
        for (var k = 0; k < size; k++)
          math.sqrt(
            re.samples[size + k] * re.samples[size + k] +
                im.samples[size + k] * im.samples[size + k],
          ),
      ];
      expect(sync.samples[size + 7], 7);
      expect(mags[c], closeTo(size / 2, 1e-3));
      expect(mags[size - c], closeTo(size / 2, 1e-3));
      for (var k = 0; k < size; k++) {
        if (k != c && k != size - c) expect(mags[k], lessThan(1e-3));
      }
    });
  });

  group('stft window', () {
    test('values and a filled window', () {
      expect(dsp.Stft.windowValue(dsp.StftWindow.hanning, 0, 512), 0);
      expect(
        dsp.Stft.windowValue(dsp.StftWindow.hanning, 256, 512),
        closeTo(1, 1e-6),
      );
      expect(dsp.Stft.windowValue(dsp.StftWindow.square, 7, 512), 1);
      final w = dsp.DspBlock(16);
      dsp.Stft.fillWindow(dsp.StftWindow.triangle, w);
      expect(w.samples[0], 0);
      expect(w.samples[8], closeTo(1, 1e-6));
      expect(
        w.samples[4],
        closeTo(dsp.Stft.windowValue(dsp.StftWindow.triangle, 4, 16), 1e-7),
      );
    });
  });

  group('stft', () {
    test('settings', () {
      expect(dsp.Stft.fitSize(1000), 1024);
      expect(dsp.Stft.fitOverlap(3, 1024), 4);
      final stft = _p(dsp.Stft(size: 1000, overlap: 3, offset: 5));
      expect(stft.size, 1024);
      expect(stft.overlap, 4);
      expect(stft.hop, 256);
      expect(stft.offset, 5);
      expect(stft.bins, 513);
      expect(stft.isFullSpectrum, isFalse);
      expect(stft.latency, 1024);
      expect(stft.analysisWindow, dsp.StftWindow.hanning);
      stft.setWindow(dsp.StftWindow.hamming, dsp.StftWindow.blackman);
      expect(stft.analysisWindow, dsp.StftWindow.hamming);
      expect(stft.synthesisWindow, dsp.StftWindow.blackman);
      expect(_p(dsp.Stft(fullSpectrum: true)).bins, 512);
    });

    test('a callback that changes nothing gives the input back after the '
        'latency', () {
      final stft = _p(dsp.Stft(size: 256, overlap: 4));
      final input = _sine(440, 4096);
      var frames = 0;
      final out = _runStft(stft, input, onFrame: (_) => frames++);
      expect(frames, 4096 ~/ 64);
      expect(stft.frames, frames);
      for (var n = 0; n < input.length - 256; n++) {
        expect(out[n + 256], closeTo(input[n], 1e-4), reason: '$n');
      }
      // No callback: every frame passes on unchanged, the same output.
      final plain = _p(dsp.Stft(size: 256, overlap: 4));
      final again = _runStft(plain, input, block: 100);
      for (var n = 0; n < input.length; n++) {
        expect(again[n], closeTo(out[n], 1e-5));
      }
    });

    test('a callback that zeroes every bin gives silence', () {
      final stft = _p(dsp.Stft(size: 256));
      final out = _runStft(
        stft,
        _sine(440, 4096),
        onFrame: (frame) {
          frame.real!.clear();
          frame.imaginary!.clear();
        },
      );
      expect(_peak(out), 0);
    });

    test('the frame: the whole spectrum, the same object every frame, '
        'valid only during the callback', () {
      final stft = _p(dsp.Stft(size: 512, overlap: 4));
      final seen = <dsp.StftFrame>{};
      final reals = <dsp.DspBlock>{};
      final indexes = <int>[];
      _runStft(
        stft,
        _sine(1000, 4096),
        onFrame: (frame) {
          seen.add(frame);
          reals.add(frame.real!);
          indexes.add(frame.index);
          expect(frame.isCallbackFrame, isTrue);
          expect(frame.firstBin, 0);
          expect(frame.count, 257);
          expect(frame.bins, 257);
          expect(frame.size, 512);
          expect(frame.hop, 128);
          expect(frame.fullSpectrum, isFalse);
          expect(frame.real!.length, 257);
          expect(frame.imaginary!.length, 257);
          expect(() => frame.count = 3, throwsStateError);
          expect(() => frame.real = dsp.DspBlock(4), throwsStateError);
        },
      );
      expect(indexes, [for (var i = 0; i < 32; i++) i]);
      expect(seen, hasLength(1));
      expect(reals, hasLength(1));
      expect(() => seen.single.count, throwsStateError);
      expect(() => seen.single.real, throwsStateError);
    });

    test('a sine shows up in its bin', () {
      // 8 cycles per 512-sample frame, Hann window: a peak at bin 8 of
      // 256 * 0.5 (the window's mean).
      final stft = _p(dsp.Stft(size: 512, overlap: 2));
      var peakBin = -1;
      var peakMag = 0.0;
      _runStft(
        stft,
        [for (var n = 0; n < 2048; n++) math.sin(2 * math.pi * 8 * n / 512)],
        onFrame: (frame) {
          if (frame.index < 2) return;
          final re = frame.real!.samples;
          final im = frame.imaginary!.samples;
          for (var k = 0; k < frame.count; k++) {
            final m = math.sqrt(re[k] * re[k] + im[k] * im[k]);
            if (m > peakMag) {
              peakMag = m;
              peakBin = k;
            }
          }
        },
      );
      expect(peakBin, 8);
      expect(peakMag, closeTo(128, 0.5));
    });

    test('a throwing callback: the rest pass unchanged, the error is '
        'rethrown after the call', () {
      final stft = _p(dsp.Stft(size: 64, overlap: 4));
      final i = dsp.DspBlock(256);
      final o = dsp.DspBlock(256);
      var calls = 0;
      expect(
        () => stft.process(
          i,
          o,
          onFrame: (_) {
            calls++;
            throw const FormatException('boom');
          },
        ),
        throwsFormatException,
      );
      expect(calls, 1);
      expect(stft.frames, 256 ~/ 16);
      // The bridge is reusable afterwards.
      expect(stft.process(i, o, onFrame: (_) => calls++), 256);
      expect(calls, 1 + 16);
    });

    test('process and dispose from its own callback throw', () {
      final stft = _p(dsp.Stft(size: 64));
      final i = dsp.DspBlock(128);
      final o = dsp.DspBlock(128);
      Object? reentry;
      Object? disposal;
      stft.process(
        i,
        o,
        onFrame: (_) {
          try {
            stft.process(i, o);
          } catch (e) {
            reentry = e;
          }
          try {
            stft.dispose();
          } catch (e) {
            disposal = e;
          }
        },
      );
      expect(reentry, isStateError);
      expect(disposal, isStateError);
      expect(stft.isDisposed, isFalse);
      stft.dispose();
      expect(() => stft.process(i, o), throwsStateError);
    });

    test('runs a callback on a worker isolate', () async {
      final frames = await Isolate.run(() {
        final stft = dsp.Stft(size: 64);
        final i = dsp.DspBlock(1024);
        final o = dsp.DspBlock(1024);
        var n = 0;
        stft.process(i, o, onFrame: (_) => n++);
        stft.dispose();
        return n;
      });
      expect(frames, 1024 ~/ 16);
    });

    test('a pitch shift in the callback moves a sine up an octave', () {
      final stft = _p(dsp.Stft(size: 2048, overlap: 4));
      final shift = _p(dsp.SpectralPitchShift(ratio: 2));
      final out = _runStft(
        stft,
        _sine(440, _rate),
        onFrame: shift.processInPlace,
      );
      expect(_frequency(out.sublist(_rate ~/ 2)), closeTo(880, 5));
    });

    test('a frequency shift in the callback adds its Hz', () {
      final stft = _p(dsp.Stft(size: 2048, overlap: 4));
      final shift = _p(dsp.SpectralFreqShift(frequencyShift: 300));
      expect(shift.frequencyShift, 300);
      final out = _runStft(
        stft,
        _sine(500, _rate),
        onFrame: shift.processInPlace,
      );
      expect(_frequency(out.sublist(_rate ~/ 2)), closeTo(800, 5));
      expect(shift.angle, isNot(0));
    });

    test('a callback costs (benchmark)', () {
      const seconds = 4;
      final input = dsp.DspBlock(128);
      final output = dsp.DspBlock(128);
      double run(void Function(dsp.StftFrame)? onFrame) {
        final stft = dsp.Stft(size: 512, overlap: 4);
        // Warm up, then time.
        for (var i = 0; i < 200; i++) {
          stft.process(input, output, onFrame: onFrame);
        }
        final sw = Stopwatch()..start();
        const blocks = seconds * _rate ~/ 128;
        for (var i = 0; i < blocks; i++) {
          stft.process(input, output, onFrame: onFrame);
        }
        sw.stop();
        stft.dispose();
        return sw.elapsedMicroseconds * 1000 / blocks;
      }

      final none = run(null);
      final empty = run((_) {});
      final touch = run((frame) {
        final re = frame.real!.samples;
        final im = frame.imaginary!.samples;
        for (var k = 0; k < frame.count; k++) {
          re[k] *= 0.5;
          im[k] *= 0.5;
        }
      });
      // The hop is 128 samples: one frame per block.
      print(
        'Stft 512 / 4, per 128-sample block (one frame): no callback '
        '${none.toStringAsFixed(0)} ns, an empty Dart callback '
        '${empty.toStringAsFixed(0)} ns (+${(empty - none).toStringAsFixed(0)} '
        'ns per frame), a callback scaling 257 bins '
        '${touch.toStringAsFixed(0)} ns',
      );
      expect(empty, greaterThan(0));
    });
  });

  group('analysis and synthesis on a frame clock', () {
    test('a frame loop of your own gives the input back after the size', () {
      const size = 256;
      const overlap = 4;
      final clock = _p(dsp.FrameClock(size: size, interval: size ~/ overlap));
      final analysis = _p(dsp.StftAnalysis(size: size));
      final synthesis = _p(dsp.StftSynthesis(size: size, overlap: overlap));
      expect(analysis.bins, size ~/ 2 + 1);
      expect(synthesis.hop, size ~/ overlap);
      expect(synthesis.window, dsp.StftWindow.hanning);
      expect(synthesis.analysisWindow, dsp.StftWindow.hanning);
      final re = dsp.DspBlock(size);
      final im = dsp.DspBlock(size);
      final input = _sine(700, 4096);
      final x = dsp.DspBlock(128);
      final y = dsp.DspBlock(128);
      final out = <double>[];
      for (var at = 0; at < input.length; at += 128) {
        x.samples.setRange(0, 128, input, at);
        var done = 0;
        while (done < 128) {
          final run = math.min(clock.untilFrame(), 128 - done);
          // As the Stft runs a block: the run in and out, then the frame
          // it completed, whose output starts at the next sample.
          analysis.write(
            dsp.DspBlock.fromList(x.samples.sublist(done, done + run)),
          );
          final part = dsp.DspBlock(run);
          expect(synthesis.read(part), run);
          y.samples.setRange(done, done + run, part.samples);
          done += run;
          if (clock.advance(run)) {
            analysis.analyse();
            expect(analysis.spectrum(real: re, imaginary: im), size ~/ 2 + 1);
            synthesis.setBins(0, re, im, count: analysis.bins);
            synthesis.synthesise();
          }
        }
        out.addAll(y.samples);
      }
      for (var n = 0; n < input.length - size; n++) {
        expect(out[n + size], closeTo(input[n], 1e-4), reason: '$n');
      }
    });

    test('the frame clock schedule', () {
      final clock = _p(dsp.FrameClock(size: 8, interval: 4));
      expect(clock.size, 8);
      expect(clock.interval, 4);
      expect(clock.offset, 0);
      // The first frame started before the stream: it completes after 4.
      expect(clock.untilFrame(), 4);
      expect(clock.advance(3), isFalse);
      expect(clock.position, 3);
      expect(clock.untilFrame(), 1);
      expect(clock.advance(1), isTrue);
      expect(clock.untilFrame(), 4);
      clock.offset = 5; // modulo the interval: 1
      expect(clock.offset, 1);
      clock.reset();
      expect(clock.position, 3);
      expect(clock.untilFrame(), 1);
    });

    test('add_bins sums frames, synthesis gain and clear', () {
      final s = _p(dsp.StftSynthesis(size: 64, overlap: 2));
      expect(s.gain(0), greaterThan(0));
      final re = dsp.DspBlock.fromList(List.filled(33, 1));
      final im = dsp.DspBlock(33);
      expect(s.setBins(0, re, im), 33);
      expect(s.addBins(30, re, im), 3);
      s.clear();
      s.synthesise();
      final out = dsp.DspBlock(64);
      s.read(out);
      expect(_peak(out.samples), 0);
    });
  });

  group('frame classes', () {
    test('frame delta then frame accumulate give a frame back', () {
      final delta = _p(dsp.FrameDelta(capacity: 16));
      final accumulate = _p(dsp.FrameAccumulate(capacity: 16));
      expect(delta.capacity, 16);
      final frame = dsp.StftFrame(count: 8);
      expect(frame.bins, 8);
      expect(frame.isCallbackFrame, isFalse);
      final a = dsp.DspBlock.fromList([for (var i = 0; i < 8; i++) i * 1.0]);
      final b = dsp.DspBlock.fromList([for (var i = 0; i < 8; i++) i * 3.0]);
      final d = dsp.DspBlock(8);
      final s = dsp.DspBlock(8);
      expect(delta.processFrame(frame, a, d), 8);
      accumulate.processFrame(frame, d, s);
      expect(s.samples, a.samples);
      frame.index = 1;
      delta.processFrame(frame, b, d);
      expect(d.samples, [for (var i = 0; i < 8; i++) i * 2.0]);
      expect(delta.previous(3), 9);
      accumulate.processFrame(frame, d, s);
      expect(s.samples, b.samples);
      expect(accumulate.value(3), 9);
      expect(
        () => delta.processFrame(frame, dsp.DspBlock(4), d),
        throwsRangeError,
      );
      accumulate.wrap = true;
      expect(accumulate.wrap, isTrue);
    });

    test('frame delta block call: each 128-sample block is a frame', () {
      final delta = _p(dsp.FrameDelta());
      final x = dsp.DspBlock(256)..fill(1);
      final y = dsp.DspBlock(256);
      delta.process(x, y);
      expect(y.samples.take(128), everyElement(1));
      expect(y.samples.skip(128), everyElement(0));
    });

    test('frame average over 2 frames', () {
      final average = _p(dsp.FrameAverage(maxFrames: 4, capacity: 8));
      expect(average.maxFrames, 4);
      average.frameCount = 2;
      expect(average.frameCount, 2);
      final frame = dsp.StftFrame(count: 4);
      final x = dsp.DspBlock.fromList([2, 2, 2, 2]);
      final y = dsp.DspBlock(4);
      average.processFrame(frame, x, y);
      expect(y.samples, everyElement(1));
      frame.index = 1;
      average.processFrame(frame, x, y);
      expect(y.samples, everyElement(2));
      expect(average.value(0), 2);
    });

    test('frame smooth: centred and trailing windows', () {
      final smooth = _p(dsp.FrameSmooth(smoothness: 3));
      final frame = dsp.StftFrame(count: 5);
      final x = dsp.DspBlock.fromList([0, 0, 3, 0, 0]);
      final y = dsp.DspBlock(5);
      smooth.processCentred(frame, x, y);
      expect(y.samples, [0, 1, 1, 1, 0]);
      smooth.processFrame(frame, x, y);
      expect(y.samples[2], 1);
      expect(y.samples[4], 1);
    });

    test('frame source into frame snapshot', () {
      final source = _p(dsp.FrameSource(capacity: 8));
      source
        ..setValues([1, 2, 3])
        ..fill = 9;
      expect(source.length, 3);
      expect(source.value(1), 2);
      expect(source.value(5), 9);
      final copy = _p(dsp.FrameSource(capacity: 8))..copy(source);
      expect(copy.value(2), 3);
      expect(copy.fill, 9);
      final frame = dsp.StftFrame(count: 6);
      final out = dsp.DspBlock(6);
      expect(source.processFrame(frame, out), 6);
      expect(out.samples, [1, 2, 3, 9, 9, 9]);
      final snapshot = _p(dsp.FrameSnapshot(capacity: 8));
      expect(snapshot.values(), isEmpty);
      snapshot.processFrame(frame, out);
      expect(snapshot.frames, 1);
      expect(snapshot.bins, 6);
      expect(snapshot.values(), [1, 2, 3, 9, 9, 9]);
      expect(snapshot.value(2), 3);
      snapshot.clear();
      expect(snapshot.frames, 0);
      source.clear();
      expect(source.length, 0);
    });

    test('vectral passes frames through by default and smooths with a '
        'ramp', () {
      final v = _p(dsp.Vectral(capacity: 4));
      expect(v.capacity, 4);
      expect(v.mode, dsp.VectralMode.rampSmooth);
      expect(
        v.processSample(outputIndex: 1, inputIndex: 1, input: 5),
        closeTo(5, 1e-6),
      );
      v.setRampSmooth(2, 2);
      expect(v.rampUp, 2);
      // Half the way each frame.
      expect(
        v.processSample(outputIndex: 1, inputIndex: 1, input: 7),
        closeTo(6, 1e-6),
      );
      v.setSlide(4, 4);
      expect(v.mode, dsp.VectralMode.slide);
      v.setDeltaClip(-1, 1);
      expect(v.mode, dsp.VectralMode.deltaClip);
      expect(v.clipHighest, 1);
      v.size = 2;
      expect(v.size, 2);
      expect(v.value(1), 0);
    });

    test('the shifters on a frame of your own', () {
      final shift = _p(dsp.SpectralPitchShift(capacity: 64));
      expect(shift.ratio, 1);
      expect(shift.capacity, 64);
      final re = dsp.DspBlock.fromList(List.filled(33, 0)..[4] = 10);
      final im = dsp.DspBlock(33);
      final frame = dsp.StftFrame(
        count: 33,
        size: 64,
        hop: 16,
        real: re,
        imaginary: im,
      );
      // Ratio 1: bit for bit.
      expect(shift.processInPlace(frame), 33);
      expect(re.samples[4], 10);
      final outRe = dsp.DspBlock(33);
      final outIm = dsp.DspBlock(33);
      final freq = _p(dsp.SpectralFreqShift(capacity: 64));
      // A shift of 3 bins at 64 points and 48000 Hz.
      freq.frequencyShift = 3 * _rate / 64;
      frame.index = 0;
      freq.processFrame(
        frame,
        inReal: re,
        inImaginary: im,
        outReal: outRe,
        outImaginary: outIm,
      );
      expect(
        math.sqrt(
          outRe.samples[7] * outRe.samples[7] +
              outIm.samples[7] * outIm.samples[7],
        ),
        closeTo(10, 1e-4),
      );
      expect(outRe.samples[4], 0);
      // An in-place call needs the frame's bins.
      expect(
        () => shift.processInPlace(dsp.StftFrame(count: 33)),
        throwsArgumentError,
      );
      expect(
        () => shift.processInPlace(
          dsp.StftFrame(
            count: 33,
            real: dsp.DspBlock(8),
            imaginary: dsp.DspBlock(8),
          ),
        ),
        throwsRangeError,
      );
    });
  });
}
