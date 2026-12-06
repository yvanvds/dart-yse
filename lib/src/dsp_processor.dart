import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'exception.dart';
import 'library.dart';

/// A standalone signal processor from the engine's `YSE::DSP` class library:
/// the base of every class in `package:yse/dsp.dart`.
///
/// A processor is not an effect. It is not attached to a sound or channel
/// and the engine never runs it: your code drives it, one call per block of
/// its own samples, for offline rendering, analysis or a callback of its
/// own. For a chainable insert effect see `DspObject`; for a graph see
/// `Patcher`.
///
/// Samples cross in [DspBlock]s, native float arrays you allocate once and
/// reuse. A process call takes its input and writes its output in place in
/// those blocks, copies nothing on the Dart side, and returns the number of
/// samples written. Any length is accepted; the engine works through it in
/// blocks of 128 samples, so a setting the engine reads "once per block" is
/// read once per 128 samples.
///
/// Processors follow the live engine sample rate: 48000 until a session
/// opens at another rate (`System.init`), and the session's rate after
/// that. No session is needed to use one.
///
/// **Threading.** A processor may be created and used on any isolate,
/// including one that never called `System.init()`: it touches none of the
/// engine's per-isolate command queues. A processor cannot be sent to
/// another isolate (it is [Finalizable]), so it is always used by the
/// isolate that made it, one call at a time, which is the engine's
/// one-thread-per-handle rule.
///
/// **Lifetime.** [dispose] frees the native processor at once; a processor
/// that is never disposed is freed when it is garbage collected. Using a
/// disposed processor throws [StateError].
abstract base class DspProcessor implements Finalizable {
  static final _finalizer = NativeFinalizer(
    bindings.addresses.dsp_processor_destroy.cast(),
  );

  Pointer<YseDspProcessor> _handle;

  /// Takes ownership of [handle], which the C constructor [constructor]
  /// returned. Throws [YseException] (with the engine's message) when the
  /// constructor returned null.
  ///
  /// Internal: each processor class passes the handle of its own native
  /// constructor, so a handle never reaches another class's functions.
  DspProcessor.adopt(Pointer<YseDspProcessor> handle, String constructor)
    : _handle = _checked(handle, constructor) {
    _finalizer.attach(this, _handle.cast(), detach: this);
  }

  static Pointer<YseDspProcessor> _checked(
    Pointer<YseDspProcessor> handle,
    String constructor,
  ) {
    if (handle.address != 0) return handle;
    final b = bindings;
    final cstr = b.last_error();
    final detail = cstr.address == 0
        ? '$constructor returned null'
        : cstr.cast<Utf8>().toDartString();
    b.clear_last_error();
    throw YseException(detail);
  }

  /// Internal: the native handle. Throws [StateError] after [dispose].
  Pointer<YseDspProcessor> get handle {
    final h = _handle;
    if (h.address == 0) {
      throw StateError('$runtimeType was used after dispose()');
    }
    return h;
  }

  /// Whether [dispose] has run.
  bool get isDisposed => _handle.address == 0;

  /// Frees the native processor. Idempotent.
  ///
  /// The engine never holds a processor (it is not in the audio graph), so
  /// the processor is destroyed at once.
  void dispose() {
    final h = _handle;
    if (h.address == 0) return;
    _finalizer.detach(this);
    _handle = nullptr;
    bindings.dsp_processor_destroy(h);
  }
}

/// A block of samples in native memory: what a [DspProcessor] reads its
/// input from and writes its output to.
///
/// Allocate a block once and reuse it for every call; a chain of
/// processors can pass one block from each to the next, or process in
/// place (the same block as input and output). [samples] is a
/// [Float32List] view of the same memory, so filling it and reading the
/// result copy nothing.
///
/// The memory is freed when both the block and every [samples] view of it
/// are unreachable: a view you keep stays valid after the block itself is
/// dropped. There is no `dispose`.
final class DspBlock implements Finalizable {
  DspBlock._(this._pointer, this.samples);

  /// A block of [length] samples, all 0.
  factory DspBlock(int length) {
    RangeError.checkValueInInterval(length, 1, _maxLength, 'length');
    final pointer = calloc<Float>(length);
    // The view owns the memory: its finalizer frees it once neither the
    // view nor this block (which holds the view) is reachable.
    return DspBlock._(
      pointer,
      pointer.asTypedList(length, finalizer: calloc.nativeFree),
    );
  }

  /// A block holding a copy of [values].
  factory DspBlock.fromList(List<double> values) =>
      DspBlock(values.length)..samples.setAll(0, values);

  /// A block over [length] floats of native memory at [pointer] that the
  /// engine owns: no finalizer, and valid only as long as that memory is.
  DspBlock._borrowed(Pointer<Float> pointer, int length)
    : this._(pointer, pointer.asTypedList(length));

  // The C API counts samples in an unsigned int.
  static const _maxLength = 0x7FFFFFFF;

  final Pointer<Float> _pointer;

  /// The samples, as a view of the native memory. Writes go straight to the
  /// memory a processor reads.
  final Float32List samples;

  /// The number of samples.
  int get length => samples.length;

  /// Internal: the native address.
  Pointer<Float> get pointer => _pointer;

  /// Sets every sample to [value].
  void fill(double value) => samples.fillRange(0, samples.length, value);

  /// Sets every sample to 0.
  void clear() => fill(0);

  /// Internal: the span of a process call, [length] or else the length of
  /// [first]. Throws [RangeError] when it is negative or past the end of
  /// [first].
  static int span(int? length, DspBlock first) {
    final n = length ?? first.samples.length;
    if (n < 0 || n > first.samples.length) {
      throw RangeError.range(n, 0, first.samples.length, 'length');
    }
    return n;
  }

