import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart' show StftWindow, VectralMode;
import 'library.dart';

part 'dsp_spectral.g.dart';

// The spectral classes (yse_dsp_spectral.h, #125): streaming transforms,
// the short-time Fourier transform with its frame callback and its two
// halves, the frame clock, vectral, the frame-domain classes and the two
// spectral shifters. The plain accessors come from dsp_spectral.g.dart
// (tool/gen_dsp_processors.dart); this file holds the frame description
// (StftFrame), the constructors, the static helpers, the calls that take a
// frame and the STFT's process call with its callback bridge.

/// A run of bins of one short-time spectrum: what an [Stft] frame callback
/// gets, and the description the frame-domain processors ([FrameDelta],
/// [FrameAverage], [SpectralPitchShift], ...) take with their `processFrame`
/// calls. Mirrors the engine's `YSE::DSP::stftFrame`.
///
/// `real.samples[i]` and `imaginary.samples[i]` are bin [firstBin] + `i`,
/// for `i` from 0 to [count] - 1. Bin `k` is the frequency
/// `k * sampleRate / size`. The values are those of an unscaled transform:
/// a sine of amplitude 1 that fits a whole number of cycles in the frame
/// shows up, under a square window, with a magnitude of [size] / 2; a
/// window scales that by its mean.
///
/// **A frame of your own.** The constructor makes a description for a frame
/// loop of your own (an [StftAnalysis] and an [StftSynthesis] on a
/// [FrameClock]) or for the frame classes run outside a callback. Its
/// native memory is allocated once and freed with the object; change the
/// fields between calls rather than making a frame per call. A frame class
/// reads only the fields it documents; [real] and [imaginary] are used only
/// by the in-place calls of the shifters.
///
/// **A callback's frame.** The frame an [Stft.process] callback gets
/// describes the engine's own spectrum, and is valid only during the
/// callback: reading it afterwards throws [StateError]. Its fields are
/// read-only; its bins may be changed in place through [real] and
/// [imaginary], [DspBlock]s over the engine's memory, which must not be
/// kept past the callback either (the memory goes with the [Stft]). The
/// callback gets the same object, and the same two blocks, for every
/// frame, so it allocates nothing per frame.
final class StftFrame implements Finalizable {
  /// A frame description of [count] bins from [firstBin] on, of a frame of
  /// [bins] bins (by default [firstBin] + [count], a whole frame), [size]
  /// samples transformed every [hop] samples, with [index] frames before
  /// it. [real] and [imaginary] are the bins the in-place calls change;
  /// each must hold at least [count] values.
  StftFrame({
    required int count,
    int firstBin = 0,
    int? bins,
    int size = 0,
    int hop = 0,
    bool fullSpectrum = false,
    int index = 0,
    DspBlock? real,
    DspBlock? imaginary,
  }) : _pointer = calloc<YseDspStftFrame>(),
       _owned = true {
    _finalizer.attach(this, _pointer.cast(), detach: this);
    this
      ..count = count
      ..firstBin = firstBin
      ..bins = bins ?? firstBin + count
      ..size = size
      ..hop = hop
      ..fullSpectrum = fullSpectrum
      ..index = index
      ..real = real
      ..imaginary = imaginary;
  }

  /// The frame of a callback bridge: no memory of its own; [_enter] points
  /// it at the engine's frame for the length of one callback.
  StftFrame._callback() : _pointer = nullptr, _owned = false;

  static final _finalizer = NativeFinalizer(calloc.nativeFree);

  Pointer<YseDspStftFrame> _pointer;
  final bool _owned;

  // A frame of your own: the blocks set. A callback's frame: the views over
  // the engine's arrays, made again only when the arrays move.
  DspBlock? _real;
  DspBlock? _imaginary;

  /// The native frame. Throws [StateError] for a callback's frame outside
  /// its callback.
  Pointer<YseDspStftFrame> get _native {
    final p = _pointer;
    if (p.address == 0) {
      throw StateError(
        'An STFT frame is valid only during its callback; do not keep it',
      );
    }
    return p;
  }

  YseDspStftFrame get _ref => _native.ref;

  void _writable() {
    if (!_owned) {
      throw StateError(
        "A callback's frame is read-only; change its bins through real and "
        'imaginary',
      );
    }
  }

  /// Points a callback's frame at [p], the engine's frame.
  void _enter(Pointer<YseDspStftFrame> p) {
    _pointer = p;
    final f = p.ref;
    _real = _view(_real, f.real, f.count);
    _imaginary = _view(_imaginary, f.imaginary, f.count);
  }

  /// Ends a callback: the frame reads as invalid until the next.
  void _leave() => _pointer = nullptr;

  static DspBlock? _view(DspBlock? cached, Pointer<Float> p, int count) {
    if (p.address == 0) return null;
    if (cached != null &&
        cached.pointer.address == p.address &&
        cached.length == count) {
      return cached;
    }
    return borrowedBlock(p, count);
  }

  /// Whether this is a callback's frame (read-only, valid only during the
  /// callback) rather than one made with the constructor.
  bool get isCallbackFrame => !_owned;

  /// The bin `real[0]` holds.
  int get firstBin => _ref.first_bin;
  set firstBin(int value) {
    _writable();
    _ref.first_bin = checkUnsigned(value, 'firstBin');
  }

  /// How many bins the run holds.
  int get count => _ref.count;
  set count(int value) {
    _writable();
    _ref.count = checkUnsigned(value, 'count');
  }

  /// The bins of the whole frame.
  int get bins => _ref.bins;
  set bins(int value) {
    _writable();
    _ref.bins = checkUnsigned(value, 'bins');
  }

