import 'dart:ffi';
import 'dart:typed_data';

import 'dsp_processor.dart';
import 'enums.dart' show CompressorDetector, LimiterMode;
import 'library.dart';

part 'dsp_dynamics.g.dart';

// The dynamics processors (yse_dsp_dynamics.h, #122): a lookahead limiter,
// a multiband compressor, a mixer fader and a normalizer. The plain
// accessors come from dsp_dynamics.g.dart (tool/gen_dsp_processors.dart);
// this file holds the constructors, the multi-channel process calls, the
// static helpers and the fader's position and size.
//
// The single-band compressor is the chainable `Compressor` DspObject of
// package:yse/yse.dart, not a processor here.
//
// Several channels cross as lists of blocks, one per channel: a null
// entry, or a channel past the list, reads as silence (an input) or is
// not written (an output). The native arrays of block addresses are
// allocated once per processor (DspBlockTable), so a call allocates
// nothing.

/// The process calls over several channels, with input and output tables
/// allocated once.
base mixin _Channels on DspProcessor {
  final _inputs = DspBlockTable();
  final _outputs = DspBlockTable();

  int _processChannels(
    List<DspBlock?> inputs,
    List<DspBlock?> outputs,
    int? length,
    int Function(
      Pointer<Pointer<Float>> inputs,
      Pointer<Pointer<Float>> outputs,
      int count,
      int length,
    )
    call,
  ) {
    final n = checkUnsigned(
      length ?? DspBlockTable.shortest([...inputs, ...outputs], 0),
      'length',
    );
    final count = inputs.length > outputs.length
        ? inputs.length
        : outputs.length;
    final inTable = _inputs;
    final outTable = _outputs;
    final written = call(
      inTable.fill(inputs, n, 'inputs', count: count),
      outTable.fill(outputs, n, 'outputs', count: count),
      count,
      n,
    );
    // The tables hold raw addresses: keep the blocks reachable until the
    // native call has returned.
    keepAlive(inputs);
    keepAlive(outputs);
    return written;
  }
}

/// A brickwall lookahead peak limiter: no output sample exceeds the
/// [threshold], and the gain comes down before a peak arrives instead of
/// after. MSP's `limi~`.
///
/// The input is delayed by the [lookahead] while the gain is worked out
/// from the undelayed input, so it ramps down over the lookahead and
/// reaches the gain a peak needs as that peak leaves the delay; the output
/// is [latency] samples late. The channels are linked: one gain, from the
/// loudest channel, for all of them, so their balance does not move. The
/// gain recovers over the [release] time, as [mode] says.
///
/// Mirrors the engine's `YSE::DSP::lookaheadLimiter`.
final class Limiter extends DspProcessor with _LimiterGenerated, _Channels {
  /// A limiter of [channels] channels (1 .. 64) with a delay line of
  /// [maxLookahead] samples (at most 65536). Threshold 0 dB, release 100
  /// ms, preamp and postamp 0 dB, [LimiterMode.exponential]. Allocates the
  /// delay line.
  Limiter({int channels = 1, int maxLookahead = 512})
    : super.adopt(
        bindings.dsp_limiter_create(
          checkUnsigned(channels, 'channels'),
          checkUnsigned(maxLookahead, 'maxLookahead'),
        ),
        'yse_dsp_limiter_create',
      );

  /// One frame: one sample per channel, [channels] of them, from [input]
  /// into [output]. Returns the number of channels. Throws [RangeError]
  /// when a block holds fewer than [channels] samples.
  int processFrame(DspBlock input, DspBlock output) {
    final n = channels;
    DspBlock.check(n, input, 'input');
    DspBlock.check(n, output, 'output');
    return bindings.dsp_limiter_process_frame(
      handle,
      input.pointer,
      output.pointer,
    );
  }

  /// Limits [length] samples of every channel at once: `inputs[c]` holds
  /// channel c in and `outputs[c]` receives it. A null input, or a channel
  /// past the list, reads as silence; a null output is not written;
  /// channels past [channels] are ignored. An output may be an input block
  /// (in place).
  ///
  /// [length] is by default the shortest block given. Every block must
  /// hold at least [length] samples. Returns the number of samples written.
  int processChannels(
    List<DspBlock?> inputs,
    List<DspBlock?> outputs, {
    int? length,
  }) => _processChannels(
    inputs,
    outputs,
    length,
    (i, o, count, n) =>
        bindings.dsp_limiter_process_channels(handle, i, o, count, n),
  );
}