  /// Internal: throws [RangeError] when [block] is shorter than [length].
  static void check(int length, DspBlock block, String name) {
    if (block.samples.length < length) {
      throw RangeError(
        '$name holds ${block.samples.length} samples, fewer than the '
        '$length to process',
      );
    }
  }

  /// Internal: the native address of [block], or null; checks its length
  /// like [check].
  static Pointer<Float> optional(int length, DspBlock? block, String name) {
    if (block == null) return nullptr;
    check(length, block, name);
    return block._pointer;
  }
}

/// Internal: a [DspBlock] over [length] floats at [pointer], memory the
/// engine owns (the bins of an STFT frame callback). Nothing frees it; the
/// block is valid only as long as the engine keeps that memory.
DspBlock borrowedBlock(Pointer<Float> pointer, int length) =>
    DspBlock._borrowed(pointer, length);

/// Internal: a native array of [DspBlock] addresses, for the calls that take
/// several channels as planar host arrays (`const float* const*`): N inputs
/// to M outputs.
///
/// A processor allocates one per array it passes, once, and refills it on
/// every call, so a call allocates nothing. The array grows (allocates)
/// only when a call passes more blocks than any call before it. The memory
/// is freed with the table (a [NativeFinalizer]); the table holds raw
/// addresses, so a caller keeps its blocks reachable until the native call
/// returns ([keepAlive]).
final class DspBlockTable implements Finalizable {
  /// A table with room for [capacity] blocks to start with.
  DspBlockTable([int capacity = 1]) : _capacity = capacity < 1 ? 1 : capacity {
    _pointer = calloc<Pointer<Float>>(_capacity);
    _finalizer.attach(this, _pointer.cast(), detach: this);
  }

  static final _finalizer = NativeFinalizer(calloc.nativeFree);

  int _capacity;
  late Pointer<Pointer<Float>> _pointer;

  /// Writes the address of each of [blocks] (null for a null entry) into
  /// the table, then null up to [count] entries (by default none), and
  /// returns it. Each block must hold at least [length] samples; [name]
  /// names the list in the [RangeError] otherwise.
  Pointer<Pointer<Float>> fill(
    List<DspBlock?> blocks,
    int length,
    String name, {
    int? count,
  }) {
    final size = count == null || count < blocks.length ? blocks.length : count;
    if (size > _capacity) {
      _finalizer.detach(this);
      calloc.free(_pointer);
      _capacity = size;
      _pointer = calloc<Pointer<Float>>(_capacity);
      _finalizer.attach(this, _pointer.cast(), detach: this);
    }
    final table = _pointer;
    for (var i = 0; i < blocks.length; i++) {
      table[i] = DspBlock.optional(length, blocks[i], '$name[$i]');
    }
    for (var i = blocks.length; i < size; i++) {
      table[i] = nullptr;
    }
    return table;
  }

  /// The shortest of the non-null [blocks], or [fallback] when there is
  /// none: the length a call over all of them can process.
  static int shortest(Iterable<DspBlock?> blocks, int fallback) {
    int? n;
    for (final b in blocks) {
      if (b != null && (n == null || b.length < n)) n = b.length;
    }
    return n ?? fallback;
  }
}

/// Internal: copies a list the engine reports snprintf-style (pass a null
/// array to learn the size, then fill an array of that size) into a new
/// [Float32List].
Float32List readFloatList(int Function(Pointer<Float> out, int capacity) get) {
  final size = get(nullptr, 0);
  if (size <= 0) return Float32List(0);
  return using((arena) {
    final out = arena<Float>(size);
    final n = get(out, size);
    return Float32List.fromList(out.asTypedList(n < size ? n : size));
  });
}

/// Internal: [readFloatList] for a list of doubles.
Float64List readDoubleList(
  int Function(Pointer<Double> out, int capacity) get,
) {
  final size = get(nullptr, 0);
  if (size <= 0) return Float64List(0);
  return using((arena) {
    final out = arena<Double>(size);
    final n = get(out, size);
    return Float64List.fromList(out.asTypedList(n < size ? n : size));
  });
}

/// Internal: the five values a `float out[5]` getter writes, or null when
/// it reports failure (returns 0).
Float32List? readFive(int Function(Pointer<Float> out) get) {
  return using((arena) {
    final out = arena<Float>(5);
    if (get(out) == 0) return null;
    return Float32List.fromList(out.asTypedList(5));
  });
}

/// Internal: copies [values] into native memory for the length of [body].
T withFloats<T>(List<double> values, T Function(Pointer<Float> p) body) {
  return using((arena) {
    final p = arena<Float>(values.isEmpty ? 1 : values.length);
    p.asTypedList(values.length).setAll(0, values);
    return body(p);
  });
}

/// Internal: [withFloats] for doubles.
T withDoubles<T>(List<double> values, T Function(Pointer<Double> p) body) {
  return using((arena) {
    final p = arena<Double>(values.isEmpty ? 1 : values.length);
    p.asTypedList(values.length).setAll(0, values);
    return body(p);
  });
}

/// Internal: throws [RangeError] unless [value] fits a C `unsigned int`.
int checkUnsigned(int value, String name) {
  RangeError.checkValueInInterval(value, 0, 0xFFFFFFFF, name);
  return value;
}

/// Internal: keeps [object] reachable up to this call, for native memory a
/// raw address taken from it points into (a reachability fence).
@pragma('vm:never-inline')
void keepAlive(Object? object) {}