  /// The FFT size, in samples.
  int get size => _ref.size;
  set size(int value) {
    _writable();
    _ref.size = checkUnsigned(value, 'size');
  }

  /// Samples from one frame to the next.
  int get hop => _ref.hop;
  set hop(int value) {
    _writable();
    _ref.hop = checkUnsigned(value, 'hop');
  }

  /// Whether [bins] is the whole spectrum ([size] bins) rather than DC to
  /// Nyquist.
  bool get fullSpectrum => _ref.full_spectrum != 0;
  set fullSpectrum(bool value) {
    _writable();
    _ref.full_spectrum = value ? 1 : 0;
  }

  /// The frames completed before this one.
  int get index => _ref.index;
  set index(int value) {
    _writable();
    RangeError.checkNotNegative(value, 'index');
    _ref.index = value;
  }

  /// The real parts of the run's bins, or null when the frame has none. A
  /// callback's frame: a block over the engine's memory, [count] values
  /// long, valid only during the callback.
  DspBlock? get real {
    _native;
    return _real;
  }

  set real(DspBlock? block) {
    _writable();
    _real = block;
    _ref.real = block?.pointer ?? nullptr;
  }

  /// The imaginary parts of the run's bins, or null; as [real].
  DspBlock? get imaginary {
    _native;
    return _imaginary;
  }

  set imaginary(DspBlock? block) {
    _writable();
    _imaginary = block;
    _ref.imaginary = block?.pointer ?? nullptr;
  }

  /// The native frame for a call reading [count] values from each of
  /// [blocks]; throws [RangeError] when one holds fewer.
  Pointer<YseDspStftFrame> _forArrays(
    DspBlock? a,
    String aName, [
    DspBlock? b,
    String bName = '',
    DspBlock? c,
    String cName = '',
    DspBlock? d,
    String dName = '',
  ]) {
    final p = _native;
    final n = p.ref.count;
    if (a != null) DspBlock.check(n, a, aName);
    if (b != null) DspBlock.check(n, b, bName);
    if (c != null) DspBlock.check(n, c, cName);
    if (d != null) DspBlock.check(n, d, dName);
    return p;
  }

  /// The native frame for an in-place call on its own bins; throws
  /// [ArgumentError] when a frame of your own lacks [real] or [imaginary],
  /// and [RangeError] when one holds fewer than [count] values.
  Pointer<YseDspStftFrame> _forInPlace() {
    final p = _native;
    if (!_owned) return p;
    final re = _real;
    final im = _imaginary;
    if (re == null || im == null) {
      throw ArgumentError(
        'an in-place call needs the frame\'s real and imaginary blocks',
        'frame',
      );
    }
    final n = p.ref.count;
    DspBlock.check(n, re, 'frame.real');
    DspBlock.check(n, im, 'frame.imaginary');
    return p;
  }
}

/// The frame callback of an [Stft]: one [NativeCallable] per processor,
/// made the first time a callback is passed and closed by
/// [Stft.dispose] (or, for a processor that is never disposed, by a
/// [Finalizer] once it is collected). It holds no reference to the
/// processor, so a processor that is dropped can be collected.
///
/// `NativeCallable.isolateLocal`, not `listener`: the engine calls it
/// synchronously, on the calling thread, inside `yse_dsp_stft_process`,
/// once for every frame that completes in the call, and the callback
/// changes the bins in place through pointers that are valid only during
/// that call. The calling thread is this isolate's own (the processor never
/// leaves it), so an isolate-local callable runs the Dart closure right
/// there, and its changes reach the output. A listener would post each
/// frame to the event loop after the call had returned and the pointers
/// were gone, and could change nothing.
final class _FrameBridge {
  _FrameBridge() {
    callable = NativeCallable<YseDspStftFrameCallbackFunction>.isolateLocal(
      _call,
    )..keepIsolateAlive = false;
  }

  late final NativeCallable<YseDspStftFrameCallbackFunction> callable;
  final frame = StftFrame._callback();
  void Function(StftFrame frame)? onFrame;
  Object? error;
  StackTrace? trace;

  void _call(Pointer<YseDspStftFrame> native, Pointer<Void> _) {
    final f = onFrame;
    // After a throw the rest of the call's frames pass on unchanged.
    if (f == null || error != null) return;
    frame._enter(native);
    try {
      f(frame);
    } catch (e, s) {
      error = e;
      trace = s;
    } finally {
      frame._leave();
    }
  }
}

// ─── streamingFft / streamingInverseFft ────────────────────────────────

/// The shared part of [StreamingFft] and [StreamingInverseFft]: a complex
/// Fourier transform of successive frames of a stream, put out as a
/// stream. Mirrors the engine's `YSE::DSP::streamingTransform`.
///
/// **Framing.** Frames of [size] samples (a power of two, 16 to 65536), one
/// every [interval] samples (a power of two, at least the size), the first
/// [offset] samples into the stream, on a [FrameClock]'s schedule. The real
/// and imaginary inputs are taken in at positions 0 .. [size] - 1 of each
/// period; with an interval above the size, the samples after them are
/// not used.
///
/// **Output.** The sample after a frame's last one, the frame is
/// transformed and put out over the next [size] samples: sample `k` of the
/// output period is bin `k` (or, inverse, time sample `k`), the real part
/// on `realOut`, the imaginary part on `imaginaryOut`, and `syncOut` is
/// `k`. Outside an output period all three are 0. So the output lags the
/// input by [latency], one frame. The transform runs at the exact sample its
/// frame completes, so the output does not depend on the block size.
///
/// **Scaling.** Neither direction scales: a frame put through a
/// [StreamingFft] and then a [StreamingInverseFft] comes back [size] times
/// larger (and two frames later).
abstract base class StreamingTransform extends DspProcessor
    with _StreamingFftGenerated {
  StreamingTransform._(super.handle, super.constructor) : super.adopt();

  /// The frame size of a default transform.
  static const defaultSize = 512;

  /// The smallest frame size.
  static const minimumSize = 16;

  /// The largest frame size.
  static const maximumSize = 65536;

  /// The largest interval.
  static const maximumInterval = 16777216;

  /// A frame size as the transforms fit it: the power of two at or above
  /// [size], from [minimumSize] to [maximumSize].
  static int fitSize(int size) =>
      bindings.dsp_streaming_fft_fit_size(checkUnsigned(size, 'size'));

  /// An interval as the transforms fit it for frames of [size] (already
  /// fitted): the power of two at or above [interval], from [size] to
  /// [maximumInterval]; 0 means the size.
  static int fitInterval(int interval, int size) =>
      bindings.dsp_streaming_fft_fit_interval(
        checkUnsigned(interval, 'interval'),
        checkUnsigned(size, 'size'),
      );
}

