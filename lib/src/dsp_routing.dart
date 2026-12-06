import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart' show MixExclusive;
import 'library.dart';

part 'dsp_routing.g.dart';

// The signal routing classes (yse_dsp_routing.h, #122): a selector / gate,
// a mix matrix and a voice allocator. The plain accessors come from
// dsp_routing.g.dart (tool/gen_dsp_processors.dart); this file holds the
// constructors, the calls over several channels, the static helpers and
// the voice allocator's calls with flag lists.
//
// Several channels cross as lists of blocks: a null input, or a channel
// past the list, is a silent input; a null output is not written. The
// native arrays of block addresses (DspBlockTable) and the voice
// allocator's flag arrays are allocated once per processor, so a call
// allocates nothing.
//
// The named signal buses of the engine are not wrapped: they are the
// transport of a patcher's ~send / ~receive, on the patcher's block clock.

/// Signal routing over a number of [channels], counted from 1: picks one
/// of several inputs for one output ([select]), or sends one input to one
/// of several outputs ([route]), the others silent. Max's `selector~` and
/// `gate~`.
///
/// Channel 0 is closed: nothing passes. The [open] channel is set, stepped
/// with [next], or read per sample from a control signal ([selectSignal],
/// [routeSignal]): below 1 closes, the whole part of a number from 1 up
/// opens that channel, at most the last ([channelOf]); in [stepMode] every
/// change of the whole part opens the next channel instead. A switch is
/// hard unless a [rampTime] crossfades it.
///
/// Use a selector either to select or to route, not both.
///
/// Mirrors the engine's `YSE::DSP::signalSelector`.
final class SignalSelector extends DspProcessor with _SignalSelectorGenerated {
  /// A selector of [channels] channels (clamped to 1 .. 128) with channel
  /// [open] open (0 closed, above the count the last), fully open from the
  /// start.
  SignalSelector({int channels = 1, int open = 0})
    : super.adopt(
        bindings.dsp_signal_selector_create(
          checkUnsigned(channels, 'channels'),
          open,
        ),
        'yse_dsp_signal_selector_create',
      );

  final _table = DspBlockTable();

  /// The channel a control value opens among [channels]: 0 below 1 and for
  /// NaN, else the whole part, at most [channels].
  static int channelOf(double value, int channels) => bindings
      .dsp_signal_selector_channel(value, checkUnsigned(channels, 'channels'));

  /// The channel after [open] among [channels]: 1 when [open] is 0 or
  /// less, or the last channel or beyond.
  static int nextChannel(int open, int channels) =>
      bindings.dsp_signal_selector_next_channel(
        open,
        checkUnsigned(channels, 'channels'),
      );

  /// Selects: [length] samples (by default as many as [output] holds) of
  /// the open input into [output]. `inputs[0]` is channel 1; a null entry,
  /// or a channel past the list, is a silent input. Every block must hold
  /// at least [length] samples. Returns the number of samples written.
  int select(List<DspBlock?> inputs, DspBlock output, {int? length}) {
    final n = DspBlock.span(length, output);
    final table = _table;
    final written = bindings.dsp_signal_selector_select(
      handle,
      table.fill(inputs, n, 'inputs'),
      inputs.length,
      output.pointer,
      n,
    );
    keepAlive(inputs);
    return written;
  }

  /// As [select], with the channel read per sample from [control].
  int selectSignal(
    List<DspBlock?> inputs,
    DspBlock output, {
    required DspBlock control,
    int? length,
  }) {
    final n = DspBlock.span(length, output);
    DspBlock.check(n, control, 'control');
    final table = _table;
    final written = bindings.dsp_signal_selector_select_signal(
      handle,
      table.fill(inputs, n, 'inputs'),
      inputs.length,
      control.pointer,
      output.pointer,
      n,
    );
    keepAlive(inputs);
    return written;
  }

  /// Routes: [length] samples of [input] (by default all of it) to the
  /// output of the open channel and silence to the others. `outputs[0]` is
  /// channel 1; a null entry is not written, and an entry past [channels]
  /// gets silence. Every block must hold at least [length] samples.
  /// Returns the number of samples written.
  int route(DspBlock input, List<DspBlock?> outputs, {int? length}) {
    final n = DspBlock.span(length, input);
    final table = _table;
    final written = bindings.dsp_signal_selector_route(
      handle,
      input.pointer,
      table.fill(outputs, n, 'outputs'),
      outputs.length,
      n,
    );
    keepAlive(outputs);
    return written;
  }

