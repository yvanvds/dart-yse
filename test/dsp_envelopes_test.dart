// The envelopes, ramps and sequencers of package:yse/dsp.dart (#120): ADSR
// stage transitions over rendered blocks, the segment players reach their
// targets on time, the sequencers fire where their phase says, and dispose
// is idempotent.
//
// Times are chosen as a whole number of samples at the live sample rate,
// which is measured from a phasor's slope rather than assumed.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md).
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/dsp.dart';

import 'support/engine_pin.dart';

/// The live sample rate, read from a phasor's step per sample.
double _sampleRate() {
  final p = Phasor();
  final out = DspBlock(2);
  p.process(out, frequency: 480);
  p.dispose();
  return (480 / (out.samples[1] - out.samples[0])).roundToDouble();
}

/// A 0 .. 1 ramp of [length] samples, one cycle.
DspBlock _ramp(int length) {
  final b = DspBlock(length);
  for (var i = 0; i < length; i++) {
    b.samples[i] = i / length;
  }
  return b;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  late double rate;
  double ms(int samples) => samples / rate * 1000;
  setUpAll(() => rate = _sampleRate());

  test('every envelope disposes twice without harm', () {
    final all = <DspProcessor Function()>[
      Adsr.new,
      CurveSegments.new,
      LineSegments.new,
      Zigzag.new,
      Techno.new,
      EventSequencer.new,
      Updown.new,
      ShapeEnvelope.new,
      TriggeredRamp.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
    }
  });

  group('Adsr', () {
    test('settings round-trip', () {
      final a = Adsr();
      expect(a.stage, AdsrStage.idle);
      expect((a.attack, a.decay, a.release), (0, 0, 0));
      expect(a.sustain, 1);
      expect(a.maxSustain, -1);
      a
        ..attack = 10
        ..decay = 20
        ..sustain = 0.4
        ..release = 30
        ..retrigger = 2
        ..legato = true
        ..playToEnd = true;
      expect(a.attack, closeTo(10, 1e-6));
      expect(a.decay, closeTo(20, 1e-6));
      expect(a.sustain, closeTo(0.4, 1e-6));
      expect(a.release, closeTo(30, 1e-6));
      expect(a.retrigger, closeTo(2, 1e-6));
      expect(a.legato, isTrue);
      expect(a.playToEnd, isTrue);
      a.dispose();
    });

    test('walks attack, decay, sustain, release and rest block by block', () {
      // 100 samples per segment.
      final a = Adsr()
        ..attack = ms(100)
        ..decay = ms(100)
        ..sustain = 0.5
        ..release = ms(100);
      final out = DspBlock(50);
      final gate = DspBlock(50);

      a.trigger(1);
      a.process(out, gateOut: gate);
      expect(a.started, isTrue);
      expect(a.stage, AdsrStage.attack);
      expect(a.isActive, isTrue);
      expect(gate.samples.every((g) => g == 1), isTrue);
      // A line up from 0, a 100th of the way per sample.
      expect(out.samples[0], closeTo(0.01, 1e-4));
      expect(out.samples[49], closeTo(0.5, 1e-4));

      a.process(out); // samples 50 .. 99: the attack ends at 1
      expect(a.started, isFalse);
      expect(out.samples[49], closeTo(1, 1e-4));
      expect(a.stage, AdsrStage.decay);
      a.process(out); // 100 .. 149
      expect(a.stage, AdsrStage.decay);
      expect(a.level, closeTo(0.75, 1e-4));
      a.process(out); // 150 .. 199: the decay ends at the sustain
      expect(a.stage, AdsrStage.sustain);
      expect(a.level, closeTo(0.5, 1e-4));
      a.process(out); // held
      expect(out.samples.every((x) => (x - 0.5).abs() < 1e-4), isTrue);
      expect(a.stage, AdsrStage.sustain);

      a.trigger(0);
      a.process(out, gateOut: gate);
      expect(a.stage, AdsrStage.release);
      expect(gate.samples.every((g) => g == 0), isTrue);
      expect(out.samples[49], closeTo(0.25, 1e-4));
      a.process(out); // the release ends at 0
      expect(a.stage, AdsrStage.idle);
      expect(a.finished, isTrue);
      expect(a.isActive, isFalse);
      expect(a.level, 0);
      a.process(out);
      expect(a.finished, isFalse);
      a.dispose();
    });

    test('a gate signal triggers it too', () {
      final a = Adsr()..sustain = 0.5;
      final gate = DspBlock(64)..fill(1);
      for (var i = 32; i < 64; i++) {
        gate.samples[i] = 0;
      }
      final out = DspBlock(64);
      a.processGate(out, gate: gate);
      expect(out.samples[10], closeTo(0.5, 1e-4));
      expect(out.samples[40], 0);
      a.dispose();
    });
  });

  group('segment players', () {
    test('LineSegments reaches its target on time', () {
      final l = LineSegments();
      expect(l.capacity, 128);
      l.setTarget(1, ms(100));
      final out = DspBlock(150);
      final activity = DspBlock(150);
      l.process(out, activity: activity);
      expect(out.samples[50], closeTo(0.5, 0.02));
      expect(out.samples[100], closeTo(1, 1e-4));
      expect(out.samples[149], closeTo(1, 1e-6));
      expect(activity.samples[50], 1);
      expect(activity.samples[149], 0);
      expect(l.finished, isTrue);
      expect(l.value, closeTo(1, 1e-6));

      expect(l.setSegments([0, 2], [ms(50), ms(50)]), 2);
      expect(l.remaining, 2);
      expect(l.isActive, isTrue);
      l.process(out);
      // Sample k of a segment of n is at (k + 1) / n of the way.
      expect(out.samples[49], closeTo(0, 1e-4));
      expect(out.samples[99], closeTo(2, 1e-4));
      expect(() => l.setSegments([1], []), throwsArgumentError);
      l.dispose();
    });

    test('CurveSegments bends a segment and pauses', () {
      final c = CurveSegments();
      expect(c.shape, CurveShape.power);
      expect(c.setSegments([1], [ms(100)], curves: [0.5]), 1);
      final out = DspBlock(50);
      c.process(out);
      // Curve 0.5 is the power curve f^3: 0.5^3 at the middle.
      expect(out.samples[49], closeTo(0.125, 0.01));
      c.pause();
      expect(c.isPaused, isTrue);
      c.process(out);
      expect(out.samples.every((x) => x == out.samples[0]), isTrue);
      c.resume();
      expect(c.isPaused, isFalse);
      c.process(out);
      expect(out.samples[49], closeTo(1, 1e-4));
      expect(c.finished, isTrue);
      c.jump(0.25);
      expect(c.value, closeTo(0.25, 1e-6));
      c.shape = CurveShape.exponential;
      expect(c.shape, CurveShape.exponential);
      c.dispose();
    });

    test('Zigzag plays a line and is edited', () {
      final z = Zigzag();
      expect(z.setLine([0, 1, 0], [0, ms(100), ms(100)]), 3);
      expect(z.size, 3);
      expect(z.pointValue(1), 1);
      expect(z.pointDelta(1), closeTo(ms(100), 1e-3));
      expect(z.append(0.5, ms: 10), isTrue);
      expect(z.size, 4);
      expect(z.remove(3), isTrue);
      expect(z.remove(10), isFalse);
      expect(z.setPoint(2, 0.25, ms(100)), isTrue);
      expect(z.insert(0, -1, 0), isTrue);
      expect(z.remove(0), isTrue);

      z.play();
      final out = DspBlock(250);
      final index = DspBlock(250);
      z.process(out, indexOut: index);
      expect(out.samples[50], closeTo(0.5, 0.02));
      expect(out.samples[100], closeTo(1, 0.02));
      expect(out.samples[200], closeTo(0.25, 0.02));
      expect(z.finished, isTrue);
      expect(z.ends, 1);
      expect(index.samples[50], 1);
      z
        ..loopMode = ZigzagLoop.pendulum
        ..mode = ZigzagMode.step
        ..speed = 2;
      expect(z.loopMode, ZigzagLoop.pendulum);
      expect(z.mode, ZigzagMode.step);
      expect(z.speed, 2);
      z.dispose();
    });

    test('ShapeEnvelope fits its breakpoints to the ramp', () {
      final s = ShapeEnvelope();
      expect(
        s.setBreakpoints(0, [1, 0], [ms(50), ms(50)], curves: [0, 0]),
        isTrue,
      );
      expect(s.count, 2);
      expect(s.value(0), 1);
      final out = DspBlock(100);
      s.process(_ramp(100), out);
      expect(out.samples[50], closeTo(1, 0.05));
      expect(out.samples[25], closeTo(0.5, 0.05));
      expect(out.samples[75], closeTo(0.5, 0.05));
      s.dispose();
    });

    test('TriggeredRamp runs once per trigger', () {
      final r = TriggeredRamp()..duration = ms(100);
      expect((r.start, r.end), (0, 1));
      expect(r.mode, RampDurationMode.atStart);
      final trigger = DspBlock(200)..samples[10] = 1;
      final out = DspBlock(200);
      r.process(out, trigger: trigger);
      expect(out.samples[10], closeTo(0, 1e-6));
      expect(out.samples[60], closeTo(0.5, 0.02));
      expect(out.samples[150], closeTo(1, 1e-4));
      expect(r.isRunning, isFalse);
      r.dispose();
    });

    test('Updown rises and falls in fixed times', () {
      final u = Updown()
        ..up = ms(10)
        ..down = ms(10);
      final gate = DspBlock(200);
      for (var i = 0; i < 100; i++) {
        gate.samples[i] = 1;
      }
      final out = DspBlock(200);
      u.process(gate, out);
      expect(out.samples[5], closeTo(0.5, 0.15));
      expect(out.samples[50], closeTo(1, 1e-4));
      expect(out.samples[199], closeTo(0, 1e-4));
      u.dispose();
    });
  });

  group('sequencers', () {
    test('Techno plays a step per part of the phase', () {
      final t = Techno(capacity: 4)..length = 4;
      expect(t.length, 4);
      for (var s = 0; s < 4; s++) {
        t.setPitch(s, 100.0 * (s + 1));
      }
      expect(t.pitch(2), 300);
      final out = DspBlock(400);
      final position = DspBlock(400);
      t.process(out, phase: _ramp(400), position: position);
      expect(out.samples[50], closeTo(100, 1e-3));
      expect(out.samples[150], closeTo(200, 1e-3));
      expect(out.samples[350], closeTo(400, 1e-3));
      expect(position.samples[150], inInclusiveRange(1, 2));
      // Pairs of steps swung two thirds to one third.
      expect(t.repeatPositions([0.66]), isTrue);
      expect(t.position(1), closeTo(0.33, 1e-4));
      // Out of order.
      expect(t.repeatPositions([0.5, 0.25]), isFalse);
      t.dispose();
    });

    test('EventSequencer fires its events where the phase crosses them', () {
      final s = EventSequencer();
      expect(s.add(0, 0.255, 'one'), isTrue);
      expect(s.add(0, 0.755, 'three é'), isTrue);
      expect(s.add(1, 0.5, 'other sequence'), isTrue);
      expect(s.add(0, 0.5, ''), isFalse);
      expect(s.add(0, 0.5, 'a\nb'), isFalse);
      expect(s.size, 3);
      expect(s.count(0), 2);
      expect(s.eventText(1), 'three é');
      expect(s.eventPhase(1), closeTo(0.755, 1e-6));
      expect(s.eventLength(1), 'three é'.length + 1); // é is two bytes
      expect(s.eventText(10), '');

      s.playing = true;
      expect(s.playing, isTrue);
      expect(s.process(_ramp(100)), 100);
      expect(s.fired, 2);
      expect(s.firedEvents.map((e) => e.text), ['one', 'three é']);
      expect(s.firedEvents.map((e) => e.offset), [26, 76]);
      expect(s.firedEvents.first.phase, closeTo(0.255, 1e-6));

      expect(s.remove(0, 0, 1, text: 'one'), 1);
      expect(s.clear(1), 1);
      expect(s.size, 1);
      s.select(2);
      expect(s.selected, 2);
      s.clearAll();
      expect(s.size, 0);
      s.dispose();
    });

    test('EventSequencer records into the current sequence', () {
      final s = EventSequencer()..recording = true;
      expect(s.recording, isTrue);
      s.process(_ramp(50));
      expect(s.recordEvent('rec'), isTrue);
      expect(s.size, 1);
      expect(s.eventPhase(0), closeTo(49 / 50, 1e-6));
      s.recording = false;
      expect(s.recordEvent('no'), isFalse);
      s
        ..overdubbing = true
        ..overdubbing = false;
      expect(s.overdubbing, isFalse);
      s.dispose();
    });
  });
}