/// A Fourier transform of a stream, frame by frame: every [interval]
/// samples, a frame of [size] input samples is transformed and put out as a
/// stream of bins, one per sample, over the next [size] samples. MSP's
/// `fft~`; see [StreamingTransform] for the framing, timing and scaling.
///
/// Bin `k` of a frame `x` is `X(k) = sum over n of x(n) * e^(-2 pi i k n /
/// size)`, for `k` from 0 to [size] - 1: the whole spectrum, the bins above
/// [size] / 2 the mirror (complex conjugate) of those below for a real
/// input. An impulse at the first sample of a frame gives 1 in every bin;
/// a cosine of `c` cycles per frame gives [size] / 2 in bins `c` and
/// [size] - `c`.
///
/// Mirrors the engine's `YSE::DSP::streamingFft`.
final class StreamingFft extends StreamingTransform {
  /// Frames of [size] samples ([StreamingTransform.fitSize]) every
  /// [interval] samples ([StreamingTransform.fitInterval]; 0: the size),
  /// the first [offset] samples into the stream.
  StreamingFft({int size = 512, int interval = 0, int offset = 0})
    : super._(
        bindings.dsp_streaming_fft_create(
          checkUnsigned(size, 'size'),
          checkUnsigned(interval, 'interval'),
          checkUnsigned(offset, 'offset'),
        ),
        'yse_dsp_streaming_fft_create',
      );
}

/// An inverse Fourier transform of a stream of bins, frame by frame: every
/// [interval] samples, a frame of [size] input samples is read as a
/// spectrum, bin `k` at sample `k`, and put out as a stream of samples over
/// the next [size] samples. MSP's `ifft~`; see [StreamingTransform] for the
/// framing, timing and scaling.
///
/// Sample `n` of the output is `x(n) = sum over k of X(k) * e^(2 pi i k n /
/// size)`, not divided by the size. Fed the bins of a [StreamingFft] with
/// the same size and interval (and an offset [size] later, which is the
/// same offset when the interval equals the size), it gives back the input
/// [size] times larger, 2 * [size] samples later.
///
/// Mirrors the engine's `YSE::DSP::streamingInverseFft`.
final class StreamingInverseFft extends StreamingTransform
    with _StreamingInverseFftGenerated {
  /// Frames of [size] bins ([StreamingTransform.fitSize]) every [interval]
  /// samples ([StreamingTransform.fitInterval]; 0: the size), the first
  /// [offset] samples into the stream.
  StreamingInverseFft({int size = 512, int interval = 0, int offset = 0})
    : super._(
        bindings.dsp_streaming_inverse_fft_create(
          checkUnsigned(size, 'size'),
          checkUnsigned(interval, 'interval'),
          checkUnsigned(offset, 'offset'),
        ),
        'yse_dsp_streaming_inverse_fft_create',
      );
}

// ─── stftAnalysis / stftSynthesis ──────────────────────────────────────

/// The analysis half of a short-time Fourier transform: the last [size]
/// samples of a stream, windowed and transformed on request. Mirrors the
/// engine's `YSE::DSP::stftAnalysis`.
///
/// [write] takes in samples as they come; [analyse] windows the latest
/// [size] of them and transforms them, and [spectrum] reads the result.
/// When to analyse is the caller's business, usually where a [FrameClock]
/// reports a completed frame; an [Stft] pairs an analysis with an
/// [StftSynthesis] on one clock, and a frame loop of your own can run
/// several of each on one. The spectrum holds [bins] bins and is not
/// scaled.
final class StftAnalysis extends DspProcessor with _StftAnalysisGenerated {
  /// Frames of [size] samples ([Stft.fitSize]), weighted with [window];
  /// [fullSpectrum] keeps every bin, rather than the [size] / 2 + 1 from
  /// DC to Nyquist.
  StftAnalysis({
    int size = 512,
    bool fullSpectrum = false,
    StftWindow window = StftWindow.hanning,
  }) : super.adopt(
         bindings.dsp_stft_analysis_create(
           checkUnsigned(size, 'size'),
           fullSpectrum ? 1 : 0,
           window.native,
         ),
         'yse_dsp_stft_analysis_create',
       );

  /// Takes in [length] samples of [samples] (by default all of it; any
  /// number). Returns the number of samples taken.
  int write(DspBlock samples, {int? length}) {
    final n = DspBlock.span(length, samples);
    return bindings.dsp_stft_analysis_write(handle, samples.pointer, n);
  }

