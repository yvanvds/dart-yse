// The delay lines and shifters of package:yse/dsp.dart (#122): a comb's
// impulse response rings at its delays, a delay tap reads its line exactly
// its delay late (and the same before or after the block's write), a
// sample delay delays by whole samples, the pitch shifter moves a sine to
// the ratio's frequency, the frequency shifter moves it by Hz, the tuning
// finds its nearest notes, and a retune hears and corrects a pitch.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened, so
// every processor runs at the default 48000 Hz.
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;
import 'package:yse/yse.dart' as yse;

import 'support/engine_pin.dart';

const _rate = 48000;

/// The indices of the samples of [samples] whose magnitude is above
/// [floor].
List<int> _nonZero(List<double> samples, [double floor = 1e-6]) => [
  for (var i = 0; i < samples.length; i++)
    if (samples[i].abs() > floor) i,
];

/// A sine of [hz] at amplitude [amplitude], [length] samples from phase 0.
List<double> _sine(double hz, int length, {double amplitude = 0.5}) => [
  for (var i = 0; i < length; i++)
    amplitude * math.sin(2 * math.pi * hz * i / _rate),
];

/// The frequency of [samples] from their rising zero crossings, the
/// crossings interpolated.
double _frequency(List<double> samples) {
  final crossings = <double>[];
  for (var i = 1; i < samples.length; i++) {
    final a = samples[i - 1];
    final b = samples[i];
    if (a < 0 && b >= 0) crossings.add(i - 1 + a / (a - b));
  }
  if (crossings.length < 2) return 0;
  final span = crossings.last - crossings.first;
  return (crossings.length - 1) * _rate / span;
}

/// Runs [input] through [process] in blocks of [block] samples and returns
/// the output.
List<double> _render(
  List<double> input,
  int Function(dsp.DspBlock input, dsp.DspBlock output) process, {
  int block = 128,
}) {
  final out = <double>[];
  var i = dsp.DspBlock(block);
  var o = dsp.DspBlock(block);
  for (var start = 0; start < input.length; start += block) {
    final n = math.min(block, input.length - start);
    if (n < block) {
      i = dsp.DspBlock(n);
      o = dsp.DspBlock(n);
    }
    i.samples.setAll(0, input.sublist(start, start + n));
    expect(process(i, o), n);
    out.addAll(o.samples.sublist(0, n));
  }
  return out;
}