  /// As [route], with the channel read per sample from [control].
  int routeSignal(
    DspBlock input,
    List<DspBlock?> outputs, {
    required DspBlock control,
    int? length,
  }) {
    final n = DspBlock.span(length, input);
    DspBlock.check(n, control, 'control');
    final table = _table;
    final written = bindings.dsp_signal_selector_route_signal(
      handle,
      input.pointer,
      control.pointer,
      table.fill(outputs, n, 'outputs'),
      outputs.length,
      n,
    );
    keepAlive(outputs);
    return written;
  }
}

/// A signal matrix: [inputs] inputs, [outputs] outputs, both counted from
/// 0, and a gain at every crosspoint. Each output is the sum of every
/// input times the gain of their crosspoint. Max's `matrix~`.
///
/// A crosspoint with a gain of 0 is disconnected, any other gain (negative
/// too) connects it, and every crosspoint starts disconnected. Every
/// change ramps over [rampTime], so switching and mixing do not click. In
/// [exclusive] mode a connection disconnects the ones it would share an
/// input or an output with.
///
/// Mirrors the engine's `YSE::DSP::mixMatrix`.
final class MixMatrix extends DspProcessor with _MixMatrixGenerated {
  /// A matrix of [inputs] inputs and [outputs] outputs (each clamped to 1
  /// .. 128), nothing connected, with [defaultGain] the gain [connect]
  /// uses.
  MixMatrix({int inputs = 1, int outputs = 1, double defaultGain = 1})
    : super.adopt(
        bindings.dsp_mix_matrix_create(
          checkUnsigned(inputs, 'inputs'),
          checkUnsigned(outputs, 'outputs'),
          defaultGain,
        ),
        'yse_dsp_mix_matrix_create',
      );

  final _inputs = DspBlockTable();
  final _outputs = DspBlockTable();

  /// Sets the gain from [input] to [output], ramped over [rampTime], or
  /// over [ramp] ms for this change alone (below 0 is 0; not finite uses
  /// [rampTime]). 0 disconnects. A port the matrix lacks, or a gain that
  /// is not finite, is ignored.
  void setGain(int input, int output, double gain, {double? ramp}) {
    final i = checkUnsigned(input, 'input');
    final o = checkUnsigned(output, 'output');
    if (ramp == null) {
      bindings.dsp_mix_matrix_set(handle, i, o, gain);
    } else {
      bindings.dsp_mix_matrix_set_ramped(handle, i, o, gain, ramp);
    }
  }

  /// Mixes [length] samples: every output the sum of the inputs connected
  /// to it, each times its gain. `inputs[i]` is input i and `outputs[o]`
  /// output o. A null input, or an input past the list, is silent (its
  /// ramps still run); a null output is not written, and one past
  /// [outputs] gets silence. An output must not be an input block.
  ///
  /// [length] is by default the shortest block given. Every block must
  /// hold at least [length] samples. Returns the number of samples written.
  int process(List<DspBlock?> inputs, List<DspBlock?> outputs, {int? length}) {
    final n = checkUnsigned(
      length ?? DspBlockTable.shortest([...inputs, ...outputs], 0),
      'length',
    );
    final inTable = _inputs;
    final outTable = _outputs;
    final written = bindings.dsp_mix_matrix_process(
      handle,
      inTable.fill(inputs, n, 'inputs'),
      inputs.length,
      outTable.fill(outputs, n, 'outputs'),
      outputs.length,
      n,
    );
    keepAlive(inputs);
    keepAlive(outputs);
    return written;
  }
}

/// Allocates notes to a fixed pool of voices, numbered from 0: the policy
/// of a patcher's `.poly` and `~poly`.
///
/// A free voice is preferred, the lowest first; a voice is free when it
/// holds no note and the caller's `busy` flags do not mark it. With no free
/// voice and [steal] on, the voice started longest ago takes the note;
/// with [steal] off there is none ([noVoice]). A voice the `skip` flags
/// mark is never chosen nor stolen. [noteOn] makes a voice hold a pitch
/// until [noteOff] for that pitch; a pitch held twice is released oldest
/// first.
///
/// Mirrors the engine's `YSE::DSP::voiceAllocator`.
final class VoiceAllocator extends DspProcessor with _VoiceAllocatorGenerated {
  /// A pool of [capacity] voices (at least 1), all in use ([voices] is the
  /// capacity), stealing off.
  factory VoiceAllocator({int capacity = 16}) {
    RangeError.checkValueInInterval(capacity, 1, 0x7FFFFFFF, 'capacity');
    return VoiceAllocator._(bindings.dsp_voice_allocator_create(capacity));
  }