  /// The spectrum of the last [analyse]: writes its first bins into [real]
  /// and [imaginary] (either may be left out), as many as the shorter of
  /// the two holds, and returns [bins]. Without either it only returns
  /// [bins].
  int spectrum({DspBlock? real, DspBlock? imaginary}) {
    final capacity = DspBlockTable.shortest([real, imaginary], 0);
    final r = bindings.dsp_stft_analysis_get_spectrum(
      handle,
      real?.pointer ?? nullptr,
      imaginary?.pointer ?? nullptr,
      capacity,
    );
    keepAlive(real);
    keepAlive(imaginary);
    return r;
  }
}

/// The synthesis half of a short-time Fourier transform: a spectrum
/// transformed back, windowed and overlap-added into an output stream.
/// Mirrors the engine's `YSE::DSP::stftSynthesis`.
///
/// Write a frame's bins with [setBins] (or sum several frames into one with
/// [addBins]) and call [synthesise]: the frame is transformed back,
/// weighted with the synthesis window and the overlap-add gain, and added
/// into the output from the next sample [read] puts out. The bins are 0
/// again afterwards. In half-spectrum mode the bins above Nyquist are
/// filled in as the mirror of those below.
///
/// **Overlap-add gain.** Each output sample is the sum of the overlapping
/// frames' windowed samples; the [gain] divides it by the sum of the
/// analysis window times the synthesis window over those frames at that
/// sample, and by the size (the inverse transform is not scaled). So an
/// unchanged spectrum comes back as exactly the input, for any window pair
/// and overlap whose products do not vanish (a Hann pair at an overlap of
/// 2 as well as 4).
final class StftSynthesis extends DspProcessor with _StftSynthesisGenerated {
  /// Frames of [size] samples ([Stft.fitSize]), [overlap] times overlapped
  /// ([Stft.fitOverlap]), weighted with [window], the overlap-add gain
  /// computed for frames analysed with [analysisWindow].
  StftSynthesis({
    int size = 512,
    int overlap = 4,
    bool fullSpectrum = false,
    StftWindow window = StftWindow.hanning,
    StftWindow analysisWindow = StftWindow.hanning,
  }) : super.adopt(
         bindings.dsp_stft_synthesis_create(
           checkUnsigned(size, 'size'),
           checkUnsigned(overlap, 'overlap'),
           fullSpectrum ? 1 : 0,
           window.native,
           analysisWindow.native,
         ),
         'yse_dsp_stft_synthesis_create',
       );

  /// Writes [count] bins (by default as many as the shorter of [real] and
  /// [imaginary] holds) from [firstBin] on; those past [bins] are dropped.
  /// Returns the bins written.
  int setBins(int firstBin, DspBlock real, DspBlock imaginary, {int? count}) =>
      bindings.dsp_stft_synthesis_set_bins(
        handle,
        checkUnsigned(firstBin, 'firstBin'),
        real.pointer,
        imaginary.pointer,
        _binCount(count, real, imaginary),
      );

  /// As [setBins], adding to the bins instead: frames summed into one.
  int addBins(int firstBin, DspBlock real, DspBlock imaginary, {int? count}) =>
      bindings.dsp_stft_synthesis_add_bins(
        handle,
        checkUnsigned(firstBin, 'firstBin'),
        real.pointer,
        imaginary.pointer,
        _binCount(count, real, imaginary),
      );

  static int _binCount(int? count, DspBlock real, DspBlock imaginary) {
    final n = DspBlock.span(count, real);
    DspBlock.check(n, imaginary, 'imaginary');
    return n;
  }

  /// Puts out the next [length] samples of the output (by default as many
  /// as [output] holds; any number) into [output]. Returns the number of
  /// samples written.
  int read(DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    return bindings.dsp_stft_synthesis_read(handle, output.pointer, n);
  }
}

// ─── stft ──────────────────────────────────────────────────────────────

/// A short-time Fourier transform: a stream cut into overlapping windowed
/// frames, each transformed, handed to a callback that may change its
/// bins, transformed back and overlap-added into the output. The engine of
/// every frequency-domain effect, and what a patch's `~pfft` runs a
/// subpatch on. Mirrors the engine's `YSE::DSP::stft`.
///
/// ```dart
/// final fx = dsp.Stft(size: 1024, overlap: 4);
/// fx.process(input, output, onFrame: (frame) {
///   final re = frame.real!.samples, im = frame.imaginary!.samples;
///   for (var i = 0; i < frame.count; i++) {
///     if (re[i] * re[i] + im[i] * im[i] < 1) re[i] = im[i] = 0; // a gate
///   }
/// });
/// ```
///
/// **Framing.** Frames of [size] samples (a power of two, 16 to 65536), one
/// every [hop] = [size] / [overlap] samples, the first [offset] samples in.
/// A frame is analysed, handed to the callback and synthesised at the exact
/// sample it completes, so several frames can complete in one call, or
/// none, and the output does not depend on the block size.
///
/// **Latency.** The output lags the input by [latency], the size: with an
/// unchanged spectrum the output is the input exactly, [size] samples
/// later.
///
/// **The callback** gets an [StftFrame] over the whole spectrum, [bins]
/// bins (first bin 0), and may change the bins in place. See [process] for
/// the thread it runs on and what it must not do.
///
/// Not wrapped: the engine's `analysis()` and `synthesis()` accessors. For a
/// frame loop of your own (several inputs or outputs on one clock), run an
/// [StftAnalysis] and an [StftSynthesis] on a [FrameClock].
final class Stft extends DspProcessor with _StftGenerated {
  /// Frames of [size] samples ([fitSize]), [overlap] times overlapped
  /// ([fitOverlap]), the first [offset] samples in (modulo the hop), Hann
  /// windows on both sides; [fullSpectrum] hands the callback every bin
  /// rather than DC to Nyquist.
  Stft({
    int size = 512,
    int overlap = 4,
    bool fullSpectrum = false,
    int offset = 0,
  }) : super.adopt(
         bindings.dsp_stft_create(
           checkUnsigned(size, 'size'),
           checkUnsigned(overlap, 'overlap'),
           fullSpectrum ? 1 : 0,
           checkUnsigned(offset, 'offset'),
         ),
         'yse_dsp_stft_create',
       );