/// A multiband compressor: the signal is split into 2 to 5 frequency
/// bands, each band has a compressor of its own, and the bands are added
/// back together.
///
/// Cascaded third-order crossovers ([crossover]) split the bands so they
/// add back up flat: with nothing compressed the output is the input with
/// only a phase shift, and no latency. Per band the signal goes through
/// the [drive], the band's compressor ([threshold], [ratio], [attack],
/// [release], [makeup]) and its [level]; the sum gets the [output] gain.
/// The channels of a band are linked: one gain, from all of them.
///
/// The setters may run on another thread than the one processing, as the
/// engine allows; a Dart processor stays on its isolate, so both run
/// there. This is the multiband counterpart of the chainable `Compressor`
/// effect of `package:yse/yse.dart`.
///
/// Mirrors the engine's `YSE::DSP::multibandCompressor`.
final class MultibandCompressor extends DspProcessor
    with _MultibandCompressorGenerated, _Channels {
  /// A compressor of [bands] bands (clamped to 2 .. 5) over [channels]
  /// channels (1 .. 8), every setting at its default.
  MultibandCompressor({int bands = 4, int channels = 2})
    : super.adopt(
        bindings.dsp_multiband_compressor_create(
          checkUnsigned(bands, 'bands'),
          checkUnsigned(channels, 'channels'),
        ),
        'yse_dsp_multiband_compressor_create',
      );

  /// The default frequency in Hz of crossover [index] for [bands] bands:
  /// 1000 for 2 bands; 300, 3000 for 3; 200, 1000, 5000 for 4; 120, 500,
  /// 2000, 8000 for 5. 0 out of range.
  static double defaultCrossover(int bands, int index) =>
      bindings.dsp_multiband_compressor_default_crossover(
        checkUnsigned(bands, 'bands'),
        checkUnsigned(index, 'index'),
      );

  /// Compresses [length] samples of every channel at once: `inputs[c]`
  /// holds channel c in and `outputs[c]` receives it. A null input, or a
  /// channel past the list, reads as silence; a null output is not
  /// written; channels past [channels] are ignored. An output may be an
  /// input block (in place).
  ///
  /// [length] is by default the shortest block given. Every block must
  /// hold at least [length] samples. Returns the number of samples written.
  int process(List<DspBlock?> inputs, List<DspBlock?> outputs, {int? length}) =>
      _processChannels(
        inputs,
        outputs,
        length,
        (i, o, count, n) =>
            bindings.dsp_multiband_compressor_process(handle, i, o, count, n),
      );
}

/// A mixer fader: multiplies a signal by the gain of a slider [position],
/// read off a log taper, and ramps to each new gain over [time] so a move
/// does not click. Max's `gain~`.
///
/// The slider has [size] steps, positions 0 .. size - 1. Position 0 is
/// silence; any other position p has the gain `scale * increment ^ (p -
/// size)` ([gainOf]). With the defaults a step is 0.6 dB, position 128 is
/// unity gain and the top, 157, 17.4 dB above it. A new fader is at
/// position 0, so the first position set fades in.
///
/// Mirrors the engine's `YSE::DSP::gainFader`.
final class GainFader extends DspProcessor with _GainFaderGenerated {
  /// A fader at position 0 (silence) with the default taper.
  GainFader()
    : super.adopt(
        bindings.dsp_gain_fader_create(),
        'yse_dsp_gain_fader_create',
      );

  /// The [size] of a new fader.
  static const int defaultSize = 158;

  /// The [scale] of a new fader.
  static const double defaultScale = 7.94321;

  /// The [increment] of a new fader: 0.6 dB.
  static const double defaultIncrement = 1.071519;

  /// The gain of [position] on a slider of [size] steps: 0 at position 0
  /// (or below), `scale * increment ^ (position - size)` otherwise. No
  /// processor needed.
  static double gainOf(
    int position, {
    int size = defaultSize,
    double scale = defaultScale,
    double increment = defaultIncrement,
  }) => bindings.dsp_gain_fader_gain(position, size, scale, increment);

  /// [position] as a fader of [size] steps uses it: its whole part, held
  /// to 0 .. size - 1. NaN is 0.
  static int positionOf(double position, int size) =>
      bindings.dsp_gain_fader_position(position, size);

  /// [steps] as a fader uses it as a [size]: its whole part, held to 2 ..
  /// 1048576. NaN is [defaultSize].
  static int sizeOf(double steps) => bindings.dsp_gain_fader_size(steps);

  /// The slider position in use, 0 .. [size] - 1; 0 by default. Setting it
  /// takes the whole part of the value ([positionOf]) and ramps the gain
  /// there over [time]; NaN is ignored.
  int get position => bindings.dsp_gain_fader_get_position(handle);
  set position(num value) =>
      bindings.dsp_gain_fader_set_position(handle, value.toDouble());

  /// The number of steps in use; 158 by default. Setting it takes the
  /// whole part of the value, held to 2 .. 1048576 ([sizeOf]), and holds
  /// the [position] to the new slider; NaN is ignored.
  int get size => bindings.dsp_gain_fader_get_size(handle);
  set size(num value) =>
      bindings.dsp_gain_fader_set_size(handle, value.toDouble());
}

/// Normalizes a signal in real time: scales every sample by the target
/// [amplitude] over the largest input magnitude so far, the [peak]. MSP's
/// `normalize~`.
///
/// Each sample first updates the peak and is then scaled, so the output
/// never exceeds the amplitude in magnitude and the sample that sets a new
/// peak comes out at exactly the amplitude. The peak only rises: a quieter
/// passage after a loud one stays quiet, until [reset].
///
/// Mirrors the engine's `YSE::DSP::normalize`.
final class Normalize extends DspProcessor with _NormalizeGenerated {
  /// A normalizer to amplitude 1, its peak at the minimum.
  Normalize()
    : super.adopt(bindings.dsp_normalize_create(), 'yse_dsp_normalize_create');
}
