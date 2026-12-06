// The sampling processors of package:yse/dsp.dart (#123): the classes that
// read and write shared sample buffers (index access, table and transfer
// lookups, wave reader, FIR filter, stutter, recorder, players), the
// offline time stretch and the waveform view, plus the two calls of earlier
// categories that take a buffer: Cycle.setBuffer and PlotData.processBuffer.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened, so
// every processor runs at the default 48000 Hz.
@TestOn('vm')
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;

import 'support/engine_pin.dart';

/// A private one-channel buffer at 48000 Hz holding [values].
dsp.SampleBuffer _buffer(List<double> values, {double sampleRate = 48000}) {
  final b = dsp.SampleBuffer(frames: values.length, sampleRate: sampleRate)
    ..copyIn(0, values);
  addTearDown(b.dispose);
  return b;
}

/// [p], disposed after the test.
T _p<T extends dsp.DspProcessor>(T p) {
  addTearDown(p.dispose);
  return p;
}

dsp.DspBlock _block(List<double> values) => dsp.DspBlock.fromList(values);

double _peak(Iterable<double> samples) =>
    samples.fold(0.0, (m, s) => math.max(m, s.abs()));

void main() {
  setUpAll(noticeUnpinnedEngine);

  test('every sampling processor disposes twice without harm', () {
    final all = <dsp.DspProcessor Function()>[
      dsp.SampleReader.new,
      dsp.SampleWriter.new,
      dsp.SampleAccess.new,
      dsp.SampleIndexWriter.new,
      dsp.SampleIndexReader.new,
      dsp.TableLookup.new,
      dsp.TransferLookup.new,
      dsp.WaveReader.new,
      dsp.FirFilter.new,
      dsp.Stutter.new,
      dsp.BufferRecorder.new,
      dsp.BufferPlayer.new,
      dsp.GroovePlayer.new,
      dsp.TimeStretch.new,
      dsp.WaveformView.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
      expect(() => p.handle, throwsStateError);
    }
  });

  test('a disposed buffer cannot be bound', () {
    final b = dsp.SampleBuffer(frames: 4)..dispose();
    final player = _p(dsp.BufferPlayer());
    expect(() => player.setBuffer(b), throwsStateError);
    player.setBuffer(null);
  });

  group('SampleAccess', () {
    test('reads and writes one sample through a writer', () {
      final b = _buffer([0, 0, 0, 0]);
      final w = _p(dsp.SampleWriter(b));
      final a = _p(dsp.SampleAccess());
      expect(a.channel, 0);
      expect(a.clip, isTrue);
      expect(a.write(w, 1, 3), isTrue);
      expect(a.read(w, 1), 1, reason: 'clipped to 1');
      a.clip = false;
      a.write(w, 2, -3);
      expect(a.read(w, 2), -3);
      expect(a.read(w, 9), isNull);
      expect(a.write(w, -1, 1), isFalse);
      expect(b.copyOut(0), [0, 1, -3, 0]);
    });
  });

  group('SampleIndexWriter and SampleIndexReader', () {
    test('write at indexes, read at indexes', () {
      final b = _buffer(List.filled(8, 0));
      final w = _p(dsp.SampleIndexWriter())..setBuffer(b);
      expect(w.channel, 0);
      expect(w.process(_block([1, 2, 3]), _block([0, 2, 4])), 3);
      expect(b.copyOut(0), [1, 0, 2, 0, 3, 0, 0, 0]);
      expect(w.process(_block([9]), _block([-1])), 0, reason: 'below 0');
      expect(w.processValue(5, _block([1, 3])), 2);
      expect(w.processIndex(_block([6, 7]), 5), greaterThan(0));
      expect(b.copyOut(0), [1, 5, 2, 5, 3, 7, 0, 0]);
      expect(w.write(4, 7), isTrue);
      expect(w.write(4, 70), isFalse);

      final r = _p(dsp.SampleIndexReader())..setBuffer(b);
      expect(r.read(5), 7);
      expect(r.read(5.9), 7, reason: 'truncated');
      expect(r.read(99), 4, reason: 'held inside the buffer');
      final out = dsp.DspBlock(3);
      expect(r.process(out, indexes: _block([0, 1, 2])), 3);
      expect(out.samples, [1, 5, 2]);
      r.processIndex(out, index: 3);
      expect(out.samples, everyElement(5));
      r.setBuffer(null);
      expect(r.read(1), 0);
    });
  });

  group('TableLookup', () {
    test('a buffer as a table, read by index and stepped', () {
      final b = _buffer([10, 20, 30, 40]);
      final t = _p(dsp.TableLookup())..setBuffer(b);
      expect(t.mode, dsp.TableMode.lookup);
      expect(t.interp, dsp.TableInterp.none);
      expect(t.extend, dsp.TableExtend.zero);
      expect(t.read(1), 20);
      expect(t.read(9), 0);
      t.extend = dsp.TableExtend.extend;
      expect(t.read(9), 40);
      t.interp = dsp.TableInterp.linear;
      expect(t.read(1.5), closeTo(25, 1e-4));
      final out = dsp.DspBlock(2);
      expect(t.process(_block([0, 2]), out), 2);
      expect(out.samples, [10, 30]);

      t
        ..mode = dsp.TableMode.increment
        ..goTo(0);
      t.next();
      expect(t.position, 0, reason: 'goes to the waiting goTo index');
      t.next();
      expect(t.position, 1);
      t.prev();
      t.prev();
      expect(t.position, 3, reason: 'below 0 to the end');
      expect(t.hasInputMap, isFalse);
      t.setInputMap(0, 1);
      expect(t.hasInputMap, isTrue);
      t.clearInputMap();
      expect(t.hasInputMap, isFalse);
      t.range = 64;
      expect(t.range, 64);
      t.signedRange = true;
      expect(t.signedRange, isTrue);
      t.trigger = dsp.TableTrigger.change;
      expect(t.trigger, dsp.TableTrigger.change);
      t.processPosition(out);
    });
  });

  group('TransferLookup', () {
    test('a buffer as a transfer function', () {
      // A ramp from -1 to 1 over 5 frames: the identity.
      final b = _buffer([-1, -0.5, 0, 0.5, 1]);
      final t = _p(dsp.TransferLookup())..setBuffer(b);
      t.size = 5;
      expect(t.size, 5);
      expect(t.offset, 0);
      expect(t.read(0), closeTo(0, 1e-5));
      expect(t.read(0.5), closeTo(0.5, 1e-5));
      final out = dsp.DspBlock(2);
      expect(t.process(_block([-1, 1]), out), 2);
      expect(out.samples[0], closeTo(-1, 1e-5));
      t.processValue(out, x: 0.25);
      expect(out.samples, everyElement(closeTo(0.25, 1e-5)));
    });
  });

  group('WaveReader', () {
    test('a region read as one cycle', () {
      final b = dsp.SampleBuffer(channels: 2, frames: 480)
        ..fillSine(cosine: true);
      addTearDown(b.dispose);
      final w = _p(dsp.WaveReader(channels: 2))..setBuffer(b);
      expect(w.channels, 2);
      w.channels = 1;
      expect(w.channels, 1);
      w.channels = 2;
      expect(w.interp, dsp.WaveInterp.linear);
      expect(w.read(0, 0, 0), closeTo(1, 1e-3));
      expect(w.read(1, 0.5, 0), closeTo(-1, 1e-2));
      final left = dsp.DspBlock(2);
      final right = dsp.DspBlock(2);
      expect(w.process(_block([0, 0.5]), [left, right]), 2);
      expect(left.samples[0], closeTo(1, 1e-3));
      expect(right.samples[1], closeTo(-1, 1e-2));
      expect(w.processRows(_block([0, 0]), _block([0, 0]), [left]), 2);
      w.rows = 2;
      expect(w.rows, 2);
      w.start = 1;
      w.end = 5;
      expect(w.start, 1);
      expect(w.end, 5);
    });
  });

  group('FirFilter', () {
    test('taps read from a buffer', () {
      final b = _buffer([1, 0.5, 0.25]);
      final f = _p(dsp.FirFilter())..setBuffer(b);
      final out = dsp.DspBlock(4);
      f.process(_block([1, 0, 0, 0]), out);
      expect(out.samples, everyElement(0), reason: 'size 0 is silence');
      f
        ..size = 3
        ..clear();
      f.process(_block([1, 0, 0, 0]), out);
      expect(out.samples, [1, 0.5, 0.25, 0]);
      expect(f.taps, 3);
      // A change of the buffer is heard from the next block.
      b.copyIn(0, [2]);
      f.clear();
      f.process(_block([1, 0, 0, 0]), out);
      expect(out.samples.first, 2);
      f.processValue(out, x: 0);
    });
  });

  group('Stutter', () {
    test('records, copies a fragment on a trigger, replays it', () {
      final s = _p(dsp.Stutter(capacity: 1000, outputs: 2));
      expect(s.capacity, 1000);
      expect(s.outputs, 2);
      s
        ..maxSize = 100
        ..size = 4;
      expect(s.size, 4);
      expect(s.positive, isTrue);
      final input = _block([1, 2, 3, 4, 5, 6, 7, 8]);
      final out = dsp.DspBlock(8);
      s.processPhase(input, [out]);
      s.trigger();
      s.processPhase(input, [out]);
      expect(s.length, 4);
      expect(s.fragment(), hasLength(4));
      expect(s.droppedOut, isFalse);
      s.process(input, [out, null], phases: [_block(List.filled(8, 0))]);

      final b = _buffer(List.filled(8, 0));
      final w = _p(dsp.SampleWriter(b));
      expect(s.copyTo(w, frame: 2), 4);
      expect(b.copyOut(0).sublist(2, 6), s.fragment());
      s.clear();
    });
  });

  group('BufferRecorder', () {
    test('records into a buffer, once and over several channels', () {
      final b = _buffer(List.filled(8, 0));
      final r = _p(dsp.BufferRecorder())..setBuffer(b);
      expect(r.recording, isFalse);
      r.record(true);
      final sync = dsp.DspBlock(4);
      expect(r.process(_block([1, 2, 3, 4]), sync: sync), 4);
      expect(r.recording, isTrue);
      expect(r.position, 4);
      expect(b.copyOut(0).sublist(0, 4), [1, 2, 3, 4]);
      expect(sync.samples.last, greaterThan(sync.samples.first));
      r.process(_block([5, 6, 7, 8, 9]));
      expect(r.recording, isFalse, reason: 'stopped at the end');
      expect(b.copyOut(0), [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(r.region, (start: 0, end: 8));

      final two = dsp.SampleBuffer(channels: 2, frames: 4);
      addTearDown(two.dispose);
      r
        ..setBuffer(two)
        ..record(true);
      r.processChannels([
        _block([1, 1, 1, 1]),
        _block([2, 2, 2, 2]),
      ]);
      expect(two.copyOut(1), [2, 2, 2, 2]);
      r.loop = true;
      r.append = true;
      r.setLoopPoints(0, 0);
      expect(r.loop && r.append, isTrue);
      r.reset();
    });
  });

  group('BufferPlayer', () {
    test('plays a buffer from start to end, then is done', () {
      final b = _buffer([1, 2, 3, 4, 5, 6]);
      final p = _p(dsp.BufferPlayer())..setBuffer(b);
      expect(p.playing, isFalse);
      final out = dsp.DspBlock(4);
      p.process([out]);
      expect(out.samples, everyElement(0), reason: 'stopped');
      p.start();
      expect(p.playing, isTrue);
      expect(p.process([out]), 4);
      expect(out.samples, [1, 2, 3, 4]);
      p.process([out]);
      expect(p.done, isTrue);
      expect(p.playing, isFalse);

      p.start(startMs: 0, endMs: -1);
      p.pause();
      expect(p.paused, isTrue);
      p.resume();
      p.stop();
      expect(p.done, isFalse);
      // At given positions (ms into the buffer).
      final ms = 1000 / 48000;
      expect(p.processPositions(_block([0, 2 * ms]), [out]), 2);
      expect(out.samples[0], closeTo(1, 1e-4));
      expect(out.samples[1], closeTo(3, 1e-3));

      p.channels = 2;
      expect(p.channels, 2);
      p.loop = true;
      p.loopInterp = true;
      p.interpTime = 10;
      expect(p.interpTime, 10);
    });

    test('a bound player outlives every handle on its buffer', () {
      final b = dsp.SampleBuffer(frames: 256)..fill(0.5);
      final p = _p(dsp.BufferPlayer())..setBuffer(b);
      b.dispose();
      p.start();
      final out = dsp.DspBlock(128);
      p.process([out]);
      expect(out.samples, everyElement(0.5));
    });
  });

  group('GroovePlayer', () {
    test('plays at a speed, loops, and reports sync', () {
      final b = _buffer([0, 1, 2, 3, 4, 5, 6, 7]);
      final g = _p(dsp.GroovePlayer())..setBuffer(b);
      final out = dsp.DspBlock(4);
      final sync = dsp.DspBlock(4);
      expect(g.processSpeed(1, [out], sync: sync), 4);
      expect(out.samples, [0, 1, 2, 3]);
      expect(g.playing, isTrue);
      g.loop = dsp.GrooveLoop.on;
      expect(g.loop, dsp.GrooveLoop.on);
      g.processSpeed(1, [out]);
      g.processSpeed(1, [out]);
      expect(out.samples, [0, 1, 2, 3], reason: 'looped');
      g.setPosition(0);
      g.process(_block([2, 2]), [out]);
      expect(out.samples.sublist(0, 2), [0, 2]);
      g.stop();
      expect(g.playing, isFalse);
      g.processPhaseValue(0.5, [out]);
      expect(out.samples, everyElement(0), reason: 'stopped: silence');
      g.startLoop();
      g.processPhaseValue(0.5, [out]);
      expect(out.samples, everyElement(4));
      g.processPhase(_block([0, 0.25]), [out]);
      expect(out.samples[1], 2);
      g
        ..setLoopPoints(0, 0)
        ..loopStart = 0
        ..reset()
        ..startLoop()
        ..endLoop();
      g.channels = 3;
      expect(g.channels, 3);
    });
  });

  group('TimeStretch', () {
    test('render stretches one channel', () {
      final t = _p(dsp.TimeStretch());
      t.stretch = 2;
      expect(t.stretch, 2);
      const frames = 9600;
      final input = dsp.DspBlock(frames);
      for (var i = 0; i < frames; i++) {
        input.samples[i] = 0.5 * math.sin(2 * math.pi * 440 * i / 48000);
      }
      final full = t.outputFrames(frames);
      expect(full, closeTo(2 * frames, 2));
      final output = dsp.DspBlock(full);
      final progress = <double>[];
      final n = t.render(
        input,
        output,
        rate: 48000,
        onProgress: (done) {
          progress.add(done);
          return true;
        },
      );
      expect(n, full);
      expect(_peak(output.samples), greaterThan(0.1));
      expect(progress, isNotEmpty);
      expect(t.frameSize(48000), greaterThan(0));
      expect(t.overlap(), greaterThan(0));

      // Stopped by the callback: 0, nothing written.
      output.clear();
      expect(t.render(input, output, rate: 48000, onProgress: (_) => false), 0);
      expect(_peak(output.samples), 0);
      // A callback that throws stops the render and rethrows.
      expect(
        () => t.render(
          input,
          output,
          rate: 48000,
          onProgress: (_) => throw StateError('boom'),
        ),
        throwsStateError,
      );
    });

    test('process stretches a buffer in one change', () {
      final source = dsp.SampleBuffer(frames: 4800)..fillSine(cycles: 40);
      final target = dsp.SampleBuffer();
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final t = _p(dsp.TimeStretch())..stretch = 0.5;
      expect(t.process(source, target), isTrue);
      expect(target.frames, closeTo(2400, 2));
      expect(t.process(source, target, onProgress: (_) => false), isFalse);
      expect(target.frames, closeTo(2400, 2), reason: 'left as it was');
    });

    test('markers: a time map, refused with a reason', () {
      final t = _p(dsp.TimeStretch());
      expect(t.markers, isEmpty);
      const map = [
        dsp.StretchMarker(0, 0),
        dsp.StretchMarker(100, 200, pitch: 1.5),
      ];
      expect(t.setMarkers(map), isNull);
      expect(t.markers, map);
      final refused = t.setMarkers(const [
        dsp.StretchMarker(0, 0),
        dsp.StretchMarker(100, 200),
        dsp.StretchMarker(50, 300),
      ]);
      expect(refused, isNotNull);
      expect(refused!.error, dsp.StretchMarkerError.sourceOrder);
      expect(refused.index, 2);
      expect(t.markers, map, reason: 'a refused list changes nothing');
      expect(dsp.TimeStretch.describe(refused.error), isNotEmpty);
      t.clearMarkers();
      expect(t.markers, isEmpty);
      t
        ..quality = dsp.StretchQuality.best
        ..mode = dsp.StretchMode.polyphonic
        ..pitchCorrection = true
        ..standardPitch = 442
        ..slurTime = 5
        ..setCents(1200);
      expect(t.pitch, closeTo(2, 1e-4));
      expect(t.quality, dsp.StretchQuality.best);
      expect(t.mode, dsp.StretchMode.polyphonic);
    });
  });

  group('WaveformView', () {
    test('display, selection, mouse and line', () {
      final v = _p(dsp.WaveformView())..setShape(48000, 48000);
      expect(v.frames, 48000);
      expect(v.bufferLength, closeTo(1000, 1e-6));
      expect(v.wholeBuffer, isTrue);
      final shown = v.setDisplayStart(100);
      expect(shown.link, isTrue, reason: 'a display change reports all four');
      expect(v.displayStart, 100);
      v.setDisplayLength(500);
      expect(v.displayLength, 500);
      expect(v.wholeBuffer, isFalse);
      v.reset();
      expect(v.displayStart, 0);

      expect(v.mode, dsp.WaveformMode.select);
      v.mouse(0.25, 0, dsp.WaveformMouse.down);
      final drag = v.mouse(0.5, 0, dsp.WaveformMouse.drag);
      expect(drag.selection, isTrue);
      expect(v.selectionStart, closeTo(250, 1));
      expect(v.selectionEnd, closeTo(500, 1));
      v.mouse(0.5, 0, dsp.WaveformMouse.up);
      v.setSelectionEnd(750);
      v.undo();
      expect(v.selectionEnd, closeTo(500, 1));
      final linked = v.link(selectionStart: 10);
      expect(v.selectionStart, 10);
      expect(linked.toString(), startsWith('WaveformEvent('));

      v.setLine(250);
      expect(v.line, 250);
      v.setLine(-1);
      expect(v.line, -1);

      v.snap = dsp.WaveformSnap.grid;
      v.grid = 100;
      expect(v.snapped(140), closeTo(100, 1e-6));
      v.setTempo(90, 3);
      expect(v.tempo, 90);
      expect(v.beats, 3);
      v.fitTempo();
      expect(v.unit, dsp.WaveformUnit.bpm);
      expect(v.amplitude(0.5), isA<double>());
    });

    test('draws into a buffer through a writer', () {
      final b = _buffer(List.filled(100, 0));
      final w = _p(dsp.SampleWriter(b));
      final v = _p(dsp.WaveformView())..mode = dsp.WaveformMode.draw;
      v.mouse(0.5, 0.5, dsp.WaveformMouse.down, writer: w);
      final e = v.mouse(0.6, 0.5, dsp.WaveformMouse.drag, writer: w);
      expect(e.edited, isTrue);
      expect(v.frames, 100, reason: 'the writer gives the shape');
      expect(_peak(b.copyOut(0)), greaterThan(0));
    });
  });

  group('the calls of earlier categories that take a buffer', () {
    test('Cycle.setBuffer reads a buffer as its table', () {
      final b = dsp.SampleBuffer(frames: 512)..fill(0.25);
      final c = _p(dsp.Cycle());
      c.setBuffer(b);
      b.dispose();
      final out = dsp.DspBlock(128);
      c.process(out, frequency: 100, phase: 0);
      expect(c.tableSize, 512, reason: 'taken at the next process call');
      expect(out.samples, everyElement(closeTo(0.25, 1e-6)));
      c
        ..setBuffer(null)
        ..reset(0);
      c.process(out, frequency: 0, phase: 0);
      expect(out.samples.first, closeTo(1, 1e-6), reason: 'the cosine again');
    });

    test('PlotData.processBuffer plots a region of a buffer', () {
      final b = _buffer([0, 0.25, 0.5, 0.75]);
      final r = _p(dsp.SampleReader(b));
      final plot = _p(dsp.PlotData(capacity: 16))..points = 4;
      plot.setRegion(0, 0, 0, 0);
      expect(plot.processBuffer(0, r, 48000), 48000);
      plot.publish();
      final values = plot.acquire().subplots.single.values;
      expect(values, [0, 0.25, 0.5, 0.75]);
      expect(plot.processBuffer(5, r, 128), 0, reason: 'no such plot');
    });
  });
}