  /// The frame size of a default transform.
  static const defaultSize = 512;

  /// The overlap of a default transform.
  static const defaultOverlap = 4;

  /// The smallest frame size.
  static const minimumSize = 16;

  /// The largest frame size.
  static const maximumSize = 65536;

  /// A frame size as the transform fits it: the power of two at or above
  /// [size], from [minimumSize] to [maximumSize].
  static int fitSize(int size) =>
      bindings.dsp_stft_fit_size(checkUnsigned(size, 'size'));

  /// An overlap as the transform fits it for frames of [size] (fitted): the
  /// power of two at or above [overlap], from 1 to the size.
  static int fitOverlap(int overlap, int size) => bindings.dsp_stft_fit_overlap(
    checkUnsigned(overlap, 'overlap'),
    checkUnsigned(size, 'size'),
  );

  /// Sample [n] (modulo [size]) of a periodic [window] of [size] samples:
  /// the shape at `n / size` of a period, the form whose overlapped copies
  /// sum to a constant.
  static double windowValue(StftWindow window, int n, int size) =>
      bindings.dsp_stft_window_value(
        window.native,
        checkUnsigned(n, 'n'),
        checkUnsigned(size, 'size'),
      );

  /// Writes a whole [window] of [size] samples (by default as many as
  /// [output] holds) into [output].
  static void fillWindow(StftWindow window, DspBlock output, {int? size}) {
    final n = DspBlock.span(size, output);
    bindings.dsp_stft_window_fill(window.native, output.pointer, n);
  }

  static final _bridges =
      Finalizer<NativeCallable<YseDspStftFrameCallbackFunction>>(
        (c) => c.close(),
      );

  _FrameBridge? _bridge;
  bool _running = false;

  /// Runs [length] samples of [input] (by default all of it) through the
  /// transform, into [output] (which may be [input]); returns the number of
  /// samples written. [onFrame] is called for every frame that completes in
  /// the call, with the frame's spectrum, which it may change in place;
  /// without it every frame passes on unchanged.
  ///
  /// **The callback runs on this isolate's thread, synchronously, inside
  /// this call**, once per completed frame, before [process] returns: the
  /// engine calls it from within `yse_dsp_stft_process` on the calling
  /// thread. Its [StftFrame], and the blocks [StftFrame.real] and
  /// [StftFrame.imaginary] over the engine's spectrum, are valid only
  /// during the callback: do not keep them. The callback is the hot path
  /// (a 512-sample, 4-times-overlapped transform calls it 375 times a
  /// second at 48 kHz) and should do its work in place, without awaiting
  /// anything. It must not call [process] or [dispose] on this transform
  /// (both throw [StateError]); other processors, such as the frame
  /// classes and shifters, may run on its frame.
  ///
  /// When [onFrame] throws, the rest of the call's frames pass on unchanged
  /// and the error is rethrown once the engine returns.
  int process(
    DspBlock input,
    DspBlock output, {
    int? length,
    void Function(StftFrame frame)? onFrame,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, output, 'output');
    final h = handle;
    if (_running) {
      throw StateError('Stft.process was called from its own frame callback');
    }
    if (onFrame == null) {
      return bindings.dsp_stft_process(
        h,
        input.pointer,
        output.pointer,
        n,
        nullptr,
        nullptr,
      );
    }
    final bridge = _bridge ??= _newBridge();
    bridge.onFrame = onFrame;
    _running = true;
    final int written;
    try {
      written = bindings.dsp_stft_process(
        h,
        input.pointer,
        output.pointer,
        n,
        bridge.callable.nativeFunction,
        nullptr,
      );
    } finally {
      _running = false;
      bridge.onFrame = null;
    }
    final error = bridge.error;
    if (error != null) {
      final trace = bridge.trace!;
      bridge
        ..error = null
        ..trace = null;
      Error.throwWithStackTrace(error, trace);
    }
    return written;
  }

  _FrameBridge _newBridge() {
    final bridge = _FrameBridge();
    _bridges.attach(this, bridge.callable, detach: this);
    return bridge;
  }

  /// Frees the native transform and its callback. Throws [StateError] from
  /// within its own frame callback.
  @override
  void dispose() {
    if (_running) {
      throw StateError('An Stft cannot be disposed from its own callback');
    }
    super.dispose();
    final bridge = _bridge;
    if (bridge != null) {
      _bridge = null;
      _bridges.detach(this);
      bridge.callable.close();
    }
  }
}

// ─── frameClock / vectral ──────────────────────────────────────────────

/// The schedule of a frame-based process over a sample stream: frames of
/// [size] samples, one starting every [interval] samples, the first
/// [offset] samples into the stream. Mirrors the engine's
/// `YSE::DSP::frameClock`.
///
/// Counting the stream's samples from 0, frame `m` covers samples
/// `offset + m * interval` up to `offset + m * interval + size - 1` and is
/// complete once its last sample has been taken in; whatever the frame
/// produces starts at the next sample. The clock knows nothing about
/// blocks: process a block as a few runs, each ending at the next event
/// ([untilFrame] samples until a frame completes, [advance] to move on by
/// a run of at most that many), so a frame completes at the same sample
/// whatever the block size. With an [StftAnalysis] and an [StftSynthesis]
/// it makes a frame loop of your own:
///
/// ```dart
/// var done = 0;
/// while (done < block.length) {
///   final run = math.min(clock.untilFrame(), block.length - done);
///   // write `run` samples into the analysis, read `run` from the synthesis
///   if (clock.advance(run)) { /* analyse, change the bins, synthesise */ }
///   done += run;
/// }
/// ```
final class FrameClock extends DspProcessor with _FrameClockGenerated {
  /// Frames of [size] samples (at least 1) every [interval] samples (at
  /// least 1), the first [offset] samples in (modulo the interval).
  FrameClock({int size = 512, int interval = 512, int offset = 0})
    : super.adopt(
        bindings.dsp_frame_clock_create(
          checkUnsigned(size, 'size'),
          checkUnsigned(interval, 'interval'),
          checkUnsigned(offset, 'offset'),
        ),
        'yse_dsp_frame_clock_create',
      );
}

