// The host <-> patch side of the shared sample buffers (#123): a buffer the
// Dart host names and fills is what a patch's `~play` plays, a buffer a
// patch's `~record` fills is what the host reads back, and both sides hold
// shares, so disposing the host's handle never silences a patch.
//
// These drive the real `libyse.dll` / `libyse.so`; set `YSE_DLL_PATH` to the
// directory holding it (see README / CLAUDE.md). Everything runs on the
// isolate that called `System.initOffline()`.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/dsp.dart' as dsp;
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

var _names = 0;
String _unique(String stem) => 'sample_buffer_patcher_test.$stem.${_names++}';

/// Whether anything holds the buffer called [name]; the lookup's own share
/// is let go at once.
bool _exists(String name) {
  final found = dsp.SampleBuffer.find(name);
  found?.dispose();
  return found != null;
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  late System sys;

  setUpAll(() {
    sys = System.instance;
    sys.initOffline();
  });

  tearDownAll(() {
    sys.close();
  });

  /// Pumps the engine on wall-clock time (the patcher's buffer lookups run
  /// in the background) and returns the master post-fader peak seen.
  double pump({int ticks = 40}) {
    var peak = 0.0;
    for (var i = 0; i < ticks; i++) {
      sys.update();
      sys.renderOffline(4);
      final level = Channel.master.peakLinearPost();
      if (level > peak) peak = level;
      sleep(const Duration(milliseconds: 1));
    }
    return peak;
  }

  /// A patch `[~play name] -> [~dac]`, playing, its sound ready.
  ({Patcher patcher, PHandle play, Sound sound}) playPatch(String name) {
    final p = Patcher(mainOutputs: 2);
    addTearDown(p.dispose);
    final play = p.createObject(Obj.dPlay, args: name);
    final dac = p.createObject(Obj.dDac);
    p.connect(play, outlet: 0, to: dac, inlet: 0);
    p.connect(play, outlet: 0, to: dac, inlet: 1);
    final sound = Sound.fromPatcher(p)
      ..position = const Pos(0, 0, 1)
      ..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
    return (patcher: p, play: play, sound: sound);
  }

  test('a patch plays a WAV the host loaded into a named buffer', () {
    final dir = Directory.systemTemp.createTempSync('yse_buffer_patch_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/tone.wav';
    // Two seconds of a 440 Hz sine, written as a file to load.
    final tone = dsp.SampleBuffer(frames: 96000, sampleRate: 48000)
      ..fillSine(cycles: 880)
      ..applyGain(0.5);
    tone.write(path);
    tone.dispose();

    final name = _unique('tone');
    final buffer = dsp.SampleBuffer.named(name)..replace(path);
    addTearDown(buffer.dispose);
    expect(buffer.frames, 96000);

    final patch = playPatch(name);
    expect(pump(ticks: 10), lessThan(1e-4), reason: 'stopped');
    patch.play.sendFloat(0, 1);
    expect(pump(), greaterThan(0.1), reason: 'the host buffer plays');
  });

  test('the patch keeps playing after the host disposes its handle', () {
    final name = _unique('kept');
    final buffer = dsp.SampleBuffer.named(name)
      ..setContents(channels: 1, frames: 96000)
      ..fillSine(cycles: 880);
    final patch = playPatch(name);
    patch.play.sendFloat(0, 1);
    expect(pump(), greaterThan(0.1));

    buffer.dispose();
    expect(_exists(name), isTrue, reason: 'the patch holds a share');
    expect(pump(), greaterThan(0.1), reason: 'playback goes on');
  });

  test('a patch records into a buffer the host reads back', () {
    final name = _unique('recorded');
    final buffer = dsp.SampleBuffer.named(name)
      ..setContents(channels: 1, frames: 4800);
    addTearDown(buffer.dispose);
    final v0 = buffer.version;
    final w0 = buffer.writes;

    final p = Patcher(mainOutputs: 2);
    addTearDown(p.dispose);
    final sine = p.createObject(Obj.dSine, args: '440');
    final record = p.createObject(Obj.dRecord, args: name);
    p.connect(sine, outlet: 0, to: record, inlet: 0);
    final sound = Sound.fromPatcher(p)..play();
    addTearDown(sound.dispose);
    pumpUntilReady(sys, sound);
    pump(ticks: 5);
    expect(buffer.copyOut(0), everyElement(0), reason: 'not recording yet');
    expect(buffer.writes, w0, reason: 'an idle buffer keeps its count');

    record.sendFloat(0, 1);
    pump();
    final samples = buffer.copyOut(0);
    final peak = samples.fold(0.0, (m, s) => s.abs() > m ? s.abs() : m);
    expect(peak, greaterThan(0.5), reason: 'the recording reached the host');
    expect(buffer.version, v0, reason: 'a recording writes in place');
    expect(buffer.writes, greaterThan(w0), reason: 'and counts its writes');
    // The 4800 frames are full long before the pump ends, which stops it.
    final w1 = buffer.writes;
    pump(ticks: 5);
    expect(buffer.writes, w1, reason: 'the finished recording is idle');
    // A reader on the host side sees the same samples.
    final reader = dsp.SampleReader(buffer);
    addTearDown(reader.dispose);
    expect(reader.at(0, 100), samples[100]);
  });

  test('a buffer a patch makes is reachable by name from the host', () {
    final name = _unique('made');
    final p = Patcher(mainOutputs: 2);
    addTearDown(p.dispose);
    p.createObject(Obj.dBuffer, args: '$name 100 2');
    var found = dsp.SampleBuffer.find(name);
    for (var i = 0; i < 200 && (found == null || found.frames == 0); i++) {
      found?.dispose();
      pump(ticks: 1);
      found = dsp.SampleBuffer.find(name);
    }
    expect(found, isNotNull);
    addTearDown(found!.dispose);
    expect(found.created, isFalse);
    expect(found.channels, 2);
    expect(found.lengthMs, closeTo(100, 1));
  });

  test('host shares are counted one by one', () {
    final name = _unique('shares');
    final a = dsp.SampleBuffer.named(name);
    final b = a.share();
    final c = b.share();
    a.dispose();
    b.dispose();
    expect(_exists(name), isTrue, reason: 'c still holds a share');
    c.dispose();
    expect(_exists(name), isFalse, reason: 'the last share freed the name');
  });
}