List<double> _impulse(int length) => [
  for (var i = 0; i < length; i++) i == 0 ? 1.0 : 0.0,
];

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every delay processor disposes twice without harm', () {
    final all = <dsp.DspProcessor Function()>[
      dsp.Comb.new,
      dsp.DelayLine.new,
      dsp.DelayTap.new,
      dsp.SampleDelay.new,
      dsp.PitchShifter.new,
      dsp.Tuning.new,
      dsp.Retune.new,
      dsp.FrequencyShifter.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
      expect(() => p.handle, throwsStateError);
    }
  });

  group('Comb', () {
    test('a feedback comb rings at multiples of its delay', () {
      final comb = dsp.Comb(maximumDelay: 50)
        ..gain = 1
        ..feedbackDelay = 10
        ..feedback = 0.5;
      expect(comb.feedbackSamples, closeTo(480, 1e-3));
      final out = _render(_impulse(1500), (i, o) => comb.process(i, o));
      expect(_nonZero(out), [0, 480, 960, 1440]);
      expect(out[0], closeTo(1, 1e-6));
      expect(out[480], closeTo(0.5, 1e-6));
      expect(out[960], closeTo(0.25, 1e-6));
      expect(out[1440], closeTo(0.125, 1e-6));
      comb.dispose();
    });

    test('a feedforward comb echoes once, at its delay', () {
      final comb = dsp.Comb(maximumDelay: 50)
        ..setDelay(5)
        ..feedforward = -0.75;
      expect(comb.feedforwardDelay, 5);
      expect(comb.feedbackDelay, 5);
      final out = _render(_impulse(600), (i, o) => comb.process(i, o));
      expect(_nonZero(out), [240]);
      expect(out[240], closeTo(-0.75, 1e-6));
      comb.dispose();
    });

    test('settings clamp, and the signals set them', () {
      final comb = dsp.Comb(maximumDelay: 20)..feedback = 3;
      expect(comb.feedback, 1);
      expect(comb.maximumDelay, 20);
      expect(comb.capacity, closeTo(20, 1e-3));
      final input = dsp.DspBlock.fromList(_impulse(64));
      final out = dsp.DspBlock(64);
      final written = comb.processTeeth(
        input,
        out,
        feedforwardDelay: dsp.DspBlock(64)..fill(1),
        feedbackDelay: dsp.DspBlock(64)..fill(2),
        gain: dsp.DspBlock(64)..fill(0.5),
        feedforward: dsp.DspBlock(64)..fill(0.25),
        feedback: dsp.DspBlock(64)..fill(0),
      );
      expect(written, 64);
      expect(out.samples[0], closeTo(0.5, 1e-6));
      expect(out.samples[48], closeTo(0.25, 1e-6));
      expect(comb.feedforwardDelay, 1);
      expect(comb.feedbackDelay, 2);
      expect(comb.gain, 0.5);
      comb.dispose();
    });
  });

  group('DelayLine and DelayTap', () {
    /// Writes an impulse into [line] and reads [blocks] blocks of it
    /// through [tap] at [delay] ms, the tap before the write when
    /// [tapFirst].
    List<double> tapImpulse(
      dsp.DelayLine line,
      dsp.DelayTap tap,
      double delay, {
      int blocks = 8,
      bool tapFirst = false,
    }) {
      final input = dsp.DspBlock(128);
      final out = dsp.DspBlock(128);
      final result = <double>[];
      for (var b = 0; b < blocks; b++) {
        input.clear();
        if (b == 0) input.samples[0] = 1;
        line.beginBlock();
        if (tapFirst) {
          expect(tap.process(line, out, delay: delay), 128);
          expect(line.write(input), 128);
        } else {
          expect(line.write(input), 128);
          expect(tap.process(line, out, delay: delay), 128);
        }
        result.addAll(out.samples);
      }
      return result;
    }

    test('a tap is exactly its delay late, before or after the write', () {
      final line = dsp.DelayLine(maximumDelay: 50);
      final tap = dsp.DelayTap();
      expect(_nonZero(tapImpulse(line, tap, 10)), [480]);
      line.clear();
      expect(_nonZero(tapImpulse(line, tap, 10, tapFirst: true)), [480]);
      line.dispose();
      tap.dispose();
    });

    test('the shortest delay is one block', () {
      final line = dsp.DelayLine(maximumDelay: 50);
      final tap = dsp.DelayTap();
      expect(_nonZero(tapImpulse(line, tap, 0)), [128]);
      // A shorter block is a shorter shortest delay.
      line.clear();
      final input = dsp.DspBlock(32);
      final out = dsp.DspBlock(32);
      final result = <double>[];
      for (var b = 0; b < 4; b++) {
        input.clear();
        if (b == 0) input.samples[0] = 1;
        line.beginBlock();
        line.write(input);
        tap.process(line, out, delay: 0);
        result.addAll(out.samples);
      }
      expect(_nonZero(result), [32]);
      line.dispose();
      tap.dispose();
    });

    test('any number of taps read one line', () {
      final line = dsp.DelayLine(maximumDelay: 50);
      final taps = [dsp.DelayTap(), dsp.DelayTap()];
      final delays = [5.0, 20.0];
      final input = dsp.DspBlock(128);
      final out = dsp.DspBlock(128);
      final results = [<double>[], <double>[]];
      for (var b = 0; b < 10; b++) {
        input.clear();
        if (b == 0) input.samples[0] = 1;
        line.beginBlock();
        line.write(input);
        for (var t = 0; t < 2; t++) {
          taps[t].process(line, out, delay: delays[t]);
          results[t].addAll(out.samples);
        }
      }
      expect(_nonZero(results[0]), [240]);
      expect(_nonZero(results[1]), [960]);
      line.dispose();
      for (final t in taps) {
        t.dispose();
      }
    });

    test('a per-sample delay interpolates', () {
      final line = dsp.DelayLine(maximumDelay: 50);
      final tap = dsp.DelayTap();
      final input = dsp.DspBlock(128);
      final out = dsp.DspBlock(128);
      final delay = dsp.DspBlock(128)..fill(10);
      final result = <double>[];
      for (var b = 0; b < 8; b++) {
        input.clear();
        if (b == 0) input.samples[0] = 1;
        line.beginBlock();
        line.write(input);
        expect(tap.processSignal(line, out, delay: delay), 128);
        result.addAll(out.samples);
      }
      // Cubic interpolation at a whole-sample delay reads that sample.
      expect(result[480], closeTo(1, 1e-5));
      expect(result.fold<double>(0, (a, b) => a + b.abs()), closeTo(1, 1e-4));
      line.dispose();
      tap.dispose();
    });

    test('a block past 128 samples is refused', () {
      final line = dsp.DelayLine();
      final tap = dsp.DelayTap();
      final big = dsp.DspBlock(256);
      expect(() => line.write(big), throwsRangeError);
      expect(() => tap.process(line, big, delay: 10), throwsRangeError);
      expect(line.write(big, length: 128), 128);
      line.dispose();
      tap.dispose();
    });

    test('a frozen line loops what it holds', () {
      final line = dsp.DelayLine(maximumDelay: 10)..maximumDelay = 5;
      expect(line.maximumDelay, closeTo(5, 1e-3));
      expect(line.capacity, greaterThanOrEqualTo(10));
      final tap = dsp.DelayTap();
      final input = dsp.DspBlock(128);
      final out = dsp.DspBlock(128);
      // Record an impulse, then freeze and feed silence.
      final result = <double>[];
      for (var b = 0; b < 12; b++) {
        input.clear();
        if (b == 0) input.samples[0] = 1;
        if (b == 1) line.isFrozen = true;
        line.beginBlock();
        line.write(input);
        tap.process(line, out, delay: 5);
        result.addAll(out.samples);
      }
      expect(line.isFrozen, isTrue);
      // The impulse comes back once per loop of the line.
      expect(_nonZero(result).length, greaterThan(1));
      line.dispose();
      tap.dispose();
    });

    test('a line that cannot be made throws', () {
      expect(
        () => dsp.DelayLine(maximumDelay: double.nan),
        throwsA(isA<yse.YseException>()),
      );
    });
  });

  group('SampleDelay', () {
    test('delays by whole samples, down to none', () {
      final delay = dsp.SampleDelay(memory: 64);
      expect(delay.memory, 64);
      expect(delay.maximumDelay, 64);
      delay.delay = 3.9;
      expect(delay.delaySamples, 3);
      expect(delay.isDelayMs, isFalse);
      expect(_nonZero(_render(_impulse(16), delay.process)), [3]);
      delay
        ..clear()
        ..delay = 0;
      expect(_nonZero(_render(_impulse(16), delay.process)), [0]);
      delay.dispose();
    });

    test('a delay in ms follows the sample rate', () {
      final delay = dsp.SampleDelay(memory: 1024)..setDelayMs(10);
      expect(delay.isDelayMs, isTrue);
      expect(delay.delay, 10);
      expect(delay.delaySamples, 480);
      expect(_nonZero(_render(_impulse(600), delay.process)), [480]);
      expect(delay.processSample(0), 0);
      delay.dispose();
    });
  });

  group('PitchShifter', () {
    for (final quality in [dsp.PitchQuality.basic, dsp.PitchQuality.better]) {
      test('shifts a sine an octave up (${quality.name})', () {
        final shifter = dsp.PitchShifter(quality: quality)..ratio = 2;
        expect(shifter.quality, quality);
        expect(shifter.cents, closeTo(1200, 1e-2));
        final out = _render(_sine(220, _rate), shifter.process);
        final f = _frequency(out.sublist(_rate ~/ 2));
        expect(f, closeTo(440, 440 * 0.02));
        shifter.dispose();
      });
    }

    test('cents set the ratio, held to two octaves', () {
      final shifter = dsp.PitchShifter()..cents = -1200;
      expect(shifter.ratio, closeTo(0.5, 1e-5));
      shifter.ratio = 10;
      expect(shifter.ratio, dsp.PitchShifter.maximumRatio);
      expect(dsp.PitchShifter.centsToRatio(1200), closeTo(2, 1e-5));
      expect(dsp.PitchShifter.centsToRatio(double.nan), 1);
      for (final q in dsp.PitchQuality.values) {
        shifter.quality = q;
        expect(shifter.quality, q);
      }
      shifter.dispose();
    });

    test('disabled, it passes the input with no delay', () {
      final shifter = dsp.PitchShifter()
        ..ratio = 2
        ..isEnabled = false;
      expect(shifter.latency, 0);
      final input = _sine(440, 256);
      final out = _render(input, shifter.process);
      for (var i = 0; i < input.length; i++) {
        expect(out[i], closeTo(input[i], 1e-6));
      }
      shifter.dispose();
    });

    test('a shift block in cents', () {
      final shifter = dsp.PitchShifter()..usesCents = true;
      final shift = dsp.DspBlock(128)..fill(1200);
      final input = _sine(220, _rate);
      final out = _render(
        input,
        (i, o) => shifter.processShift(i, o, shift: shift),
      );
      expect(shifter.ratio, closeTo(2, 1e-4));
      expect(_frequency(out.sublist(_rate ~/ 2)), closeTo(440, 440 * 0.02));
      shifter.dispose();
    });
  });

  group('Tuning', () {
    test('finds the nearest enabled note', () {
      final tuning = dsp.Tuning();
      expect(tuning.size, 12);
      expect(tuning.note(1), 100);
      expect(tuning.standardPitch, 440);
      // 30 cents above A goes to A, 70 to A#.
      expect(tuning.nearest(30), 0);
      expect(tuning.nearest(70), 100);
      tuning.enabledMask = 0;
      expect(tuning.nearest(30), isNull);
      // Enable only C (degree 0): A is 900 cents above C, so C lies 900
      // cents below A.
      tuning.enable(0, true);
      expect(tuning.isEnabled(0), isTrue);
      expect(tuning.isEnabled(1), isFalse);
      expect(tuning.nearest(-800), -900);
      tuning.enableAll();
      expect(tuning.isEnabled(11), isTrue);
      tuning.dispose();
    });

    test('takes a note list, a base and MIDI notes', () {
      final tuning = dsp.Tuning()
        ..setNotes([200, 400, 500, 700, 900, 1100, 1200])
        ..base = 14;
      expect(tuning.size, 7);
      expect(tuning.note(6), 1100);
      expect(tuning.base, 2);
      tuning.enabledMask = 0;
      // A note falls on degree (note - base) mod size: 62 on degree 4.
      tuning.midiNote(62, 100);
      expect(tuning.enabledMask, 1 << ((62 - 2) % 7));
      tuning.midiNote(62, 0);
      expect(tuning.enabledMask, 0);
      tuning.chromatic();
      expect(tuning.size, 12);
      expect(dsp.Tuning.ratioToCents(2), closeTo(1200, 1e-3));
      expect(dsp.Tuning.ratioToCents(-1), 0);
      tuning.dispose();
    });

    test('takes the pitch classes of a music scale', () {
      final scale = yse.Scale()
        ..add(60)
        ..add(64)
        ..add(67);
      final tuning = dsp.Tuning()..setScale(scale);
      // C, E and G: three degrees, all enabled.
      expect(tuning.base, 0);
      expect(tuning.size, 3);
      expect([tuning.note(1), tuning.note(2)], [400, 700]);
      expect(tuning.enabledMask & 7, 7);
      // Without C, C stays degree 0, disabled.
      scale
        ..clear()
        ..add(62);
      tuning.setScale(scale);
      expect(tuning.size, 2);
      expect(tuning.note(1), 200);
      expect(tuning.isEnabled(0), isFalse);
      expect(tuning.isEnabled(1), isTrue);
      scale.dispose();
      expect(() => tuning.setScale(scale), throwsStateError);
      tuning.dispose();
    });
  });

  group('Retune', () {
    test('hears a detuned sine and pulls it onto the note', () {
      final tuning = dsp.Tuning();
      final retune = dsp.Retune()
        ..pitchDetection = true
        ..setTuning(tuning);
      // 440 Hz plus 40 cents.
      final hz = 440 * math.pow(2, 40 / 1200).toDouble();
      final pitch = dsp.DspBlock(128);
      final input = dsp.DspBlock(128);
      final output = dsp.DspBlock(128);
      final source = _sine(hz, _rate);
      final out = <double>[];
      for (var start = 0; start < source.length; start += 128) {
        input.samples.setAll(0, source.sublist(start, start + 128));
        expect(retune.process(input, output, pitch: pitch), 128);
        out.addAll(output.samples);
      }
      expect(retune.frequency, closeTo(hz, 2));
      expect(pitch.samples.last, closeTo(hz, 2));
      expect(retune.correction, closeTo(-40, 2));
      expect(_frequency(out.sublist(_rate ~/ 2)), closeTo(440, 4));
      final copy = retune.copyTuning();
      expect(copy.size, 12);
      copy.dispose();
      retune.dispose();
      tuning.dispose();
    });

    test('settings round-trip', () {
      final retune = dsp.Retune(quality: dsp.PitchQuality.good)
        ..amount = 50
        ..threshold = 10
        ..slur = 20
        ..bypass = 30
        ..period = 512;
      expect(retune.quality, dsp.PitchQuality.good);
      expect(retune.amount, 50);
      expect(retune.threshold, 10);
      expect(retune.slur, 20);
      expect(retune.bypass, 30);
      expect(retune.period, 512);
      expect(retune.ambience, closeTo(0.3, 1e-6));
      retune.amount = 500;
      expect(retune.amount, 100);
      retune.isEnabled = false;
      expect(retune.isEnabled, isFalse);
      expect(retune.latency, 0);
      retune.dispose();
    });
  });

  group('FrequencyShifter', () {
    test('moves a sine up and down by the shift', () {
      final shifter = dsp.FrequencyShifter()..shift = 200;
      final input = dsp.DspBlock(128);
      final up = dsp.DspBlock(128);
      final down = dsp.DspBlock(128);
      final source = _sine(1000, _rate);
      final ups = <double>[];
      final downs = <double>[];
      for (var start = 0; start < source.length; start += 128) {
        input.samples.setAll(0, source.sublist(start, start + 128));
        expect(shifter.process(input, up: up, down: down), 128);
        ups.addAll(up.samples);
        downs.addAll(down.samples);
      }
      expect(_frequency(ups.sublist(_rate ~/ 4)), closeTo(1200, 5));
      expect(_frequency(downs.sublist(_rate ~/ 4)), closeTo(800, 5));
      final one = shifter.processSample(0.5);
      expect(one.up.isFinite && one.down.isFinite, isTrue);
      shifter.resetPhase(0.25);
      expect(shifter.phase, closeTo(0.25, 1e-6));
      shifter.dispose();
    });
  });
}