/// Smooths a stream of frames index by index: each value of a frame
/// against the value at the same index in the frames before it, for stable
/// spectral displays and spectral envelope following. MSP's `vectral~`;
/// mirrors the engine's `YSE::DSP::vectral`.
///
/// The input is a stream of frames, one value per sample, with two index
/// signals that say where each sample belongs (typically a
/// [StreamingFft]'s bins with its `syncOut`). Each sample, the value at the
/// input index is smoothed towards the input sample and stored, and the
/// output is the stored value at the output index. An index is used as its
/// whole part; one outside the frame stores nothing or reads 0.
///
/// The smoothing runs across frames, with the [mode] the last of
/// [setRampSmooth] (lengths in frames; 1 and 1, the default, pass the
/// frames through), [setSlide] and [setDeltaClip] picked. Each mode keeps
/// its own settings, and choosing one keeps the stored values.
final class Vectral extends DspProcessor with _VectralGenerated {
  /// A frame of [capacity] values (clamped to 1 .. [maximumSize]), all
  /// used.
  Vectral({int capacity = defaultSize})
    : super.adopt(
        bindings.dsp_vectral_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_vectral_create',
      );

  /// The capacity of a default vectral.
  static const defaultSize = 512;

  /// The largest capacity.
  static const maximumSize = 65536;
}

// ─── the frame classes ─────────────────────────────────────────────────

/// The bins a frame class keeps by default: a half spectrum of an
/// 8192-point FFT.
const _defaultCapacity = 4096;

/// The change of every bin since the previous frame: `out = in - previous`,
/// bin by bin, the phase deviation of a phase vocoder given the phases of
/// successive frames. MSP's `framedelta~`; mirrors the engine's
/// `YSE::DSP::frameDelta`.
///
/// Frames come as runs of bins described by an [StftFrame], the values in
/// blocks of their own (what is differenced is usually a bin's phase, not
/// its real part): a whole frame from an [Stft] callback, or a frame cut
/// into runs in bin order. Every bin starts at 0, so the first frame comes
/// out as it went in. Bins at or past [capacity] put out 0; a frame with a
/// different number of bins than the one before clears every bin first;
/// an input that is not finite counts as 0.
final class FrameDelta extends DspProcessor with _FrameDeltaGenerated {
  /// Room for frames of [capacity] bins (clamped to 1 .. 65536).
  FrameDelta({int capacity = _defaultCapacity})
    : super.adopt(
        bindings.dsp_frame_delta_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_frame_delta_create',
      );

  /// One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
  /// from [input] into [output] (which may be [input]). Returns the count.
  int processFrame(StftFrame frame, DspBlock input, DspBlock output) =>
      bindings.dsp_frame_delta_process_frame(
        handle,
        frame._forArrays(input, 'input', output, 'output'),
        input.pointer,
        output.pointer,
      );
}

/// A running sum of every bin over successive frames: `out = previous +
/// in`, bin by bin, the running phase of a phase vocoder given successive
/// phase deviations. MSP's `frameaccum~`, the counterpart of
/// [FrameDelta]; mirrors the engine's `YSE::DSP::frameAccumulate`.
///
/// Every bin starts at 0, so a [FrameAccumulate] after a [FrameDelta]
/// gives the frames back. With [wrap] on, every sum is wrapped into
/// -pi .. pi and kept wrapped, so a phase that keeps advancing loses no
/// precision. Runs of bins, the capacity and non-finite input as
/// [FrameDelta].
final class FrameAccumulate extends DspProcessor
    with _FrameAccumulateGenerated {
  /// Room for frames of [capacity] bins (clamped to 1 .. 65536), the sums
  /// wrapped into -pi .. pi when [wrap] is set.
  FrameAccumulate({int capacity = _defaultCapacity, bool wrap = false})
    : super.adopt(
        bindings.dsp_frame_accumulate_create(
          checkUnsigned(capacity, 'capacity'),
          wrap ? 1 : 0,
        ),
        'yse_dsp_frame_accumulate_create',
      );

  /// One run of bins, as [FrameDelta.processFrame].
  int processFrame(StftFrame frame, DspBlock input, DspBlock output) =>
      bindings.dsp_frame_accumulate_process_frame(
        handle,
        frame._forArrays(input, 'input', output, 'output'),
        input.pointer,
        output.pointer,
      );
}

