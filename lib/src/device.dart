import 'dart:ffi';

import 'bindings/yse_bindings.g.dart';
import 'ffi_helpers.dart';
import 'library.dart';
import 'system.dart';

/// Read-only descriptor of an audio device on the host system.
///
/// Enumerated by the engine — only valid instances are those handed out
/// by [System.devices]. Inspect [name], [hostName], the channel-name
/// lists, supported sample rates, and buffer sizes; then build a
/// [DeviceSetup] from one and pass it to [System.openDevice].
///
/// The getters are bound-checked by the engine: the indexed lists stop at
/// the counts the device reports, and the scalar getters always return a
/// defined value (0 for an unreported size or latency, -1 for [id]).
class Device {
  final YseBindings _b;
  final Pointer<YseDevice> _handle;

  Device._(this._b, this._handle);

  /// Internal: wrap a borrowed pointer returned by `yse_system_get_device`.
  factory Device.borrowed(Pointer<YseDevice> handle) =>
      Device._(bindings, handle);

  /// Internal: native handle (for cross-wrapper plumbing).
  Pointer<YseDevice> get handle => _handle;

  /// Device name as reported by the host.
  String get name =>
      fetchString((buf, cap) => _b.device_get_name(_handle, buf, cap));

  /// Host (driver) name: `ASIO`, `WASAPI`, `ALSA`, `JACK`, ...
  String get hostName =>
      fetchString((buf, cap) => _b.device_get_type_name(_handle, buf, cap));

  /// Output channel names.
  List<String> get outputChannelNames {
    final n = _b.device_num_output_channels(_handle);
    return List<String>.generate(
      n,
      (i) => fetchString(
        (buf, cap) => _b.device_get_output_channel_name(_handle, i, buf, cap),
      ),
      growable: false,
    );
  }

  /// Input channel names.
  List<String> get inputChannelNames {
    final n = _b.device_num_input_channels(_handle);
    return List<String>.generate(
      n,
      (i) => fetchString(
        (buf, cap) => _b.device_get_input_channel_name(_handle, i, buf, cap),
      ),
      growable: false,
    );
  }

  /// All sample rates this device reports as supported.
  List<double> get sampleRates {
    final n = _b.device_num_sample_rates(_handle);
    return List<double>.generate(
      n,
      (i) => _b.device_get_sample_rate(_handle, i),
      growable: false,
    );
  }

  /// All buffer sizes this device reports as supported.
  List<int> get bufferSizes {
    final n = _b.device_num_buffer_sizes(_handle);
    return List<int>.generate(
      n,
      (i) => _b.device_get_buffer_size(_handle, i),
      growable: false,
    );
  }

  /// Default buffer size for this device, in frames.
  ///
  /// 0 means "the host does not advertise one", not "zero frames"; passed
  /// on to [DeviceSetup.bufferSize] it asks the backend to choose. The
  /// PortAudio enumerator (desktop) reports 0 for every device, so read the
  /// negotiated size back from [System.activeBufferSize] once the device is
  /// open.
  int get defaultBufferSize => _b.device_default_buffer_size(_handle);

  /// Reported output latency in samples.
  int get outputLatency => _b.device_output_latency(_handle);

  /// Reported input latency in samples.
  int get inputLatency => _b.device_input_latency(_handle);

  /// Host-assigned device ID, or `-1` when this descriptor refers to no
  /// device.
  ///
  /// Every device in [System.devices] carries a real, non-negative index.
  /// [System.openDevice] refuses a setup whose output device reads -1.
  int get id => _b.device_get_id(_handle);

  @override
  String toString() =>
      'Device($name on $hostName, '
      '${outputChannelNames.length}out/${inputChannelNames.length}in)';
}

/// Configuration passed to [System.openDevice].
///
/// Build one by selecting an output [Device], optionally an input [Device],
/// and (also optionally) a buffer size. The engine falls back to the
/// device's defaults for fields you don't set. A setup with no output
/// device is refused by [System.openDevice].
class DeviceSetup implements Finalizable {
  static final _finalizer = NativeFinalizer(
    bindings.addresses.device_setup_destroy.cast(),
  );

  final YseBindings _b;
  Pointer<YseDeviceSetup> _handle;

  DeviceSetup._(this._b, this._handle) {
    _finalizer.attach(this, _handle.cast(), detach: this);
  }

  /// Construct an empty setup. Configure with the [input], [output],
  /// [sampleRate], and [bufferSize] setters before passing to
  /// [System.openDevice].
  factory DeviceSetup() {
    final b = bindings;
    final h = b.device_setup_create();
    if (h.address == 0) {
      throw StateError('yse_device_setup_create returned null');
    }
    return DeviceSetup._(b, h);
  }

  /// Internal: native handle (used by `System.openDevice`).
  Pointer<YseDeviceSetup> get handle => _handle;

  /// Select the input device.
  set input(Device value) => _b.device_setup_set_input(_handle, value.handle);

  /// Select the output device.
  set output(Device value) => _b.device_setup_set_output(_handle, value.handle);

  /// Sample rate in Hz to open the device at; 0 (the default) means no
  /// request.
  ///
  /// This does **not** change a running session's rate. The session rate is
  /// fixed from [System.init] / [System.initOffline] until [System.close]:
  /// when this value differs from [System.sessionSampleRate],
  /// [System.openDevice] logs a warning and opens the stream at the session
  /// rate anyway (and throws if the device refuses that rate). To run at a
  /// given rate, set [System.requestedSampleRate] before init instead.
  set sampleRate(double value) =>
      _b.device_setup_set_sample_rate(_handle, value);

  /// Device buffer size in frames per callback. 0 lets the backend choose.
  set bufferSize(int value) => _b.device_setup_set_buffer_size(_handle, value);

  /// Output channel count of the device selected with [output]: every
  /// output the device advertises. 0 before an output device is set.
  ///
  /// This is not necessarily the stream width. [System.openDevice] opens
  /// only the outputs its layout uses, a share of this count (see
  /// [System.openDevice]). Since libYSE 3.2 the two can differ widely: ALSA's
  /// `default` and `pipewire` PCMs on a PipeWire desktop advertise 128
  /// outputs, and a stereo session on them opens two. Up to libYSE 3.1 the
  /// stream opened with every one of them.
  int get outputChannels => _b.device_setup_get_output_channels(_handle);

  /// Destroy the underlying native setup and detach the finalizer.
  void dispose() {
    if (_handle.address == 0) return;
    _finalizer.detach(this);
    _b.device_setup_destroy(_handle);
    _handle = nullptr;
  }
}
