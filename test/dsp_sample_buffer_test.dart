// The shared sample buffers of package:yse/dsp.dart (#123): private and
// named buffers, share counting, shape, edits, copies in and out, peaks,
// files, the numbered sets of `~polybuffer`, and the sample reader and
// writer.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). No session is opened: a
// buffer needs none, and the registry of names is process-wide. The host
// <-> patch side is in test/sample_buffer_patcher_test.dart.
@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;
import 'package:yse/yse.dart' show YseException;

import 'support/engine_pin.dart';

/// A name no other test uses.
var _names = 0;
String _unique(String stem) => 'dsp_sample_buffer_test.$stem.${_names++}';

/// Whether anything holds the buffer called [name]; the handle the lookup
/// makes is let go at once.
bool _exists(String name) {
  final found = dsp.SampleBuffer.find(name);
  found?.dispose();
  return found != null;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  group('SampleBuffer', () {
    test('a private buffer has a shape, no name and an id', () {
      final b = dsp.SampleBuffer(channels: 2, frames: 480, sampleRate: 48000);
      addTearDown(b.dispose);
      expect(b.created, isTrue);
      expect(b.name, isEmpty);
      expect(b.id, greaterThan(0));
      expect(b.channels, 2);
      expect(b.frames, 480);
      expect(b.sampleRate, 48000);
      expect(b.lengthMs, closeTo(10, 1e-3));
      expect(b.copyOut(1), everyElement(0));
      final info = b.info;
      expect(info.channels, 2);
      expect(info.frames, 480);
      expect(info.hasFile, isFalse);
      expect(info.instrument, isNull);
      expect(b.toString(), contains('2 x 480'));
    });

    test('a named buffer is shared by name; find never creates', () {
      final name = _unique('named');
      expect(_exists(name), isFalse);
      final before = dsp.SampleBuffer.namedCount;
      final a = dsp.SampleBuffer.named(name);
      expect(a.created, isTrue);
      expect(a.name, name);
      expect(a.channels, 1);
      expect(a.frames, 0);
      expect(dsp.SampleBuffer.namedCount, before + 1);

      final b = dsp.SampleBuffer.named(name);
      expect(b.created, isFalse);
      expect(b.isSameBuffer(a), isTrue);
      expect(b.id, a.id);
      final c = dsp.SampleBuffer.find(name)!;
      final d = dsp.SampleBuffer.findById(a.id)!;
      expect(c.isSameBuffer(a) && d.isSameBuffer(a), isTrue);
      expect(dsp.SampleBuffer.findById(-1), isNull);

      // A change through one handle is seen through every other.
      a.resize(64);
      expect(d.frames, 64);

      for (final h in [a, b, c, d]) {
        h.dispose();
      }
      expect(_exists(name), isFalse, reason: 'last share gone');
      expect(dsp.SampleBuffer.namedCount, before);
    });

    test('share() and dispose() count shares exactly', () {
      final name = _unique('shares');
      final a = dsp.SampleBuffer.named(name)..fill(0.5);
      final b = a.share();
      expect(b.created, isFalse);
      expect(b.isSameBuffer(a), isTrue);
      a.dispose();
      a.dispose(); // idempotent: drops one share, once
      expect(a.isDisposed, isTrue);
      expect(() => a.frames, throwsStateError);
      expect(_exists(name), isTrue, reason: 'b still holds a share');
      expect(_exists(name), isTrue, reason: 'a lookup is its own share');
      b.dispose();
      expect(_exists(name), isFalse);
    });

    test('a bound processor keeps a buffer alive after its handles', () {
      final name = _unique('bound');
      final b = dsp.SampleBuffer.named(name)
        ..setContents(channels: 1, frames: 4, samples: [1, 2, 3, 4]);
      final reader = dsp.SampleReader(b);
      addTearDown(reader.dispose);
      b.dispose();
      expect(_exists(name), isTrue, reason: 'the reader holds a share');
      expect(reader.at(0, 2), 3);
      reader.dispose();
      expect(_exists(name), isFalse);
    });

    test('copyIn, copyOut and setContents', () {
      final b = dsp.SampleBuffer(frames: 8);
      addTearDown(b.dispose);
      final v0 = b.version;
      b.copyIn(0, [1, 2, 3], start: 2);
      expect(b.copyOut(0), [0, 0, 1, 2, 3, 0, 0, 0]);
      expect(b.copyOut(0, start: 3, count: 2), [2, 3]);
      expect(b.copyOut(0, start: 7, count: 5), [0], reason: 'cut at the end');
      expect(b.copyOut(3), isEmpty, reason: 'no such channel');
      expect(b.version, greaterThan(v0));
      // Past the end is dropped.
      b.copyIn(0, [9, 9, 9], start: 6);
      expect(b.copyOut(0, start: 6), [9, 9]);

      final version = b.setContents(
        channels: 2,
        frames: 3,
        samples: [1, 2, 3, 4, 5, 6],
      );
      expect(version, b.version);
      expect(b.channels, 2);
      expect(b.frames, 3);
      expect(b.copyOut(0), [1, 2, 3]);
      expect(b.copyOut(1), [4, 5, 6]);
      b.setContents(channels: 1, frames: 5);
      expect(b.copyOut(0), [0, 0, 0, 0, 0]);
      expect(
        () => b.setContents(channels: 2, frames: 2, samples: [1]),
        throwsArgumentError,
      );
    });

    test('edits: resize, crop, fill, gain, offset, deltas, normalize', () {
      final b = dsp.SampleBuffer(frames: 4, sampleRate: 1000);
      addTearDown(b.dispose);
      b.fill(0.25);
      expect(b.copyOut(0), everyElement(0.25));
      b.applyGain(2);
      b.applyOffset(-0.25);
      expect(b.copyOut(0), everyElement(0.25));
      b.copyIn(0, [0, 1, 3, 6]);
      b.applyDeltas();
      expect(b.copyOut(0), [0, 1, 2, 3]);
      b.normalize(0.5);
      expect(b.copyOut(0).last, closeTo(0.5, 1e-6));
      b.resize(6, channels: 2);
      expect(b.channels, 2);
      expect(b.frames, 6);
      expect(b.copyOut(0).sublist(4), [0, 0]);
      b.resize(3);
      expect(b.channels, 2, reason: 'channels kept');
      b.resizeMs(8);
      expect(b.frames, 8, reason: '8 ms at 1000 Hz');
      b.copyIn(0, [0, 1, 2, 3, 4, 5, 6, 7]);
      b.crop(2, 5);
      expect(b.copyOut(0), [2, 3, 4]);
      expect(() => b.crop(2, 2), throwsA(isA<YseException>()));
      b.resizeMs(10);
      b.cropMs(1, 3);
      expect(b.frames, 2);
      b.clear();
      expect(b.copyOut(0), everyElement(0));
      b.sampleRate = 2000;
      expect(b.sampleRate, 2000);
    });

    test('fillSine and applyWindow', () {
      final b = dsp.SampleBuffer(frames: 64);
      addTearDown(b.dispose);
      b.fillSine(cosine: true);
      expect(b.copyOut(0).first, closeTo(1, 1e-6));
      b.fillSine(cycles: 2);
      final s = b.copyOut(0);
      expect(s[0], closeTo(0, 1e-6));
      expect(s[8], closeTo(math.sin(2 * math.pi * 2 * 8 / 64), 1e-4));
      b.fill(1);
      b.applyWindow(dsp.SampleWindow.hanning);
      final w = b.copyOut(0);
      expect(w.first, lessThan(0.01));
      expect(w[32], greaterThan(0.9));
      b.fill(1);
      b.applyWindow(dsp.SampleWindow.triangle, half: true);
      final fade = b.copyOut(0);
      expect(fade.first, greaterThan(fade.last), reason: 'a fade out');
    });

    test('copyFrom takes the shape and the samples', () {
      final a = dsp.SampleBuffer(channels: 2, frames: 3)..copyIn(1, [7, 8, 9]);
      final b = dsp.SampleBuffer();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      b.copyFrom(a);
      expect(b.channels, 2);
      expect(b.copyOut(1), [7, 8, 9]);
      expect(b.isSameBuffer(a), isFalse);
    });

    test('peaks give a waveform display its columns', () {
      final b = dsp.SampleBuffer(frames: 8, sampleRate: 1000)
        ..copyIn(0, [0, 1, -1, 0.5, 0, 0, -0.25, 0.25]);
      addTearDown(b.dispose);
      final p = b.peaks(0, buckets: 2);
      expect(p.minima, [-1, -0.25]);
      expect(p.maxima, [1, 0.25]);
      final half = b.peaks(0, buckets: 1, start: 4, frames: 4);
      expect(half.minima, [-0.25]);
      final ms = b.peaksMs(0, buckets: 2);
      expect(ms.maxima, [1, 0.25]);
      expect(b.peaks(5, buckets: 2).minima, isEmpty);
      expect(b.peaks(0, buckets: 0).minima, isEmpty);
    });

    test('write and read a file round trip', () {
      final dir = Directory.systemTemp.createTempSync('yse_sample_buffer_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/two.wav';
      final a = dsp.SampleBuffer(channels: 2, frames: 100, sampleRate: 44100)
        ..fillSine(cycles: 3);
      addTearDown(a.dispose);
      a.write(path);
      expect(File(path).existsSync(), isTrue);

      final b = dsp.SampleBuffer.named(_unique('file'));
      addTearDown(b.dispose);
      b.replace(path);
      expect(b.channels, 2);
      expect(b.frames, 100);
      expect(b.sampleRate, 44100);
      expect(b.filePath, path);
      expect(b.fileName, 'two.wav');
      expect(b.info.hasFile, isTrue);
      expect(b.info.fileChannels, 2);
      final want = a.copyOut(1);
      final got = b.copyOut(1);
      for (var i = 0; i < want.length; i++) {
        expect(got[i], closeTo(want[i], 1e-6));
      }

      // read: part of the file, the file's channels or the buffer's.
      final c = dsp.SampleBuffer(channels: 1, frames: 10);
      addTearDown(c.dispose);
      c.read(path, channels: -1);
      expect(c.channels, 1, reason: 'a negative count keeps the buffer\'s');
      expect(c.frames, 100, reason: 'resized to fit');
      c.read(path, durationMs: 1);
      expect(c.channels, 2, reason: '0 takes the file\'s');
      expect(c.frames, 100, reason: 'a duration keeps the length');

      expect(
        () => b.replace('${dir.path}/missing.wav'),
        throwsA(isA<YseException>()),
      );
      expect(b.frames, 100, reason: 'unchanged after a failed read');
      final empty = dsp.SampleBuffer();
      addTearDown(empty.dispose);
      expect(
        () => empty.write('${dir.path}/empty.wav'),
        throwsA(isA<YseException>()),
      );
    });

    test('collect frees old storage nobody reads', () {
      final b = dsp.SampleBuffer(frames: 16);
      addTearDown(b.dispose);
      b.resize(32);
      b.resize(48);
      b.collect();
      expect(b.retiredCount, 0);
      dsp.SampleBuffer.collectAll();
    });
  });

  group('SampleSet', () {
    test('numbered buffers that share a name', () {
      final name = _unique('kit');
      final set = dsp.SampleSet.named(name);
      addTearDown(set.dispose);
      expect(set.created, isTrue);
      expect(set.name, name);
      expect(set.length, 0);
      final v0 = set.version;

      final first = set.appendEmpty(10, channels: 2);
      final second = set.appendEmpty(5);
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      expect(set.length, 2);
      expect(set.version, greaterThan(v0));
      expect(first.name, '$name.1');
      expect(first.channels, 2);
      expect(set.bufferName(2), '$name.2');
      expect(set.bufferName(7), '$name.7', reason: 'whether or not it exists');
      expect(dsp.SampleSet.nameOf(name, 3), '$name.3');
      expect(set.memoryBytes, greaterThan(0));
      expect(set.shortName(1), isEmpty, reason: 'no file read');

      // Each is an ordinary named buffer.
      final byName = dsp.SampleBuffer.find('$name.2')!;
      addTearDown(byName.dispose);
      expect(byName.isSameBuffer(second), isTrue);
      final viaSet = set.buffer(1)!;
      addTearDown(viaSet.dispose);
      expect(viaSet.isSameBuffer(first), isTrue);
      expect(set.buffer(0), isNull);
      expect(set.buffer(3), isNull);

      final other = dsp.SampleSet.find(name)!;
      addTearDown(other.dispose);
      expect(other.id, set.id);
      final byId = dsp.SampleSet.findById(set.id)!;
      addTearDown(byId.dispose);
      expect(byId.name, name);
      expect(dsp.SampleSet.find(_unique('nothing')), isNull);

      set.clear();
      expect(set.length, 0);
    });

    test('an empty name makes a set of its own', () {
      final a = dsp.SampleSet.named('');
      final b = dsp.SampleSet.named('');
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      expect(a.name, startsWith('polybuffer-'));
      expect(a.name, isNot(b.name));
    });

    test('folders and files', () {
      final dir = Directory.systemTemp.createTempSync('yse_sample_set_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final set = dsp.SampleSet.named(_unique('folder'));
      addTearDown(set.dispose);
      set.appendEmpty(10).dispose();
      set.appendEmpty(20).dispose();
      expect(set.writeToFolder('${dir.path}/out'), 2);
      final read = dsp.SampleSet.named(_unique('read'));
      addTearDown(read.dispose);
      expect(read.readFolder('${dir.path}/out'), 2);
      expect(read.length, 2);
      final files = Directory('${dir.path}/out').listSync()
        ..sort((a, b) => a.path.compareTo(b.path));
      final appended = read.append(files.first.path);
      addTearDown(appended.dispose);
      expect(read.length, 3);
      expect(read.shortName(3), isNotEmpty);
      expect(
        () => read.append('${dir.path}/missing.wav'),
        throwsA(isA<YseException>()),
      );
      expect(read.length, 3);
    });
  });

  group('SampleReader and SampleWriter', () {
    test('read a buffer one call at a time', () {
      final b = dsp.SampleBuffer(channels: 2, frames: 4, sampleRate: 1000)
        ..copyIn(1, [0, 1, 2, 3]);
      addTearDown(b.dispose);
      final r = dsp.SampleReader(b);
      addTearDown(r.dispose);
      final shape = r.shape;
      expect(shape.channels, 2);
      expect(shape.frames, 4);
      expect(shape.sampleRate, 1000);
      expect(shape.version, b.version);
      expect(r.at(1, 3), 3);
      expect(r.at(1, 9), 0);
      expect(r.linear(1, 1.5), closeTo(1.5, 1e-6));
      expect(r.cubic(1, 1.5), closeTo(1.5, 1e-3));
      final out = dsp.DspBlock(8);
      expect(r.read(1, out, start: 1), 3);
      expect(out.samples.sublist(0, 3), [1, 2, 3]);
      expect(r.read(7, out), 0);

      // Unbound: silence.
      r.setBuffer(null);
      expect(r.shape.frames, 0);
      expect(r.at(1, 1), 0);
      final unbound = dsp.SampleReader();
      addTearDown(unbound.dispose);
      expect(unbound.read(0, out), 0);
      unbound.setBuffer(b);
      expect(unbound.at(1, 2), 2);
    });

    test('write in place without a new version', () {
      final b = dsp.SampleBuffer(frames: 4);
      addTearDown(b.dispose);
      final w = dsp.SampleWriter(b);
      addTearDown(w.dispose);
      final v = b.version;
      expect(w.setSample(0, 1, 0.5), isTrue);
      expect(w.setSample(0, 9, 0.5), isFalse);
      expect(w.at(0, 1), 0.5);
      expect(w.write(0, dsp.DspBlock.fromList([1, 2, 3]), start: 2), 2);
      expect(b.copyOut(0), [0, 0.5, 1, 2]);
      expect(b.version, v, reason: 'writes do not count as changes');
      final out = dsp.DspBlock(4);
      expect(w.read(0, out), 4);
      expect(out.samples, [0, 0.5, 1, 2]);
      expect(w.shape.frames, 4);
    });

    test('count in writes, once per call that writes a sample', () {
      final b = dsp.SampleBuffer(frames: 4);
      addTearDown(b.dispose);
      final w = dsp.SampleWriter(b);
      addTearDown(w.dispose);
      expect(b.writes, 0);

      w.setSample(0, 1, 0.5);
      expect(b.writes, 1);
      w.write(0, dsp.DspBlock.fromList([1, 2, 3]));
      expect(b.writes, 2, reason: 'one call, however many samples');

      expect(w.setSample(0, 9, 0.5), isFalse);
      expect(w.write(1, dsp.DspBlock.fromList([1])), 0);
      expect(b.writes, 2, reason: 'nothing was written');

      w.at(0, 1);
      b.copyOut(0);
      b.peaksMs(0, buckets: 2);
      expect(b.writes, 2, reason: 'reading does not count');

      final v = b.version;
      b.fillSine(cycles: 1);
      expect(b.version, greaterThan(v));
      expect(b.writes, 2, reason: 'a change moves version only');
    });

    test('count in writes on every handle of the buffer', () {
      final b = dsp.SampleBuffer(frames: 4);
      addTearDown(b.dispose);
      final other = b.share();
      addTearDown(other.dispose);
      final w = dsp.SampleWriter(b);
      addTearDown(w.dispose);
      w.setSample(0, 0, 1);
      expect(other.writes, 1);
    });
  });
}