/// The running average of every bin over the last [frameCount] frames: a
/// smoothing in time, bin by bin. MSP's `frameaverage~`; mirrors the
/// engine's `YSE::DSP::frameAverage`.
///
/// Every bin starts at 0, so the first frames come out scaled down, the
/// first by 1 / [frameCount], and reach the average once that many frames
/// are in. A run begins a new frame when its [StftFrame.index] differs from
/// the run before or its first bin is not past the one before. The block
/// call cuts a stream into frames of [frameSize] samples across blocks (a
/// [StreamingFft]'s output), or, with [frameSize] 0, of one 128-sample
/// block each. Capacity and non-finite input as [FrameDelta].
final class FrameAverage extends DspProcessor with _FrameAverageGenerated {
  /// Room to average up to [maxFrames] frames (clamped to 1 .. 256) of
  /// [capacity] bins (clamped to 1 .. 65536); [frameCount] starts at
  /// [maxFrames].
  FrameAverage({int maxFrames = 4, int capacity = _defaultCapacity})
    : super.adopt(
        bindings.dsp_frame_average_create(
          checkUnsigned(maxFrames, 'maxFrames'),
          checkUnsigned(capacity, 'capacity'),
        ),
        'yse_dsp_frame_average_create',
      );

  /// One run of bins, as [FrameDelta.processFrame].
  int processFrame(StftFrame frame, DspBlock input, DspBlock output) =>
      bindings.dsp_frame_average_process_frame(
        handle,
        frame._forArrays(input, 'input', output, 'output'),
        input.pointer,
        output.pointer,
      );
}

/// A running average along each frame over the last [smoothness] values of
/// the same frame: a smoothing in frequency that never blurs one frame into
/// the next. MSP's `framesmooth~`; mirrors the engine's
/// `YSE::DSP::frameSmooth`.
///
/// Two windows. [processCentred] takes a whole frame and centres the window
/// on each value, so a feature of the spectrum stays where it is: what an
/// [Stft] callback, which gets whole frames, wants. [processFrame] takes a
/// frame as it streams in, in runs of bins, and lets the window trail the
/// value, so a feature moves up by ([smoothness] - 1) / 2 bins. At the
/// start of a frame the mean is over the values there are. No per-bin
/// state, so frames of any size.
final class FrameSmooth extends DspProcessor with _FrameSmoothGenerated {
  /// Averages over [smoothness] values (clamped to 1 .. 1024).
  FrameSmooth({int smoothness = 3})
    : super.adopt(
        bindings.dsp_frame_smooth_create(
          checkUnsigned(smoothness, 'smoothness'),
        ),
        'yse_dsp_frame_smooth_create',
      );

  /// A whole frame with the window centred on each value: [StftFrame.count]
  /// values from [input] into [output] (which may be [input]). Keeps
  /// nothing between calls; the frame's first bin is not used. Returns the
  /// count.
  int processCentred(StftFrame frame, DspBlock input, DspBlock output) =>
      bindings.dsp_frame_smooth_process_centred(
        handle,
        frame._forArrays(input, 'input', output, 'output'),
        input.pointer,
        output.pointer,
      );

  /// One run of bins with the window trailing each value, as
  /// [FrameDelta.processFrame]. A run continues the frame when it has the
  /// same index and bins as the run before and starts at the bin after its
  /// last.
  int processFrame(StftFrame frame, DspBlock input, DspBlock output) =>
      bindings.dsp_frame_smooth_process_frame(
        handle,
        frame._forArrays(input, 'input', output, 'output'),
        input.pointer,
        output.pointer,
      );
}

/// Puts out a stored frame, bin by bin, frame after frame: a spectrum drawn
/// from data, or a frozen one. MSP's `frame~`; mirrors the engine's
/// `YSE::DSP::frameSource`.
///
/// [setValues] sets the values; every frame then puts out bin `k` as value
/// `k`, and the bins no value was set for put out the [fill] value. In a
/// full-spectrum frame the bins above Nyquist put out 0, or with [mirror]
/// on the bin `size - k`. A value that is not finite is kept as 0; values
/// past [capacity] are not kept.
final class FrameSource extends DspProcessor with _FrameSourceGenerated {
  /// Room for [capacity] values (clamped to 1 .. 65536), none set.
  FrameSource({int capacity = _defaultCapacity})
    : super.adopt(
        bindings.dsp_frame_source_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_frame_source_create',
      );

  /// Sets bins [offset] .. [offset] + `values.length` - 1 to [values] (those
  /// past the capacity are dropped). The bins before [offset] keep their
  /// values and those after the last are no longer set, so values handed
  /// over in consecutive pieces build up one frame, and a set from 0
  /// replaces the whole frame. Copies [values].
  void setValues(List<double> values, {int offset = 0}) {
    final h = handle;
    final at = checkUnsigned(offset, 'offset');
    withFloats(
      values,
      (p) => bindings.dsp_frame_source_set(h, p, values.length, at),
    );
  }

  /// Takes over [source]'s values (as many as [capacity] holds), fill and
  /// mirror.
  void copy(FrameSource source) =>
      bindings.dsp_frame_source_copy(handle, source.handle);

  /// One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
  /// into [output]. Returns the count.
  int processFrame(StftFrame frame, DspBlock output) =>
      bindings.dsp_frame_source_process_frame(
        handle,
        frame._forArrays(output, 'output'),
        output.pointer,
      );
}

/// Keeps the last whole frame of a stream of frames, to be read as values:
/// a spectrum captured as data. MSP's `framesnap~`; mirrors the engine's
/// `YSE::DSP::frameSnapshot`.
///
/// A run begins a new frame when its [StftFrame.index] differs from the
/// run before or its first bin is not past the one before. A frame is
/// complete when its runs have covered bins 0 to `bins - 1` in order; it
/// then becomes the one [values] reads, and [frames] counts it. A frame
/// whose runs leave a gap is dropped. Bins past [capacity] are not kept;
/// a value that is not finite is kept as 0.
final class FrameSnapshot extends DspProcessor with _FrameSnapshotGenerated {
  /// Room for frames of [capacity] bins (clamped to 1 .. 65536).
  FrameSnapshot({int capacity = _defaultCapacity})
    : super.adopt(
        bindings.dsp_frame_snapshot_create(checkUnsigned(capacity, 'capacity')),
        'yse_dsp_frame_snapshot_create',
      );

