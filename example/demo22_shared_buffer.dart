// Shared sample buffers: the host and a patch reading and writing the same
// samples.
//
// A dsp.SampleBuffer.named(...) handle reaches the same buffer a patch's
// `~buffer`, `~play`, `~groove` and `~record` name. This demo:
//
//   1. renders a short arpeggio in Dart and puts it in the named buffer
//      `demo22.riff`,
//   2. builds a patch that plays that buffer, halves it and records the
//      result into a second named buffer, `demo22.take`, made by the host:
//
//        [~play demo22.riff]
//         |
//        [~* 0.5]
//         |        \
//        [~dac]   [~record demo22.take]
//
//   3. renders the patch offline and reads the take back on the host,
//   4. drops the host's handle on the riff while the patch still plays it:
//      a handle is a share, and the patch holds one of its own.
//
// It runs on an offline session (no audio device) and writes the take to a
// WAV file in the system temp folder.
//
// Run from the dart-yse package root:
//   dart run example/demo22_shared_buffer.dart

// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:yse/dsp.dart' as dsp;
import 'package:yse/yse.dart';

const _riffName = 'demo22.riff';
const _takeName = 'demo22.take';

/// Four plucked notes, a quarter second each: decaying sines at [rate].
Float32List _arpeggio(int rate) {
  const notes = [220.0, 277.18, 329.63, 440.0];
  final step = rate ~/ 4;
  final out = Float32List(step * notes.length);
  for (var n = 0; n < notes.length; n++) {
    for (var i = 0; i < step; i++) {
      final t = i / rate;
      out[n * step + i] =
          0.8 * math.exp(-t * 12) * math.sin(2 * math.pi * notes[n] * t);
    }
  }
  return out;
}

double _peak(Float32List samples) =>
    samples.fold(0.0, (m, s) => s.abs() > m ? s.abs() : m);

/// Pumps the offline session for [ms] milliseconds of audio. The short
/// sleeps give the engine's background thread room to run: a patch looks
/// its buffers up and a sound finishes its setup there.
void _render(System sys, int ms) {
  final blocks = (sys.sessionSampleRate * ms / 1000 / System.blockSize).ceil();
  for (var done = 0; done < blocks; done += 4) {
    sys.update();
    sys.renderOffline(4);
    sleep(const Duration(milliseconds: 1));
  }
}

void main() {
  final sys = System.instance;
  sys.initOffline(); // 48 kHz, rendered by renderOffline on this thread
  final rate = sys.sessionSampleRate.round();

  // 1) The host side: fill a named buffer. Any patch that names
  //    `demo22.riff` now reads these samples.
  final riffSamples = _arpeggio(rate);
  final riff = dsp.SampleBuffer.named(_riffName)
    ..setContents(channels: 1, frames: riffSamples.length)
    ..copyIn(0, riffSamples);
  // The take has room for the whole riff; the patch records into it.
  final take = dsp.SampleBuffer.named(_takeName)
    ..setContents(channels: 1, frames: riffSamples.length);
  print(
    'Host: ${riff.name} holds ${riff.frames} frames '
    '(${riff.lengthMs.round()} ms), peak ${_peak(riffSamples).toStringAsFixed(3)}',
  );

  // 2) The patch side.
  final patcher = Patcher(mainOutputs: 2);
  final play = patcher.createObject(Obj.dPlay, args: _riffName);
  final half = patcher.createObject(Obj.dMultiply, args: '0.5');
  final dac = patcher.createObject(Obj.dDac);
  final record = patcher.createObject(Obj.dRecord, args: _takeName);
  patcher
    ..connect(play, outlet: 0, to: half, inlet: 0)
    ..connect(half, outlet: 0, to: dac, inlet: 0)
    ..connect(half, outlet: 0, to: dac, inlet: 1)
    ..connect(half, outlet: 0, to: record, inlet: 0);

  final sound = Sound.fromPatcher(patcher)..play();
  for (var i = 0; i < 2000 && !sound.isReady; i++) {
    _render(sys, 1);
  }
  _render(sys, 50); // let the patch find both buffers

  // 3) Start playing and recording in the same block, render the riff's
  //    length and a little more, then read the take back.
  record.sendFloat(0, 1);
  play.sendFloat(0, 1);
  _render(sys, riff.lengthMs.round() + 100);

  final taken = take.copyOut(0);
  var maxError = 0.0;
  for (var i = 0; i < taken.length; i++) {
    maxError = math.max(maxError, (taken[i] - 0.5 * riffSamples[i]).abs());
  }
  print(
    'Host: ${take.name} came back with peak '
    '${_peak(taken).toStringAsFixed(3)}; '
    'largest difference from half the riff: ${maxError.toStringAsExponential(1)}',
  );

  final path =
      '${Directory.systemTemp.path}${Platform.pathSeparator}yse_demo22_take.wav';
  take.write(path);
  print('Wrote the take to $path');

  // 4) Shares. Dropping the host's handle frees nothing the patch still
  //    reads: `~play` holds a share of its own, so the buffer, and its name,
  //    live on.
  riff.dispose();
  final found = dsp.SampleBuffer.find(_riffName);
  print(
    'After the host disposed its handle, $_riffName '
    '${found != null ? 'is still held by the patch' : 'is gone'}',
  );
  found?.dispose();

  play.sendFloat(0, 1); // and it still plays
  var peak = 0.0;
  for (var i = 0; i < 20; i++) {
    _render(sys, 10);
    peak = math.max(peak, Channel.master.peakLinearPost());
  }
  print(
    'Played again from the patch alone: master peak ${peak.toStringAsFixed(3)}',
  );

  sound.dispose();
  patcher.dispose();
  take.dispose();
  sys.close();
}
