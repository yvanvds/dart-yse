// Standalone DSP processors: offline-render a filtered oscillator.
//
// The classes in package:yse/dsp.dart are the engine's YSE::DSP library,
// the processors behind the patcher's `~` objects, run by your own code one
// block at a time on samples you own. This demo needs no engine session and
// no audio device:
//
//   1. a band-limited sawtooth (dsp.BlSaw) at 110 Hz,
//   2. through a resonant lowpass (dsp.Lores) whose cutoff sweeps from
//      200 Hz to 4 kHz, changed between blocks,
//   3. shaped by an ADSR envelope (dsp.Adsr), multiplied in on the Dart
//      side,
//
// rendered block by block into a Float32List, then written to a WAV file
// through a dsp.SampleBuffer. It prints the level and the brightness of
// every quarter second, so the sweep shows without listening to the file.
//
// Run from the dart-yse package root:
//   dart run example/demo21_dsp_processors.dart [out.wav]
// The file goes to the system temp folder unless a path is given.

// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:yse/dsp.dart' as dsp;

void main(List<String> args) {
  const rate = 48000; // processors run at 48 kHz until an engine session opens
  const seconds = 2;
  const blockSize = 128; // any length works; the engine steps in 128s
  const frames = rate * seconds;

  // The signal chain. Every processor is an ordinary Dart object over one
  // native handle; dispose() releases it (the garbage collector would too).
  final saw = dsp.BlSaw();
  final filter = dsp.Lores()..resonance = 0.6;
  final envelope = dsp.Adsr()
    ..attack = 20
    ..decay = 300
    ..sustain = 0.6
    ..release = 400;

  // Blocks are native float arrays with a Float32List view (`samples`).
  // Allocate them once and reuse them for every call: a process call copies
  // nothing on the Dart side.
  final audio = dsp.DspBlock(blockSize);
  final gain = dsp.DspBlock(blockSize);

  final out = Float32List(frames);
  envelope.trigger(0.8); // note on at the first sample
  var released = false;

  for (var start = 0; start < frames; start += blockSize) {
    final n = math.min(blockSize, frames - start);

    // Settings change between blocks: an exponential cutoff sweep, and a
    // note off 400 ms before the end so the release is heard.
    final t = start / frames;
    filter.cutoff = 200 * math.pow(4000 / 200, t).toDouble();
    if (!released && start >= frames - rate * 0.4) {
      envelope.trigger(0); // release
      released = true;
    }

    saw.process(audio, frequency: 110, length: n);
    filter.process(audio, audio, length: n); // in place
    envelope.process(gain, length: n);

    final a = audio.samples, g = gain.samples;
    for (var i = 0; i < n; i++) {
      out[start + i] = a[i] * g[i];
    }
  }

  saw.dispose();
  filter.dispose();
  envelope.dispose();

  // Every quarter second: the level, which follows the envelope, and the
  // brightness (the level of the sample-to-sample difference against the
  // level itself), which rises with the cutoff.
  const quarter = rate ~/ 4;
  for (var q = 0; q < frames ~/ quarter; q++) {
    var sum = 0.0, diff = 0.0;
    for (var i = q * quarter; i < (q + 1) * quarter; i++) {
      sum += out[i] * out[i];
      if (i > 0) diff += (out[i] - out[i - 1]) * (out[i] - out[i - 1]);
    }
    final rms = math.sqrt(sum / quarter);
    final brightness = math.sqrt(diff / sum);
    print(
      '${(q * 0.25).toStringAsFixed(2)} s  '
      'level ${rms.toStringAsFixed(3)}  '
      'brightness ${brightness.toStringAsFixed(3)}  '
      '${'#' * (brightness * 100).round()}',
    );
  }

  // A private (unnamed) sample buffer is the quickest way to a sound file:
  // copy the samples in and write it.
  final path = args.isNotEmpty
      ? File(args.first).absolute.path
      : '${Directory.systemTemp.path}${Platform.pathSeparator}'
            'yse_filtered_saw.wav';
  final buffer = dsp.SampleBuffer(frames: frames, sampleRate: rate.toDouble())
    ..copyIn(0, out);
  buffer.write(path);
  buffer.dispose();
  print('Wrote $frames samples (${seconds}s at $rate Hz) to $path');
}
