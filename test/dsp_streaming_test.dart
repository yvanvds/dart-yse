// The streaming processors of package:yse/dsp.dart (#124): the file stream
// player and its cue tables, the playlist, the file recorder and the SFZ
// sampler, and their file-task model (a Future per task, polled until its
// slot is drained; detached tasks; refusals when every slot is taken;
// dispose with tasks pending; tasks while the engine is shut down).
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). Each test opens an offline
// session (`initOffline()`), so the engine's background file thread runs
// and is reset between tests; the sound files are written to a temp dir.
@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;
import 'package:yse/yse.dart' show System, YseException;

import 'support/engine_pin.dart';

/// [p], disposed after the test.
T _p<T extends dsp.DspProcessor>(T p) {
  addTearDown(p.dispose);
  return p;
}

double _peak(Iterable<double> samples) =>
    samples.fold(0.0, (m, s) => math.max(m, s.abs()));

/// Plays [blocks] blocks of [size] samples of [process] into [out], and
/// returns the peak over all of them.
double _render(
  int Function(List<dsp.DspBlock?> outs) process,
  dsp.DspBlock out, {
  int blocks = 16,
}) {
  var peak = 0.0;
  for (var i = 0; i < blocks; i++) {
    process([out]);
    peak = math.max(peak, _peak(out.samples));
  }
  return peak;
}

Matcher _yseError(String status) =>
    isA<YseException>().having((e) => e.status?.name, 'status', status);

