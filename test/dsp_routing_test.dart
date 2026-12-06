// The signal routing classes of package:yse/dsp.dart (#122): the selector
// picks and routes by channel, set or read per sample, the mix matrix sums
// its inputs at each crosspoint's gain (ramped, exclusive), and the voice
// allocator follows its free / busy / skip / steal policy.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened, so
// every processor runs at the default 48000 Hz.
@TestOn('vm')
library;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;

import 'support/engine_pin.dart';

dsp.DspBlock _const(double value, [int length = 8]) =>
    dsp.DspBlock(length)..fill(value);

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every routing processor disposes twice without harm', () {
    final all = <dsp.DspProcessor Function()>[
      dsp.SignalSelector.new,
      dsp.MixMatrix.new,
      dsp.VoiceAllocator.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
      expect(() => p.handle, throwsStateError);
    }
  });

  group('SignalSelector', () {
    test('selects the open input', () {
      final s = dsp.SignalSelector(channels: 3, open: 2);
      expect(s.channels, 3);
      expect(s.open, 2);
      final inputs = [_const(1), _const(2), _const(3)];
      final out = dsp.DspBlock(8);
      expect(s.select(inputs, out), 8);
      expect(out.samples, everyElement(2));
      s.next();
      expect(s.open, 3);
      s.select(inputs, out);
      expect(out.samples, everyElement(3));
      // A null input is silent; past the list too.
      s.select([inputs[0], inputs[1], null], out);
      expect(out.samples, everyElement(0));
      s.open = 2;
      s.select([inputs[0]], out);
      expect(out.samples, everyElement(0));
      s.open = 0;
      s.select(inputs, out);
      expect(out.samples, everyElement(0));
      expect(s.gain(1), 0);
      s.dispose();
    });

    test('routes to the open output, silence to the others', () {
      final s = dsp.SignalSelector(channels: 3, open: 3);
      final outs = [_const(9), _const(9), _const(9)];
      expect(s.route(_const(0.5), outs), 8);
      expect(outs[0].samples, everyElement(0));
      expect(outs[1].samples, everyElement(0));
      expect(outs[2].samples, everyElement(0.5));
      // A null output is not written.
      final kept = _const(9);
      s.route(_const(0.5), [kept, null, outs[2]]);
      expect(kept.samples, everyElement(0));
      s.dispose();
    });

    test('reads the channel per sample from a control signal', () {
      final s = dsp.SignalSelector(channels: 3);
      final inputs = [_const(1), _const(2), _const(3)];
      final control = dsp.DspBlock.fromList([1, 1, 2.5, 2, 3, 9, 0, -1]);
      final out = dsp.DspBlock(8);
      expect(s.selectSignal(inputs, out, control: control), 8);
      expect(out.samples, [1, 1, 2, 2, 3, 3, 0, 0]);
      final outs = [dsp.DspBlock(8), dsp.DspBlock(8), dsp.DspBlock(8)];
      expect(s.routeSignal(_const(1), outs, control: control), 8);
      expect(outs[1].samples, [0, 0, 1, 1, 0, 0, 0, 0]);
      s.dispose();
    });

    test('step mode, ramps and the channel helpers', () {
      expect(dsp.SignalSelector.channelOf(2.7, 3), 2);
      expect(dsp.SignalSelector.channelOf(9, 3), 3);
      expect(dsp.SignalSelector.channelOf(0.5, 3), 0);
      expect(dsp.SignalSelector.channelOf(double.nan, 3), 0);
      expect(dsp.SignalSelector.nextChannel(3, 3), 1);
      expect(dsp.SignalSelector.nextChannel(0, 3), 1);
      expect(dsp.SignalSelector.nextChannel(1, 3), 2);
      final s = dsp.SignalSelector(channels: 2, open: 1)
        ..rampTime = 1
        ..open = 2;
      expect(s.rampTime, 1);
      final out = dsp.DspBlock(24);
      s.select([_const(0, 24), _const(1, 24)], out);
      // A 1 ms crossfade is 48 samples: half way through 24.
      expect(s.gain(2), closeTo(0.5, 0.05));
      expect(out.samples.last, closeTo(0.5, 0.05));
      s
        ..rampTime = 0
        ..stepMode = true;
      expect(s.stepMode, isTrue);
      s.dispose();
    });
  });

  group('MixMatrix', () {
    test('every output is the sum of its inputs times their gains', () {
      final m = dsp.MixMatrix(inputs: 2, outputs: 2)
        ..rampTime = 0
        ..setGain(0, 0, 0.5)
        ..setGain(1, 0, 0.25)
        ..setGain(1, 1, 2);
      expect(m.inputs, 2);
      expect(m.outputs, 2);
      final outs = [dsp.DspBlock(8), dsp.DspBlock(8)];
      expect(m.process([_const(1), _const(1)], outs), 8);
      expect(outs[0].samples, everyElement(0.75));
      expect(outs[1].samples, everyElement(2));
      expect(m.gain(1, 0), 0.25);
      expect(m.target(1, 1), 2);
      // A null input is silent.
      m.process([null, _const(1)], outs);
      expect(outs[0].samples, everyElement(0.25));
      m.dispose();
    });

    test('a change ramps over the ramp time, or its own', () {
      final m = dsp.MixMatrix()..setGain(0, 0, 1);
      expect(m.rampTime, 10);
      expect(m.isRamping, isTrue);
      final out = dsp.DspBlock(240);
      m.process([_const(1, 240)], [out]);
      // 10 ms is 480 samples: half way after 240.
      expect(m.gain(0, 0), closeTo(0.5, 0.01));
      expect(out.samples.last, closeTo(0.5, 0.01));
      expect(m.target(0, 0), 1);
      m.setGain(0, 0, 0, ramp: 0);
      m.process([_const(1, 240)], [out]);
      expect(out.samples, everyElement(0));
      expect(m.isRamping, isFalse);
      m.dispose();
    });

    test('connections, exclusive mode and clear', () {
      final m = dsp.MixMatrix(inputs: 2, outputs: 2, defaultGain: 0.5)
        ..rampTime = 0
        ..exclusive = dsp.MixExclusive.outputs;
      expect(m.defaultGain, 0.5);
      expect(m.exclusive, dsp.MixExclusive.outputs);
      for (final e in dsp.MixExclusive.values) {
        m.exclusive = e;
        expect(m.exclusive, e);
      }
      m.exclusive = dsp.MixExclusive.outputs;
      m.connect(0, 1);
      expect(m.target(0, 1), 0.5);
      // Output 1 hears one input at a time.
      m.connect(1, 1);
      expect(m.target(1, 1), 0.5);
      expect(m.target(0, 1), 0);
      m.disconnect(1, 1);
      expect(m.target(1, 1), 0);
      m
        ..connect(0, 0)
        ..clear();
      expect(m.target(0, 0), 0);
      m.dispose();
    });

    test('an output past the list, and more blocks than before', () {
      final m = dsp.MixMatrix(inputs: 3, outputs: 3)
        ..rampTime = 0
        ..setGain(2, 2, 1);
      final outs = [dsp.DspBlock(4), dsp.DspBlock(4), dsp.DspBlock(4)];
      expect(m.process([_const(1, 4)], [outs[0]]), 4);
      expect(m.process([_const(1, 4), null, _const(3, 4)], outs), 4);
      expect(outs[2].samples, everyElement(3));
      expect(
        () => m.process([_const(1, 4)], [dsp.DspBlock(2)], length: 4),
        throwsRangeError,
      );
      m.dispose();
    });
  });

  group('VoiceAllocator', () {
    test('prefers the lowest free voice, then steals the oldest', () {
      final v = dsp.VoiceAllocator(capacity: 3);
      expect(v.capacity, 3);
      expect(v.voices, 3);
      expect(v.steal, isFalse);
      expect(v.noteOn(60).voice, 0);
      expect(v.noteOn(62).voice, 1);
      expect(v.noteOn(64).voice, 2);
      expect(v.held, 3);
      final none = v.noteOn(65);
      expect(none.voice, dsp.VoiceAllocator.noVoice);
      expect(none.stolen, isFalse);
      v.steal = true;
      final stolen = v.noteOn(65);
      expect(stolen.voice, 0);
      expect(stolen.stolen, isTrue);
      expect(stolen.stolenPitch, 60);
      expect(v.pitch(0), 65);
      expect(v.noteOff(62), 1);
      expect(v.holds(1), isFalse);
      expect(v.holds(0), isTrue);
      expect(v.noteOff(99), dsp.VoiceAllocator.noVoice);
      expect(v.releaseAll(), [(voice: 0, pitch: 65), (voice: 2, pitch: 64)]);
      expect(v.held, 0);
      v.dispose();
    });

    test('busy and skip flags', () {
      final v = dsp.VoiceAllocator(capacity: 4);
      expect(v.choose(busy: [true, true]), 2);
      expect(v.choose(skip: [true, false, true]), 1);
      // Flags past the capacity are ignored.
      expect(v.choose(busy: [true, true, true, true, false, false]), -1);
      final a = v.noteOn(60, busy: [true], skip: [false, true]);
      expect(a.voice, 2);
      v
        ..touch(3)
        ..steal = true
        ..voices = 2;
      expect(v.voices, 2);
      v.noteOn(61);
      // Voices 0 and 1 both held now; the oldest of them is stolen.
      v.noteOn(62);
      expect(v.noteOn(63, skip: [true]).voice, 1);
      v.release(1);
      expect(v.holds(1), isFalse);
      v.reset();
      expect(v.held, 0);
      expect(v.voices, 2);
      v.dispose();
    });

    test('a pool needs a voice', () {
      expect(() => dsp.VoiceAllocator(capacity: 0), throwsRangeError);
    });
  });
}
