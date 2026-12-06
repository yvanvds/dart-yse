// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_sample_buffer.h of the pinned engine.

part of 'dsp_sample_buffer.dart';

/// The generated accessors of [SampleReader].
base mixin _SampleReaderGenerated on DspProcessor {
  /// Reads [buffer] from the next call on; null unbinds, and an unbound reader
  /// reads silence. The reader takes a share of the buffer of its own, so it
  /// goes on reading it after every [SampleBuffer] handle on it is disposed,
  /// and lets go of it at the next [setBuffer] or at [dispose]. Allocates and
  /// locks: call it off a real-time loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_sample_reader_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The sample at [frame] of [channel]; 0 outside the buffer.
  double at(int channel, int frame) => bindings.dsp_sample_reader_at(
    handle,
    checkUnsigned(channel, 'channel'),
    checkUnsigned(frame, 'frame'),
  );

  /// [channel] at a fractional frame [position], linearly interpolated; 0
  /// outside the buffer.
  double linear(int channel, double position) =>
      bindings.dsp_sample_reader_linear(
        handle,
        checkUnsigned(channel, 'channel'),
        position,
      );

  /// [channel] at a fractional frame [position], through the 4-point cubic the
  /// players read with, the position held inside the buffer.
  double cubic(int channel, double position) =>
      bindings.dsp_sample_reader_cubic(
        handle,
        checkUnsigned(channel, 'channel'),
        position,
      );
}

/// The generated accessors of [SampleWriter].
base mixin _SampleWriterGenerated on DspProcessor {
  /// Writes [buffer] from the next call on; null unbinds, and an unbound writer
  /// writes nothing and reads silence. The writer takes a share of the buffer
  /// of its own, so it goes on with the buffer after every [SampleBuffer]
  /// handle on it is disposed, and lets go of it at the next [setBuffer] or at
  /// [dispose]. Allocates and locks: call it off a real-time loop.
  void setBuffer(SampleBuffer? buffer) {
    checkStatus(
      bindings.dsp_sample_writer_set_buffer(handle, buffer?.handle ?? nullptr),
      bindings,
    );
    keepAlive(buffer);
  }

  /// The sample at [frame] of [channel]; 0 outside the buffer.
  double at(int channel, int frame) => bindings.dsp_sample_writer_at(
    handle,
    checkUnsigned(channel, 'channel'),
    checkUnsigned(frame, 'frame'),
  );

  /// Sets the sample at [frame] of [channel] to [value], in place: every reader
  /// sees it at once, and the buffer's version does not change. False, writing
  /// nothing, outside the buffer.
  bool setSample(int channel, int frame, double value) =>
      bindings.dsp_sample_writer_set(
        handle,
        checkUnsigned(channel, 'channel'),
        checkUnsigned(frame, 'frame'),
        value,
      ) !=
      0;
}