  VoiceAllocator._(Pointer<YseDspProcessor> handle)
    : super.adopt(handle, 'yse_dsp_voice_allocator_create') {
    _capacity = capacity;
    // Busy flags, skip flags and pitches, capacity ints each, then the
    // three ints of a YseDspVoiceAllocation.
    _memory = calloc<Int>(3 * _capacity + 3);
    _memoryFinalizer.attach(this, _memory.cast(), detach: this);
  }

  static final _memoryFinalizer = NativeFinalizer(calloc.nativeFree);

  late final int _capacity;
  late final Pointer<Int> _memory;

  Pointer<Int> get _busy => _memory;
  Pointer<Int> get _skip => _memory + _capacity;
  Pointer<Int> get _pitches => _memory + 2 * _capacity;
  Pointer<YseDspVoiceAllocation> get _allocation =>
      (_memory + 3 * _capacity).cast();

  /// What a call returns when there is no voice: -1.
  static const int noVoice = -1;

  /// Writes [busy] and [skip] into the native flag arrays and returns their
  /// addresses (null for a null list) and the number of flags, at most
  /// [capacity].
  (Pointer<Int>, Pointer<Int>, int) _flags(List<bool>? busy, List<bool>? skip) {
    final cap = _capacity;
    var flags = 0;
    if (busy != null && busy.length > flags) flags = busy.length;
    if (skip != null && skip.length > flags) flags = skip.length;
    if (flags > cap) flags = cap;
    Pointer<Int> write(List<bool>? list, Pointer<Int> out) {
      if (list == null) return nullptr;
      for (var v = 0; v < flags; v++) {
        out[v] = v < list.length && list[v] ? 1 : 0;
      }
      return out;
    }

    return (write(busy, _busy), write(skip, _skip), flags);
  }

  /// The voice the policy picks, without starting it, or [noVoice] when
  /// none fits. `busy[v]` true marks voice v busy, `skip[v]` true leaves it
  /// out; a voice past a list is neither, and flags past [capacity] are
  /// ignored.
  int choose({List<bool>? busy, List<bool>? skip}) {
    final (b, s, flags) = _flags(busy, skip);
    return bindings.dsp_voice_allocator_choose(handle, b, s, flags);
  }

  /// Starts a note of [pitch] on the voice [choose] picks (with the same
  /// [busy] and [skip] flags), which then holds it until a [noteOff].
  /// Returns that voice ([noVoice] when there is none), and whether it was
  /// stolen from a note it held, with that note's pitch.
  ({int voice, bool stolen, int stolenPitch}) noteOn(
    int pitch, {
    List<bool>? busy,
    List<bool>? skip,
  }) {
    final (b, s, flags) = _flags(busy, skip);
    final result = _allocation;
    bindings.dsp_voice_allocator_note_on(handle, pitch, b, s, flags, result);
    final r = result.ref;
    return (voice: r.voice, stolen: r.stolen != 0, stolenPitch: r.stolen_pitch);
  }

  /// Frees every voice that holds a note and returns them, in ascending
  /// order, each with the pitch it held.
  List<({int voice, int pitch})> releaseAll() {
    final voices = _busy;
    final pitches = _pitches;
    final n = bindings.dsp_voice_allocator_release_all(
      handle,
      voices,
      pitches,
      _capacity,
    );
    return [for (var i = 0; i < n; i++) (voice: voices[i], pitch: pitches[i])];
  }

  /// Whether [voice] holds a note; false for a voice out of range.
  bool holds(int voice) =>
      bindings.dsp_voice_allocator_holds(handle, voice) != 0;

  @override
  void dispose() {
    if (!isDisposed) {
      _memoryFinalizer.detach(this);
      calloc.free(_memory);
    }
    super.dispose();
  }
}