  /// One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
  /// from [input]. Returns the count.
  int processFrame(StftFrame frame, DspBlock input) =>
      bindings.dsp_frame_snapshot_process_frame(
        handle,
        frame._forArrays(input, 'input'),
        input.pointer,
      );
}

// ─── the shifters ──────────────────────────────────────────────────────

/// Transposes a short-time spectrum by moving its peaks: the
/// frequency-domain pitch shifter behind a patch's `~gizmo`. MSP's
/// `gizmo~`, after Laroche and Dolson's peak shifting; mirrors the engine's
/// `YSE::DSP::spectralPitchShift`.
///
/// It takes whole frames (first bin 0) in cartesian form: in place on an
/// [Stft] callback's frame ([processInPlace]), or from input to output
/// blocks ([processFrame]). Each peak's region of bins moves to the bin
/// nearest its transposed frequency ([ratio] times the peak's true
/// frequency, plus [frequencyShift] Hz), its phase advanced to match, the
/// bins of a region locked to the peak. With [ratio] 1 and no frequency
/// shift a frame comes out as it went in, bit for bit. A bin moved out of
/// 0 .. Nyquist is folded back as it would alias, or with [clip] dropped.
/// Use an overlap of 4 or more for a clean shift.
final class SpectralPitchShift extends DspProcessor
    with _SpectralPitchShiftGenerated {
  /// Transposes by [ratio], keeping state for [capacity] bins (clamped to
  /// 1 .. 65536).
  SpectralPitchShift({double ratio = 1, int capacity = _defaultCapacity})
    : super.adopt(
        bindings.dsp_spectral_pitch_shift_create(
          ratio,
          checkUnsigned(capacity, 'capacity'),
        ),
        'yse_dsp_spectral_pitch_shift_create',
      );

  /// The highest [ratio]: four octaves up.
  static const maximumRatio = 16.0;

  /// One whole frame, in place on [StftFrame.real] and
  /// [StftFrame.imaginary] (an [Stft] callback's frame, or one of your own
  /// with both set). Returns the frame's count.
  int processInPlace(StftFrame frame) => bindings
      .dsp_spectral_pitch_shift_process_in_place(handle, frame._forInPlace());

  /// One whole frame from [inReal] and [inImaginary] (either may be left
  /// out: all 0) into [outReal] and [outImaginary] (which may be the
  /// inputs), [StftFrame.count] values each; the frame's own bins are not
  /// used. Returns the count.
  int processFrame(
    StftFrame frame, {
    DspBlock? inReal,
    DspBlock? inImaginary,
    required DspBlock outReal,
    required DspBlock outImaginary,
  }) {
    final written = bindings.dsp_spectral_pitch_shift_process_frame(
      handle,
      frame._forArrays(
        outReal,
        'outReal',
        outImaginary,
        'outImaginary',
        inReal,
        'inReal',
        inImaginary,
        'inImaginary',
      ),
      inReal?.pointer ?? nullptr,
      inImaginary?.pointer ?? nullptr,
      outReal.pointer,
      outImaginary.pointer,
    );
    keepAlive(inReal);
    keepAlive(inImaginary);
    return written;
  }
}

/// Shifts every frequency of a short-time spectrum by the same number of
/// Hz: the frequency-domain frequency shifter behind a patch's
/// `~fbinshift`. MSP's `fbinshift~`; mirrors the engine's
/// `YSE::DSP::spectralFreqShift`.
///
/// Unlike [SpectralPitchShift] it adds to frequencies rather than
/// multiplying them, so a harmonic sound stops being harmonic. It takes
/// whole frames (first bin 0) as the pitch shifter does. Every bin moves by
/// the shift rounded to whole bins, and the whole frame is turned by an
/// [angle] that advances frame by frame, so a fractional shift is heard as
/// such. With no shift a frame comes out as it went in, bit for bit. Out of
/// range bins fold back, or with [clip] are dropped. Use an overlap of 4
/// or more for a fractional shift.
final class SpectralFreqShift extends DspProcessor
    with _SpectralFreqShiftGenerated {
  /// Shifts by [frequencyShift] Hz, for frames of up to [capacity] bins
  /// (clamped to 1 .. 65536).
  SpectralFreqShift({
    double frequencyShift = 0,
    int capacity = _defaultCapacity,
  }) : super.adopt(
         bindings.dsp_spectral_freq_shift_create(
           frequencyShift,
           checkUnsigned(capacity, 'capacity'),
         ),
         'yse_dsp_spectral_freq_shift_create',
       );

  /// One whole frame in place, as [SpectralPitchShift.processInPlace].
  int processInPlace(StftFrame frame) => bindings
      .dsp_spectral_freq_shift_process_in_place(handle, frame._forInPlace());

  /// One whole frame from blocks to blocks, as
  /// [SpectralPitchShift.processFrame].
  int processFrame(
    StftFrame frame, {
    DspBlock? inReal,
    DspBlock? inImaginary,
    required DspBlock outReal,
    required DspBlock outImaginary,
  }) {
    final written = bindings.dsp_spectral_freq_shift_process_frame(
      handle,
      frame._forArrays(
        outReal,
        'outReal',
        outImaginary,
        'outImaginary',
        inReal,
        'inReal',
        inImaginary,
        'inImaginary',
      ),
      inReal?.pointer ?? nullptr,
      inImaginary?.pointer ?? nullptr,
      outReal.pointer,
      outImaginary.pointer,
    );
    keepAlive(inReal);
    keepAlive(inImaginary);
    return written;
  }
}