void main() {
  setUpAll(noticeUnpinnedEngine);

  late Directory dir;
  late String tone; // 1 s of a 0.5 sine, mono, 48000 Hz
  late String low; // 0.5 s of a 0.25 sine
  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('yse_streaming_');
    String write(String name, int frames, double amp) {
      final path = '${dir.path}/$name';
      dsp.SampleBuffer(frames: frames, sampleRate: 48000)
        ..copyIn(0, [
          for (var i = 0; i < frames; i++) amp * math.sin(i * 2 * math.pi / 64),
        ])
        ..write(path)
        ..dispose();
      return path;
    }

    tone = write('tone.wav', 48000, 0.5);
    low = write('low.wav', 24000, 0.25);
  });
  tearDownAll(() => dir.deleteSync(recursive: true));

  final sys = System.instance;
  setUp(() {
    sys.initOffline();
    addTearDown(sys.close);
  });

  test('every streaming processor disposes twice without harm', () {
    final all = <dsp.DspProcessor Function()>[
      dsp.FileStreamPlayer.new,
      dsp.FilePlaylist.new,
      dsp.FileRecorder.new,
      dsp.SfzSampler.new,
    ];
    for (final make in all) {
      final p = make();
      p.dispose();
      p.dispose();
      expect(p.isDisposed, isTrue);
      expect(() => p.handle, throwsStateError);
    }
  });

  group('file tasks', () {
    test('every slot taken refuses the next call at once', () async {
      final player = _p(dsp.FileStreamPlayer());
      final tasks = [for (var i = 0; i < 4; i++) player.open(tone)];
      expect(() => player.open(tone), throwsA(_yseError('YSE_ERR_GENERIC')));
      expect(player.droppedTasks, 1);
      await Future.wait(tasks);
      // Every result was taken, so the slots are free again.
      expect(player.pendingTasks, 0);
      await player.open(tone);
      expect(player.droppedTasks, 1);
      expect(player.failedTasks, 0);
    });

    test('a failed task fails its Future and is counted', () async {
      final player = _p(dsp.FileStreamPlayer());
      await expectLater(
        player.open('${dir.path}/missing.wav'),
        throwsA(
          isA<YseException>().having(
            (e) => e.message,
            'message',
            contains('FileStreamPlayer.open'),
          ),
        ),
      );
      expect(player.failedTasks, 1);
    });

    test('a detached task frees its slot on its own', () async {
      final player = _p(dsp.FileStreamPlayer());
      // Completes once submitted: nobody waits for the task.
      await player.open(tone, detach: true);
      await player.open('${dir.path}/missing.wav', detach: true);
      final watch = Stopwatch()..start();
      while (player.pendingTasks > 0 && watch.elapsed.inSeconds < 5) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(player.pendingTasks, 0);
      expect(player.failedTasks, 1);
      // No slot is held by a result nobody takes.
      await Future.wait([for (var i = 0; i < 4; i++) player.open(tone)]);
      expect(player.file, tone);
    });

    test('dispose with tasks pending settles every Future', () async {
      // Each load decodes 10 s of samples, so the later ones still wait
      // when the sampler is disposed.
      final long = '${dir.path}/long.wav';
      dsp.SampleBuffer(channels: 2, frames: 480000, sampleRate: 48000)
        ..write(long)
        ..dispose();
      final sfz = File('${dir.path}/long.sfz')
        ..writeAsStringSync('<region> sample=long.wav\n');
      final sampler = dsp.SfzSampler();
      final tasks = [for (var i = 0; i < 4; i++) sampler.load(sfz.path)];
      sampler.dispose();
      var failed = 0;
      for (final t in tasks) {
        try {
          await t;
        } on YseException catch (e) {
          expect(e.message, contains('disposed'));
          failed++;
        }
      }
      // The engine waits for the task that runs and fails the others; the
      // ones that had not reported fail here.
      expect(failed, greaterThan(0));
      expect(() => sampler.load(sfz.path), throwsStateError);
    });

    test('a task fails at once while the engine is shut down', () async {
      sys.close();
      final player = _p(dsp.FileStreamPlayer());
      await expectLater(player.open(tone), throwsA(isA<YseException>()));
      expect(player.failedTasks, 1);
      expect(player.pendingTasks, 0);
    });
  });

  group('FileStreamCues', () {
    test('a named table is shared by name and freed with its last share', () {
      expect(dsp.FileStreamCues.find('stream-cues-test'), isNull);
      final a = dsp.FileStreamCues.named('stream-cues-test');
      final b = dsp.FileStreamCues.named('stream-cues-test');
      final c = a.share();
      expect(a.name, 'stream-cues-test');
      expect(a.isSameTable(b), isTrue);
      expect(a.isSameTable(c), isTrue);
      final found = dsp.FileStreamCues.find('stream-cues-test')!;
      expect(found.isSameTable(a), isTrue);
      final other = dsp.FileStreamCues();
      expect(other.name, isEmpty);
      expect(other.isSameTable(a), isFalse);
      for (final h in [a, b, c, found, other]) {
        h.dispose();
        h.dispose();
      }
      expect(a.isDisposed, isTrue);
      expect(() => a.count, throwsStateError);
      expect(dsp.FileStreamCues.find('stream-cues-test'), isNull);
    });

    test('opens files, defines and removes cues', () {
      final cues = dsp.FileStreamCues();
      addTearDown(cues.dispose);
      expect(
        () => cues.open('${dir.path}/missing.wav'),
        throwsA(_yseError('YSE_ERR_FILE_NOT_FOUND')),
      );
      cues.open(tone);
      expect(cues.file, tone);
      final v = cues.version;
      cues.preload(2, startMs: 100, endMs: 500);
      cues.preload(3, file: low, speed: 2, reverse: true);
      cues.preload(4, startMs: 0.25, endMs: 0.5, normalized: true);
      expect(cues.version, greaterThan(v));
      expect(cues.count, 3);
      final list = cues.cues;
      expect([for (final c in list) c.number], [2, 3, 4]);
      expect(list[0].file, tone);
      expect(list[0].startMs, closeTo(100, 1e-3));
      expect(list[0].endMs, closeTo(500, 1e-3));
      expect(list[0].startFrame, 4800);
      expect(list[0].endFrame, 24000);
      expect(list[1].file, low);
      expect(list[1].speed, 2);
      expect(list[1].reverse, isTrue);
      expect(list[2].startFrame, 12000);
      expect(cues.cueFile(3), low);
      expect(cues.cueFile(9), isEmpty);
      // Refused, changing nothing.
      expect(
        () => cues.preload(1),
        throwsA(_yseError('YSE_ERR_INVALID_ARGUMENT')),
      );
      expect(
        () => cues.preload(5, speed: 0),
        throwsA(_yseError('YSE_ERR_INVALID_ARGUMENT')),
      );
      expect(cues.count, 3);
      expect(cues.remove(4), isTrue);
      expect(cues.remove(4), isFalse);
      expect(cues.close(low), 1);
      expect(cues.clear(), 1);
      expect(cues.cues, isEmpty);
    });
  });

  group('FileStreamPlayer', () {
    test('opens and plays a file in an offline render', () async {
      final player = _p(dsp.FileStreamPlayer(channels: 2));
      await player.open(tone);
      expect(player.file, tone);
      player.play(1);
      final left = dsp.DspBlock(512);
      final right = dsp.DspBlock(512);
      final position = dsp.DspBlock(512);
      player.process([left, right], position: position);
      expect(player.playing, isTrue);
      expect(player.playingCue, 1);
      expect(player.hasCue(1), isTrue);
      expect(_peak(left.samples), closeTo(0.5, 0.05));
      expect(position.samples.last, greaterThan(0));
      // A mono file on two outputs: the second stays silent until modout.
      expect(_peak(right.samples), 0);
      player.modout = true;
      player.process([left, right]);
      expect(_peak(right.samples), closeTo(0.5, 0.05));
      // A stop fades out over the next block, then the player is silent.
      player.stop();
      player.process([left, right]);
      expect(player.playing, isFalse);
      expect(player.done, isTrue);
      expect(left.samples.last, 0);
      player.process([left, right]);
      expect(player.done, isFalse);
      expect(_peak(left.samples), 0);
    });

    test('plays cues it preloads, and a table shared with the host', () async {
      final player = _p(dsp.FileStreamPlayer());
      await player.open(tone);
      await player.preload(2, file: low);
      player.play(2);
      final out = dsp.DspBlock(256);
      expect(_render(player.process, out), closeTo(0.25, 0.05));
      expect(player.playingCue, 2);

      final table = dsp.FileStreamCues.named('stream-player-test');
      addTearDown(table.dispose);
      table.preload(7, file: tone, endMs: 200);
      await player.setCueList(table);
      final shared = player.cueList();
      expect(shared.isSameTable(table), isTrue);
      shared.dispose();
      player.play(7);
      expect(_render(player.process, out), closeTo(0.5, 0.05));
      expect(player.hasCue(7), isTrue);
      expect(player.hasCue(2), isFalse);

      // An edit by the host makes the player stale until it syncs.
      table.preload(8, file: low);
      expect(player.stale, isTrue);
      await player.sync();
      player.process([out]);
      expect(player.stale, isFalse);
      expect(player.hasCue(8), isTrue);

      await player.clearCues([7]);
      await player.clear();
      expect(table.count, 0);
      await player.close();
      expect(player.file, isEmpty);
      await expectLater(player.close(), throwsA(isA<YseException>()));
      player.collect();
    });

    test('plays a list of cues one after the other', () async {
      final player = _p(dsp.FileStreamPlayer());
      await player.open(tone);
      await player.preload(2, file: low, endMs: 20);
      await player.preload(3, file: tone, endMs: 20);
      player.playList([2, 3]);
      final out = dsp.DspBlock(128);
      final seen = <int>{};
      for (var i = 0; i < 32 && !player.done; i++) {
        player.process([out]);
        seen.add(player.playingCue);
      }
      expect(seen, containsAll([2, 3]));
    });
  });

  group('FilePlaylist', () {
    test('appends clips and plays them from disk', () async {
      final list = _p(dsp.FilePlaylist());
      expect(await list.append(tone), 1);
      expect(await list.append(low, at: 1, name: 'quiet'), 1);
      expect(list.count, 2);
      final clips = list.clips;
      expect([for (final c in clips) c.name], ['quiet', 'tone.wav']);
      expect(clips[0].file, low);
      expect(clips[0].lengthMs, closeTo(500, 1));
      expect(clips[0].selected, isFalse);
      expect(clips[0].settings, isEmpty);
      expect(list.clipName(2), 'tone.wav');

      await list.selectionMs(2, 100, 300);
      await list.setSetting(2, dsp.PlaylistSetting.speed, 2);
      final second = list.clips[1];
      expect(second.selected, isTrue);
      expect(second.startMs, closeTo(100, 1e-3));
      expect(second.settings, {dsp.PlaylistSetting.speed: 2});
      await list.setSetting(2, dsp.PlaylistSetting.speed, null);
      await list.clearSelection(2);
      expect(list.clips[1].settings, isEmpty);
      expect(list.clips[1].selected, isFalse);

      await expectLater(
        list.append('${dir.path}/missing.wav'),
        throwsA(isA<YseException>()),
      );
      await expectLater(list.remove(9), throwsA(isA<YseException>()));

      list.play(2);
      final out = dsp.DspBlock(256);
      final position = dsp.DspBlock(256);
      list.process([out], position: position);
      expect(list.startedClip, 2);
      expect(list.playingClip, 2);
      expect(_peak(out.samples), closeTo(0.5, 0.05));
      expect(position.samples.last, inInclusiveRange(2, 3));

      await list.move(2, 1);
      expect(list.clipName(1), 'tone.wav');
      await list.remove(1);
      expect(await list.clear(), 1);
      expect(list.clips, isEmpty);
      list.collect();
    });
  });

  group('FileRecorder', () {
    test('records to a file that reads back', () async {
      final path = '${dir.path}/take.wav';
      final rec = _p(dsp.FileRecorder(inputs: 2))
        ..sampleType = dsp.RecorderSampleType.float32;
      expect(rec.inputs, 2);
      expect(rec.ringFrames, 65536);
      expect(rec.sampleType, dsp.RecorderSampleType.float32);
      await rec.open(path);
      expect(rec.isOpen, isTrue);
      expect(rec.file, path);

      final left = dsp.DspBlock.fromList([
        for (var i = 0; i < 480; i++) 0.5 * math.sin(i * 2 * math.pi / 48),
      ]);
      final right = dsp.DspBlock(480)..fill(0.25);
      final time = dsp.DspBlock(480);
      rec.record(true);
      for (var i = 0; i < 20; i++) {
        rec.process([left, right], time: time);
      }
      expect(rec.recording, isTrue);
      expect(time.samples.last, closeTo(200, 1));
      // A stop finishes the file: the recorder closes it itself.
      rec.record(false);
      rec.process([left, right]);
      final watch = Stopwatch()..start();
      while ((rec.isOpen || rec.writePending) && watch.elapsed.inSeconds < 5) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(rec.isOpen, isFalse);
      expect(rec.dropped, 0);
      expect(rec.failures, 0);
      expect(rec.framesWritten, 9600);
      await expectLater(rec.close(), throwsA(isA<YseException>()));

      final back = dsp.SampleBuffer()..replace(path);
      addTearDown(back.dispose);
      expect(back.channels, 2);
      expect(back.frames, 9600);
      expect(_peak(back.copyOut(0)), closeTo(0.5, 0.01));
      expect(back.copyOut(1)[1000], closeTo(0.25, 1e-6));
    });

    test('close cuts a recording that runs', () async {
      final path = '${dir.path}/cut.wav';
      final rec = _p(dsp.FileRecorder());
      await rec.open(path);
      final block = dsp.DspBlock(512)..fill(0.5);
      rec.record(true);
      for (var i = 0; i < 4; i++) {
        rec.process([block]);
      }
      await rec.close();
      expect(rec.isOpen, isFalse);
      expect(rec.framesWritten, 2048);
      final back = dsp.SampleBuffer()..replace(path);
      addTearDown(back.dispose);
      expect(back.frames, 2048);
      expect(_peak(back.copyOut(0)), closeTo(0.5, 1e-3));
    });

    test('a file that cannot be created fails the open', () async {
      final rec = _p(dsp.FileRecorder());
      await expectLater(
        rec.open('${dir.path}/no/such/folder/take.wav'),
        throwsA(isA<YseException>()),
      );
      await expectLater(rec.close(), throwsA(isA<YseException>()));
    });
  });

  group('SfzSampler', () {
    test('loads an .sfz file and plays notes', () async {
      final sfz = File('${dir.path}/tone.sfz')
        ..writeAsStringSync('<region> sample=tone.wav pitch_keycenter=60\n');
      final sampler = _p(dsp.SfzSampler(voices: 8));
      expect(sampler.voices, 8);
      expect(sampler.loaded, isFalse);
      await sampler.load(sfz.path);
      expect(sampler.loaded, isTrue);
      expect(sampler.regions, 1);
      expect(sampler.file, sfz.path);
      final left = dsp.DspBlock(512);
      final right = dsp.DspBlock(512);
      sampler.noteOn(60, 1);
      sampler.process(left: left, right: right);
      expect(sampler.active, 1);
      expect(_peak(left.samples), greaterThan(0.1));

      await sampler.reload();
      expect(await sampler.setVoices(16), isTrue);
      expect(await sampler.setVoices(16), isFalse);
      expect(sampler.voices, 16);
      await expectLater(
        sampler.load('${dir.path}/missing.sfz'),
        throwsA(isA<YseException>()),
      );
      // The instrument that played stays.
      expect(sampler.regions, 1);
      sampler.collect();
    });

    test('plays an instrument the host loaded', () async {
      final sampler = _p(dsp.SfzSampler());
      final inst = dsp.SfzInstrument.fromSample(low);
      await sampler.setInstrument(inst, name: 'low');
      inst.dispose();
      expect(sampler.file, 'low');
      expect(() => sampler.setInstrument(inst), throwsStateError);
      sampler.noteOn(60, 1);
      final left = dsp.DspBlock(512);
      final right = dsp.DspBlock(512);
      sampler.process(left: left, right: right);
      expect(_peak(left.samples), greaterThan(0.05));
    });

    test('reads Scala pitches and scales', () {
      expect(dsp.SfzSampler.scalaPitch('701.955'), closeTo(701.955, 1e-3));
      expect(dsp.SfzSampler.scalaPitch('3/2'), closeTo(701.955, 1e-2));
      expect(dsp.SfzSampler.scalaPitch('x'), isNull);
      const scl = '! test.scl\nA test\n 2\n!\n 3/2\n 2/1\n';
      final degrees = dsp.SfzSampler.scalaDegrees(scl)!;
      expect(degrees, hasLength(2));
      expect(degrees[1], closeTo(1200, 1e-3));
      expect(dsp.SfzSampler.scalaDegrees('nonsense'), isNull);
      final sampler = _p(dsp.SfzSampler())..setScale(degrees);
      expect(sampler.scaleSize, 2);
    });
  });
}
