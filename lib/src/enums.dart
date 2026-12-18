// Enum values are self-documenting (mono, stereo, hall, cave) — the class-
// level doc explains the set. Individual docstrings would just repeat the
// name.
// ignore_for_file: public_member_api_docs

import 'bindings/yse_bindings.g.dart' as raw;

/// Speaker layout for [System.openDevice].
///
/// Values are kept in lockstep with `YSE::CHANNEL_TYPE` (see
/// `YseEngine/headers/enums.hpp`) so the Dart enum value cast equals
/// the underlying C enum.
enum ChannelType {
  /// Derive the layout from the output count. [System.openDevice] opens
  /// every output when the device's count has a layout of its own (1, 2,
  /// 4, 6, 7 or 8 outputs) and two otherwise.
  auto(raw.YseChannelType.YSE_CT_AUTO),
  mono(raw.YseChannelType.YSE_CT_MONO),
  stereo(raw.YseChannelType.YSE_CT_STEREO),
  quad(raw.YseChannelType.YSE_CT_QUAD),

  /// 5.1 surround.
  surround51(raw.YseChannelType.YSE_CT_51),

  /// 5.1-side variant.
  surround51Side(raw.YseChannelType.YSE_CT_51SIDE),

  /// 6.1 surround.
  surround61(raw.YseChannelType.YSE_CT_61),

  /// 7.1 surround.
  surround71(raw.YseChannelType.YSE_CT_71),

  /// Custom layout — the caller is expected to set speaker positions.
  /// [System.openDevice] opens every output the device advertises.
  custom(raw.YseChannelType.YSE_CT_CUSTOM);

  /// The raw FFI enum value passed to the C ABI.
  final raw.YseChannelType native;
  const ChannelType(this.native);
}

/// What the [System.setAutoReconnect] watchdog last did, read from
/// [System.reconnectState].
///
/// Values match `YSE::RECONNECT_STATE` (see `YseEngine/headers/enums.hpp`).
enum ReconnectState {
  /// No attempt since the session started, the last successful
  /// [System.openDevice], or the last [System.setAutoReconnect] call.
  none(raw.YseReconnectState.YSE_RS_NONE),

  /// The last attempt opened nothing; the watchdog tries again after the
  /// delay. No stream is open, so [System.refreshDevices] can be called to
  /// pick up a device that was plugged back in.
  reconnecting(raw.YseReconnectState.YSE_RS_RECONNECTING),

  /// The last attempt reopened the device the session had.
  restored(raw.YseReconnectState.YSE_RS_RESTORED),

  /// The session's device could not be reopened, so the default output
  /// device was opened instead (only with `fallbackToDefault`).
  fellBackToDefault(raw.YseReconnectState.YSE_RS_FELL_BACK_TO_DEFAULT),

  /// The attempt limit was reached and the watchdog stopped trying.
  failed(raw.YseReconnectState.YSE_RS_FAILED);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseReconnectState native;
  const ReconnectState(this.native);

  /// Maps a raw C-side [raw.YseReconnectState] to its Dart enum.
  static ReconnectState fromNative(raw.YseReconnectState native) =>
      values.firstWhere((e) => e.native == native);
}

/// Low-frequency-oscillator shape used by [DspObject.lfoType].
///
/// Values match `YSE::DSP::LFO_TYPE`.
enum LfoType {
  none(raw.YseLfoType.YSE_LFO_NONE),
  saw(raw.YseLfoType.YSE_LFO_SAW),
  sawReversed(raw.YseLfoType.YSE_LFO_SAW_REVERSED),
  triangle(raw.YseLfoType.YSE_LFO_TRIANGLE),
  sine(raw.YseLfoType.YSE_LFO_SINE),
  square(raw.YseLfoType.YSE_LFO_SQUARE),
  random(raw.YseLfoType.YSE_LFO_RANDOM);

  final raw.YseLfoType native;
  const LfoType(this.native);
}

/// Oscillator waveform for a synth's virtual-analog voice
/// ([Synth.setVaOscWave]).
///
/// Values match `YSE::SYNTH::VA_WAVEFORM` (see `synth/vaVoice.hpp`).
enum VaWaveform {
  /// Band-limited sawtooth.
  saw(raw.YseVaWaveform.YSE_VA_SAW),

  /// Band-limited pulse with variable width (PWM).
  pulse(raw.YseVaWaveform.YSE_VA_PULSE),

  /// Band-limited triangle.
  triangle(raw.YseVaWaveform.YSE_VA_TRIANGLE),

  /// Sine.
  sine(raw.YseVaWaveform.YSE_VA_SINE),

  /// White noise.
  noise(raw.YseVaWaveform.YSE_VA_NOISE),

  /// Morph across the wavetable bank (see [Synth.loadVaWavetable]).
  wavetable(raw.YseVaWaveform.YSE_VA_WAVETABLE);

  /// The raw FFI enum value passed to the C ABI.
  final raw.YseVaWaveform native;
  const VaWaveform(this.native);
}

/// LFO shape used by the [DspObject.sweep] constructor.
enum SweepShape {
  triangle(raw.YseDspSweepShape.YSE_SWEEP_TRIANGLE),
  saw(raw.YseDspSweepShape.YSE_SWEEP_SAW),
  square(raw.YseDspSweepShape.YSE_SWEEP_SQUARE);

  final raw.YseDspSweepShape native;
  const SweepShape(this.native);
}

/// Log-level filter for [Log].
///
/// Values match `YSE::ERROR_LEVEL`.
enum LogLevel {
  none(raw.YseErrorLevel.YSE_EL_NONE),
  error(raw.YseErrorLevel.YSE_EL_ERROR),
  warning(raw.YseErrorLevel.YSE_EL_WARNING),
  debug(raw.YseErrorLevel.YSE_EL_DEBUG);

  final raw.YseErrorLevel native;
  const LogLevel(this.native);
}

/// Data type produced by a patcher outlet ([PHandle.outputDataType]).
///
/// Values match `YSE::OUT_TYPE`.
enum OutType {
  invalid(raw.YseOutType.YSE_OUT_INVALID),
  bang(raw.YseOutType.YSE_OUT_BANG),
  float(raw.YseOutType.YSE_OUT_FLOAT),
  integer(raw.YseOutType.YSE_OUT_INT),
  buffer(raw.YseOutType.YSE_OUT_BUFFER),
  list(raw.YseOutType.YSE_OUT_LIST),
  any(raw.YseOutType.YSE_OUT_ANY);

  final raw.YseOutType native;
  const OutType(this.native);

  /// Maps a raw C-side [raw.YseOutType] to its Dart enum, defaulting to
  /// [OutType.invalid] for unknown values.
  static OutType fromNative(raw.YseOutType native) => values.firstWhere(
    (e) => e.native == native,
    orElse: () => OutType.invalid,
  );
}

/// Documentation category a patcher object type is filed under
/// ([PatcherObjectType.category]).
///
/// Drives the section headings on the patcher object reference. Values
/// match `YSE::PATCHER::pCategory` (mirrored by the C enum
/// `YsePCategory`).
enum PCategory {
  /// Uncategorised — should not reach a shipped object in practice.
  unset(raw.YsePCategory.YSE_PCAT_UNSET),

  /// Oscillators / signal generators.
  oscillator(raw.YsePCategory.YSE_PCAT_OSC),

  /// Filters.
  filter(raw.YsePCategory.YSE_PCAT_FILTER),

  /// Arithmetic / math objects.
  math(raw.YsePCategory.YSE_PCAT_MATH),

  /// Generic routing / utility objects.
  generic(raw.YsePCategory.YSE_PCAT_GENERIC),

  /// GUI control objects.
  gui(raw.YsePCategory.YSE_PCAT_GUI),

  /// Timing objects.
  time(raw.YsePCategory.YSE_PCAT_TIME),

  /// MIDI message objects.
  midi(raw.YsePCategory.YSE_PCAT_MIDI),

  /// Message steering (`.gate`, `.route`, `.sel`, ...).
  routing(raw.YsePCategory.YSE_PCAT_ROUTING),

  /// Control flow and ordering (`.trigger`, `.uzi`, ...).
  control(raw.YsePCategory.YSE_PCAT_CONTROL),

  /// Building and taking apart lists (`.pack`, `.zl`, ...).
  list(raw.YsePCategory.YSE_PCAT_LIST),

  /// Symbols and text (`.sprintf`, `.regexp`, ...).
  string(raw.YsePCategory.YSE_PCAT_STRING),

  /// Stores (`.coll`, `.table`, `.bag`, ...).
  collection(raw.YsePCategory.YSE_PCAT_COLLECTION),

  /// The `.dict` family.
  dict(raw.YsePCategory.YSE_PCAT_DICT),

  /// The `.array` family.
  array(raw.YsePCategory.YSE_PCAT_ARRAY),

  /// Random and probabilistic sources.
  random(raw.YsePCategory.YSE_PCAT_RANDOM),

  /// Audio and host I/O (`~adc`, `~dac`, `.s`, `.r`, `.print`, ...).
  io(raw.YsePCategory.YSE_PCAT_IO),

  /// Subpatchers and their inlets / outlets.
  encapsulation(raw.YsePCategory.YSE_PCAT_ENCAPSULATION),

  /// Timed recorders / players (`.seq`, `.mtr`, `.qlist`).
  sequence(raw.YsePCategory.YSE_PCAT_SEQUENCE),

  /// Signal analysis and metering (`~snapshot`, `~peakamp`, `~zerox`, ...).
  analysis(raw.YsePCategory.YSE_PCAT_ANALYSIS),

  /// Dynamics processing (`~comp`, `~limi`, `~peaklim`, `~multiband`, ...).
  dynamics(raw.YsePCategory.YSE_PCAT_DYNAMICS),

  /// Recording into and playing from buffers (`~play`, `~groove`, ...).
  sampling(raw.YsePCategory.YSE_PCAT_SAMPLING),

  /// FFT and frequency-domain processing (`~fft`, `~pfft`, ...).
  spectral(raw.YsePCategory.YSE_PCAT_SPECTRAL),

  /// Delay lines and feedback structures (`~tapin`, `~tapout`, `~comb`, ...).
  delay(raw.YsePCategory.YSE_PCAT_DELAY);

  final raw.YsePCategory native;
  const PCategory(this.native);

  /// Maps a raw C-side [raw.YsePCategory] to its Dart enum, defaulting to
  /// [PCategory.unset] for unknown values.
  static PCategory fromNative(raw.YsePCategory native) => values.firstWhere(
    (e) => e.native == native,
    orElse: () => PCategory.unset,
  );
}

/// One message kind a patcher inlet accepts ([PatcherInlet.accepts]).
///
/// The engine reports the set as an OR-ed bitmask; the wrapper decodes it
/// into a `Set<InletAccepts>`. Values match `YSE::PATCHER::InletType`
/// (mirrored by the C enum `YseInletAccepts`).
enum InletAccepts {
  /// Accepts an audio-rate DSP buffer.
  buffer(raw.YseInletAccepts.YSE_IN_ACCEPTS_BUFFER),

  /// Accepts a float.
  float(raw.YseInletAccepts.YSE_IN_ACCEPTS_FLOAT),

  /// Accepts an integer.
  integer(raw.YseInletAccepts.YSE_IN_ACCEPTS_INT),

  /// Accepts a bang.
  bang(raw.YseInletAccepts.YSE_IN_ACCEPTS_BANG),

  /// Accepts a list.
  ///
  /// This includes an inlet that takes its object's word messages (`clear`,
  /// `size 8`, `reset`), which travel as lists. Since libYSE 3.3 many more
  /// inlets report it; what they do with a message has not changed.
  list(raw.YseInletAccepts.YSE_IN_ACCEPTS_LIST),

  /// Accepts a link cord: the left inlet of `~tapout`.
  ///
  /// A link outlet ([PatcherOutlet.isLink], `~tapin`'s) connects only to an
  /// inlet that has this.
  link(raw.YseInletAccepts.YSE_IN_ACCEPTS_LINK);

  final raw.YseInletAccepts native;
  const InletAccepts(this.native);

  /// Decodes an engine `accepts` bitmask into the set of flags it encodes.
  static Set<InletAccepts> fromBitmask(int mask) => {
    for (final a in values)
      if (mask & a.native.value != 0) a,
  };
}

/// What [Patcher.connect] did with a cord.
///
/// Everything but [ok] is a refusal, which leaves the graph as it was. More
/// values may be added with later engines.
enum PatcherConnectResult {
  /// The cord is drawn.
  ok(raw.YsePatcherConnectResult.YSE_CONNECT_OK),

  /// The patcher is not initialised. A [Patcher] always is, so a host does
  /// not see this.
  notInitialized(raw.YsePatcherConnectResult.YSE_CONNECT_NOT_INITIALIZED),

  /// The patcher is disposed, or one of the handles refers to no object
  /// ([PHandle.id] is `null`).
  invalidHandle(raw.YsePatcherConnectResult.YSE_CONNECT_INVALID_HANDLE),

  /// One of the objects belongs to another patcher.
  foreignHandle(raw.YsePatcherConnectResult.YSE_CONNECT_FOREIGN_HANDLE),

  /// There is no such outlet or inlet on that object, or no boundary object
  /// claims that pin of a subpatcher.
  invalidPin(raw.YsePatcherConnectResult.YSE_CONNECT_INVALID_PIN),

  /// The same cord already exists.
  duplicate(raw.YsePatcherConnectResult.YSE_CONNECT_DUPLICATE),

  /// The inlet already has a link from another `~tapin`; it reads one delay
  /// line.
  linkOccupied(raw.YsePatcherConnectResult.YSE_CONNECT_LINK_OCCUPIED),

  /// A link outlet ([PHandle.isLinkOutput]) into an inlet that takes no link
  /// ([PHandle.acceptsLinkInput]).
  linkTarget(raw.YsePatcherConnectResult.YSE_CONNECT_LINK_TARGET),

  /// The signal cord would close a loop. Feed a signal back through
  /// `~tapin` / `~tapout` instead.
  signalLoop(raw.YsePatcherConnectResult.YSE_CONNECT_SIGNAL_LOOP),

  /// The cord would cross a `~poly` boundary.
  polyBoundary(raw.YsePatcherConnectResult.YSE_CONNECT_POLY_BOUNDARY),

  /// The signal cord would cross a `~pfft` boundary.
  pfftBoundary(raw.YsePatcherConnectResult.YSE_CONNECT_PFFT_BOUNDARY),

  /// The engine failed on the call itself; the reason is written to the
  /// engine log (see `Log.messages`).
  error(raw.YsePatcherConnectResult.YSE_CONNECT_ERROR);

  final raw.YsePatcherConnectResult native;
  const PatcherConnectResult(this.native);

  /// Maps a raw C-side [raw.YsePatcherConnectResult] to its Dart enum.
  static PatcherConnectResult fromNative(raw.YsePatcherConnectResult native) =>
      values.firstWhere((e) => e.native == native);
}

/// One of the three delay taps on a [DspObject.basicDelay] (and its
/// filtered subclasses).
enum DelayTap {
  first(raw.YseDspDelayTap.YSE_DELAY_TAP_FIRST),
  second(raw.YseDspDelayTap.YSE_DELAY_TAP_SECOND),
  third(raw.YseDspDelayTap.YSE_DELAY_TAP_THIRD);

  final raw.YseDspDelayTap native;
  const DelayTap(this.native);
}

/// Modulation character of a [Chorus] module.
///
/// Values match `YSE::DSP::MODULES::chorusMode` (see `chorus.hpp`).
enum ChorusMode {
  /// Longer base delay with a wide, slow sweep.
  chorus(raw.YseChorusMode.YSE_CHORUS_MODE_CHORUS),

  /// Short base delay with a feedback comb.
  flanger(raw.YseChorusMode.YSE_CHORUS_MODE_FLANGER);

  final raw.YseChorusMode native;
  const ChorusMode(this.native);
}

/// One of the four fixed bands of a [ParametricEq].
///
/// Values match `YSE::DSP::MODULES::eqBand` (see `parametricEQ.hpp`). The
/// `YSE_EQ_BAND_COUNT` sentinel is intentionally omitted.
enum EqBand {
  /// Low shelf.
  lowShelf(raw.YseEqBand.YSE_EQ_LOW_SHELF),

  /// First peaking band.
  peak1(raw.YseEqBand.YSE_EQ_PEAK_1),

  /// Second peaking band.
  peak2(raw.YseEqBand.YSE_EQ_PEAK_2),

  /// High shelf.
  highShelf(raw.YseEqBand.YSE_EQ_HIGH_SHELF);

  final raw.YseEqBand native;
  const EqBand(this.native);
}

/// Level-detector mode of a [Compressor], and of every band of a
/// [MultibandCompressor] (`package:yse/dsp.dart`).
///
/// Values match `YSE::DSP::MODULES::compressorDetector` (see `compressor.hpp`).
enum CompressorDetector {
  /// Instantaneous linked peak.
  peak(raw.YseCompressorDetector.YSE_COMPRESSOR_DETECT_PEAK),

  /// Short mean-square window.
  rms(raw.YseCompressorDetector.YSE_COMPRESSOR_DETECT_RMS);

  final raw.YseCompressorDetector native;
  const CompressorDetector(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static CompressorDetector fromNative(raw.YseCompressorDetector native) =>
      values.firstWhere((e) => e.native == native);
}

/// Named reverb-tail presets for [Reverb.preset].
///
/// Values match `YSE::REVERB_PRESET`.
enum ReverbPreset {
  off(raw.YseReverbPreset.YSE_REVERB_OFF),
  generic(raw.YseReverbPreset.YSE_REVERB_GENERIC),
  padded(raw.YseReverbPreset.YSE_REVERB_PADDED),
  room(raw.YseReverbPreset.YSE_REVERB_ROOM),
  bathroom(raw.YseReverbPreset.YSE_REVERB_BATHROOM),
  stoneroom(raw.YseReverbPreset.YSE_REVERB_STONEROOM),
  largeroom(raw.YseReverbPreset.YSE_REVERB_LARGEROOM),
  hall(raw.YseReverbPreset.YSE_REVERB_HALL),
  cave(raw.YseReverbPreset.YSE_REVERB_CAVE),
  sewerpipe(raw.YseReverbPreset.YSE_REVERB_SEWERPIPE),
  underwater(raw.YseReverbPreset.YSE_REVERB_UNDERWATER);

  /// The raw FFI enum value passed to the C ABI.
  final raw.YseReverbPreset native;
  const ReverbPreset(this.native);
}

/// What the points of a [ScopeTrace] hold.
///
/// Values match `YSE::DSP::scopeCapture::MODE` (see
/// `dsp/analysis/scopeCapture.hpp`).
enum ScopeMode {
  /// One signal: each point holds the minimum and the maximum of its
  /// samples ([ScopeTrace.mins], [ScopeTrace.maxs]).
  waveform(raw.YseDspScopeMode.YSE_DSP_SCOPE_WAVEFORM),

  /// Two signals: each point holds the first X sample and the Y sample
  /// beside it ([ScopeTrace.xs], [ScopeTrace.ys]).
  xy(raw.YseDspScopeMode.YSE_DSP_SCOPE_XY);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspScopeMode native;
  const ScopeMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static ScopeMode fromNative(raw.YseDspScopeMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// What the bins of a [SpectrumFrame] hold.
///
/// Values match `YSE::DSP::spectrumAnalyzer::MODE` (see
/// `dsp/analysis/spectrumAnalyzer.hpp`).
enum SpectrumMode {
  /// Each bin's amplitude, scaled so a sine reads its own amplitude.
  amplitude(raw.YseDspSpectrumMode.YSE_DSP_SPECTRUM_AMPLITUDE),

  /// Each bin's phase in radians.
  phase(raw.YseDspSpectrumMode.YSE_DSP_SPECTRUM_PHASE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSpectrumMode native;
  const SpectrumMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SpectrumMode fromNative(raw.YseDspSpectrumMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [PlotAxis] is spread.
///
/// Values match `YSE::DSP::plotData::SCALE` (see
/// `dsp/analysis/plotData.hpp`).
enum PlotScale {
  linear(raw.YseDspPlotScale.YSE_DSP_PLOT_LINEAR),
  log(raw.YseDspPlotScale.YSE_DSP_PLOT_LOG);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspPlotScale native;
  const PlotScale(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static PlotScale fromNative(raw.YseDspPlotScale native) =>
      values.firstWhere((e) => e.native == native);
}

/// What the values of a [PlotSubplot] are.
///
/// Values match `YSE::DSP::plotData::FILTER` (see
/// `dsp/analysis/plotData.hpp`).
enum PlotFilter {
  /// The values as they are.
  none(raw.YseDspPlotFilter.YSE_DSP_PLOT_FILTER_NONE),

  /// Every value converted from an amplitude to decibels.
  atodb(raw.YseDspPlotFilter.YSE_DSP_PLOT_FILTER_ATODB);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspPlotFilter native;
  const PlotFilter(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static PlotFilter fromNative(raw.YseDspPlotFilter native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a mouse gesture does on a `~waveform` display
/// ([WaveformViewState.mode]).
///
/// Values match `YSE::DSP::waveformView::MODE` (see
/// `dsp/sampling/waveformView.hpp`).
enum WaveformMode {
  /// Nothing but the mouse outlet: display only.
  none(raw.YseDspWaveformMode.YSE_DSP_WAVEFORM_NONE),

  /// The selection runs from the click to the mouse.
  select(raw.YseDspWaveformMode.YSE_DSP_WAVEFORM_SELECT),

  /// The selection edge nearer the click follows the mouse.
  loop(raw.YseDspWaveformMode.YSE_DSP_WAVEFORM_LOOP),

  /// Dragging scrolls and zooms the display.
  move(raw.YseDspWaveformMode.YSE_DSP_WAVEFORM_MOVE),

  /// Dragging writes the samples under the mouse into the buffer.
  draw(raw.YseDspWaveformMode.YSE_DSP_WAVEFORM_DRAW);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveformMode native;
  const WaveformMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveformMode fromNative(raw.YseDspWaveformMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a `~waveform` selection snaps to ([WaveformViewState.snap]).
///
/// Values match `YSE::DSP::waveformView::SNAP`.
enum WaveformSnap {
  none(raw.YseDspWaveformSnap.YSE_DSP_WAVEFORM_SNAP_NONE),

  /// The grid.
  grid(raw.YseDspWaveformSnap.YSE_DSP_WAVEFORM_SNAP_GRID),

  /// The grid divided by [WaveformViewState.ticks].
  tick(raw.YseDspWaveformSnap.YSE_DSP_WAVEFORM_SNAP_TICK),

  /// The nearest zero crossing of the channel shown.
  zero(raw.YseDspWaveformSnap.YSE_DSP_WAVEFORM_SNAP_ZERO);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveformSnap native;
  const WaveformSnap(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveformSnap fromNative(raw.YseDspWaveformSnap native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a `~waveform` grid and play-position line are counted in
/// ([WaveformViewState.unit]).
///
/// Values match `YSE::DSP::waveformView::UNIT`.
enum WaveformUnit {
  /// Milliseconds.
  ms(raw.YseDspWaveformUnit.YSE_DSP_WAVEFORM_MS),

  /// Samples at the buffer's own rate.
  samples(raw.YseDspWaveformUnit.YSE_DSP_WAVEFORM_SAMPLES),

  /// A fraction of the buffer's length.
  phase(raw.YseDspWaveformUnit.YSE_DSP_WAVEFORM_PHASE),

  /// Bars (the grid) and beats (the line) at [WaveformViewState.bpm].
  bpm(raw.YseDspWaveformUnit.YSE_DSP_WAVEFORM_BPM);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveformUnit native;
  const WaveformUnit(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveformUnit fromNative(raw.YseDspWaveformUnit native) =>
      values.firstWhere((e) => e.native == native);
}

// ─── standalone DSP processors (package:yse/dsp.dart, #113) ───────────────

/// How a filter processor ([OnePole], [StateVariableFilter]) reads its
/// frequency.
///
/// Values match `YSE::DSP::onePole::FREQUENCY_MODE`.
enum FrequencyMode {
  /// A frequency in Hz.
  hz(raw.YseDspFrequencyMode.YSE_DSP_FREQUENCY_HZ),

  /// 0 .. 1 spanning 0 .. a quarter of the sample rate.
  linear(raw.YseDspFrequencyMode.YSE_DSP_FREQUENCY_LINEAR),

  /// 0 .. 1 read as the filter's frequency coefficient.
  radians(raw.YseDspFrequencyMode.YSE_DSP_FREQUENCY_RADIANS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspFrequencyMode native;
  const FrequencyMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static FrequencyMode fromNative(raw.YseDspFrequencyMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// The biquad designs a [FilterCoefficients] processor computes.
///
/// The `gain*` types scale the response by the linear gain. Values match
/// `YSE::DSP::filterCoefficients::TYPE`.
enum FilterType {
  /// No filter: the coefficients pass the input unchanged.
  off(raw.YseDspFilterType.YSE_DSP_FILTER_OFF),
  lowpass(raw.YseDspFilterType.YSE_DSP_FILTER_LOWPASS),
  highpass(raw.YseDspFilterType.YSE_DSP_FILTER_HIGHPASS),
  bandpass(raw.YseDspFilterType.YSE_DSP_FILTER_BANDPASS),
  bandstop(raw.YseDspFilterType.YSE_DSP_FILTER_BANDSTOP),

  /// A peak or notch: boost or cut around the frequency.
  peakNotch(raw.YseDspFilterType.YSE_DSP_FILTER_PEAKNOTCH),
  lowShelf(raw.YseDspFilterType.YSE_DSP_FILTER_LOWSHELF),
  highShelf(raw.YseDspFilterType.YSE_DSP_FILTER_HIGHSHELF),
  resonant(raw.YseDspFilterType.YSE_DSP_FILTER_RESONANT),
  allpass(raw.YseDspFilterType.YSE_DSP_FILTER_ALLPASS),
  gainLowpass(raw.YseDspFilterType.YSE_DSP_FILTER_GAINLPASS),
  gainHighpass(raw.YseDspFilterType.YSE_DSP_FILTER_GAINHPASS),
  gainBandpass(raw.YseDspFilterType.YSE_DSP_FILTER_GAINBPASS),
  gainBandstop(raw.YseDspFilterType.YSE_DSP_FILTER_GAINBSTOP),
  gainResonant(raw.YseDspFilterType.YSE_DSP_FILTER_GAINRESONANT),
  gainAllpass(raw.YseDspFilterType.YSE_DSP_FILTER_GAINAPASS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspFilterType native;
  const FilterType(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static FilterType fromNative(raw.YseDspFilterType native) =>
      values.firstWhere((e) => e.native == native);
}

/// The shape of a [FilterDesign]'s response.
///
/// Values match `YSE::DSP::filterDesign::RESPONSE`.
enum DesignResponse {
  lowpass(raw.YseDspDesignResponse.YSE_DSP_DESIGN_LOWPASS),
  highpass(raw.YseDspDesignResponse.YSE_DSP_DESIGN_HIGHPASS),
  bandpass(raw.YseDspDesignResponse.YSE_DSP_DESIGN_BANDPASS),
  bandstop(raw.YseDspDesignResponse.YSE_DSP_DESIGN_BANDSTOP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspDesignResponse native;
  const DesignResponse(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static DesignResponse fromNative(raw.YseDspDesignResponse native) =>
      values.firstWhere((e) => e.native == native);
}

/// The family of the analog prototype a [FilterDesign] starts from.
///
/// Values match `YSE::DSP::filterDesign::TOPOLOGY`.
enum DesignTopology {
  /// Flat passband, monotonic stopband.
  butterworth(raw.YseDspDesignTopology.YSE_DSP_DESIGN_BUTTERWORTH),

  /// Passband ripple ([FilterDesign.passbandRipple]), the steepest
  /// transition.
  chebyshev1(raw.YseDspDesignTopology.YSE_DSP_DESIGN_CHEBYSHEV_1),

  /// Flat passband, stopband ripple
  /// ([FilterDesign.stopbandAttenuation]).
  chebyshev2(raw.YseDspDesignTopology.YSE_DSP_DESIGN_CHEBYSHEV_2);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspDesignTopology native;
  const DesignTopology(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static DesignTopology fromNative(raw.YseDspDesignTopology native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [FilterDesign] reads its frequencies.
///
/// Values match `YSE::DSP::filterDesign::UNITS`.
enum DesignUnits {
  /// Hz, against [FilterDesign.sampleRate].
  hertz(raw.YseDspDesignUnits.YSE_DSP_DESIGN_HERTZ),

  /// 0 .. 1, where 1 is the Nyquist frequency.
  normalized(raw.YseDspDesignUnits.YSE_DSP_DESIGN_NORMALIZED),

  /// 0 .. pi, where pi is the Nyquist frequency.
  radians(raw.YseDspDesignUnits.YSE_DSP_DESIGN_RADIANS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspDesignUnits native;
  const DesignUnits(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static DesignUnits fromNative(raw.YseDspDesignUnits native) =>
      values.firstWhere((e) => e.native == native);
}

/// What one band of a [FilterBands] editor is.
///
/// [lowpass] .. [allpass] are the [FilterType] designs of the same name;
/// [display] is a band given as five coefficients. Values match
/// `YSE::DSP::filterBands::MODE`.
enum BandMode {
  /// A band given as coefficients ([FilterBands.setCoefficients]).
  display(raw.YseDspBandMode.YSE_DSP_BAND_DISPLAY),
  lowpass(raw.YseDspBandMode.YSE_DSP_BAND_LOWPASS),
  highpass(raw.YseDspBandMode.YSE_DSP_BAND_HIGHPASS),
  bandpass(raw.YseDspBandMode.YSE_DSP_BAND_BANDPASS),
  bandstop(raw.YseDspBandMode.YSE_DSP_BAND_BANDSTOP),

  /// A peak or notch: boost or cut around the frequency.
  peakNotch(raw.YseDspBandMode.YSE_DSP_BAND_PEAKNOTCH),
  lowShelf(raw.YseDspBandMode.YSE_DSP_BAND_LOWSHELF),
  highShelf(raw.YseDspBandMode.YSE_DSP_BAND_HIGHSHELF),
  resonant(raw.YseDspBandMode.YSE_DSP_BAND_RESONANT),
  allpass(raw.YseDspBandMode.YSE_DSP_BAND_ALLPASS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspBandMode native;
  const BandMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static BandMode fromNative(raw.YseDspBandMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// The segment an [Adsr] envelope is in ([Adsr.stage]).
///
/// Values match `YSE::DSP::adsr::STAGE`.
enum AdsrStage {
  /// At rest, output 0.
  idle(raw.YseDspAdsrStage.YSE_DSP_ADSR_IDLE),
  attack(raw.YseDspAdsrStage.YSE_DSP_ADSR_ATTACK),
  decay(raw.YseDspAdsrStage.YSE_DSP_ADSR_DECAY),
  sustain(raw.YseDspAdsrStage.YSE_DSP_ADSR_SUSTAIN),
  release(raw.YseDspAdsrStage.YSE_DSP_ADSR_RELEASE),

  /// The ramp down to 0 before a restart.
  retrigger(raw.YseDspAdsrStage.YSE_DSP_ADSR_RETRIGGER);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspAdsrStage native;
  const AdsrStage(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static AdsrStage fromNative(raw.YseDspAdsrStage native) =>
      values.firstWhere((e) => e.native == native);
}

/// The curve formula of a [CurveSegments] segment ([CurveSegments.shape]).
///
/// Values match `YSE::DSP::curveSegments::SHAPE`.
enum CurveShape {
  /// `f^((1 + c) / (1 - c))` for a curve `c`, the `.function` curve.
  power(raw.YseDspCurveShape.YSE_DSP_CURVE_POWER),

  /// A true exponential.
  exponential(raw.YseDspCurveShape.YSE_DSP_CURVE_EXPONENTIAL);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspCurveShape native;
  const CurveShape(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static CurveShape fromNative(raw.YseDspCurveShape native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [Zigzag] does at the end of its range ([Zigzag.loopMode]).
///
/// Values match `YSE::DSP::zigzag::LOOP`.
enum ZigzagLoop {
  /// Stop.
  off(raw.YseDspZigzagLoop.YSE_DSP_ZIGZAG_LOOP_OFF),

  /// Start again from the other end.
  on(raw.YseDspZigzagLoop.YSE_DSP_ZIGZAG_LOOP_ON),

  /// Turn round.
  pendulum(raw.YseDspZigzagLoop.YSE_DSP_ZIGZAG_LOOP_PENDULUM);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspZigzagLoop native;
  const ZigzagLoop(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static ZigzagLoop fromNative(raw.YseDspZigzagLoop native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [Zigzag.bang] and a [Zigzag] input signal do ([Zigzag.mode]).
///
/// Values match `YSE::DSP::zigzag::MODE`.
enum ZigzagMode {
  /// A bang jumps to the start; the input is an index.
  start(raw.YseDspZigzagMode.YSE_DSP_ZIGZAG_START),

  /// A bang jumps to the start; a falling input is a bang.
  trigger(raw.YseDspZigzagMode.YSE_DSP_ZIGZAG_TRIGGER),

  /// A bang steps to the next point; a falling input is a bang.
  step(raw.YseDspZigzagMode.YSE_DSP_ZIGZAG_STEP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspZigzagMode native;
  const ZigzagMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static ZigzagMode fromNative(raw.YseDspZigzagMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a [TriggeredRamp] reads its duration ([TriggeredRamp.mode]).
///
/// Values match `YSE::DSP::triggeredRamp::durationMode`.
enum RampDurationMode {
  /// At the trigger, fixed for the ramp.
  atStart(raw.YseDspRampDurationMode.YSE_DSP_RAMP_DURATION_AT_START),

  /// At every sample, rescaling what is left.
  continuous(raw.YseDspRampDurationMode.YSE_DSP_RAMP_DURATION_CONTINUOUS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRampDurationMode native;
  const RampDurationMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RampDurationMode fromNative(raw.YseDspRampDurationMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a [PhasorRate] ramp is brought back in phase ([PhasorRate.sync]).
///
/// Values match `YSE::DSP::phasorRate::syncMode`.
enum RateSync {
  /// At every input wrap.
  cycle(raw.YseDspRateSync.YSE_DSP_RATE_SYNC_CYCLE),

  /// Whenever the multiplier changes.
  lock(raw.YseDspRateSync.YSE_DSP_RATE_SYNC_LOCK),

  /// Never.
  off(raw.YseDspRateSync.YSE_DSP_RATE_SYNC_OFF);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRateSync native;
  const RateSync(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RateSync fromNative(raw.YseDspRateSync native) =>
      values.firstWhere((e) => e.native == native);
}

/// The index a [PhasorSubdiv] reports for a sub-ramp that does not play
/// ([PhasorSubdiv.silentMode]).
///
/// Values match `YSE::DSP::phasorSubdiv::silent`.
enum SubdivSilent {
  /// The index of the last step that played.
  hold(raw.YseDspSubdivSilent.YSE_DSP_SUBDIV_SILENT_HOLD),

  /// -1.
  minusOne(raw.YseDspSubdivSilent.YSE_DSP_SUBDIV_SILENT_MINUS_ONE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSubdivSilent native;
  const SubdivSilent(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SubdivSilent fromNative(raw.YseDspSubdivSilent native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a new [PhasorSubdiv] subdivision or duration pattern lands
/// ([PhasorSubdiv.syncUpdate]).
///
/// Values match `YSE::DSP::phasorSubdiv::update`.
enum SubdivUpdate {
  /// On the next sample.
  now(raw.YseDspSubdivUpdate.YSE_DSP_SUBDIV_UPDATE_NOW),

  /// When the next output step starts.
  output(raw.YseDspSubdivUpdate.YSE_DSP_SUBDIV_UPDATE_OUTPUT),

  /// When the input next wraps.
  input(raw.YseDspSubdivUpdate.YSE_DSP_SUBDIV_UPDATE_INPUT);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSubdivUpdate native;
  const SubdivUpdate(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SubdivUpdate fromNative(raw.YseDspSubdivUpdate native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [PhasorWhat] matches a ramp against its phase values
/// ([PhasorWhat.setTriggerMode]).
///
/// Values match `YSE::DSP::phasorWhat::TRIGGER_MODE`.
enum PhasorWhatMode {
  /// The previous sample at or below the value, the current one above it.
  ascending(raw.YseDspPhasorWhatMode.YSE_DSP_PHASOR_WHAT_ASCENDING),

  /// The previous sample at or above the value, the current one below it.
  descending(raw.YseDspPhasorWhatMode.YSE_DSP_PHASOR_WHAT_DESCENDING),

  /// Either way, so a rising and a falling ramp trigger alike.
  both(raw.YseDspPhasorWhatMode.YSE_DSP_PHASOR_WHAT_BOTH),

  /// Every sample exactly equal to the value: for stepped inputs rather
  /// than ramps.
  equals(raw.YseDspPhasorWhatMode.YSE_DSP_PHASOR_WHAT_EQUALS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspPhasorWhatMode native;
  const PhasorWhatMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static PhasorWhatMode fromNative(raw.YseDspPhasorWhatMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// Which jumps of the input a [StepCounter] counts
/// ([StepCounter.setDirection]).
///
/// Values match `YSE::DSP::stepCounter::DIRECTION`.
enum StepCounterDirection {
  /// Rises and falls.
  both(raw.YseDspStepCounterDirection.YSE_DSP_STEP_COUNTER_BOTH),

  /// Rises only.
  up(raw.YseDspStepCounterDirection.YSE_DSP_STEP_COUNTER_UP),

  /// Falls only.
  down(raw.YseDspStepCounterDirection.YSE_DSP_STEP_COUNTER_DOWN);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStepCounterDirection native;
  const StepCounterDirection(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StepCounterDirection fromNative(
    raw.YseDspStepCounterDirection native,
  ) => values.firstWhere((e) => e.native == native);
}

/// When a new [StepCounter] count sequence takes effect
/// ([StepCounter.setSyncUpdate]).
///
/// Values match `YSE::DSP::stepCounter::SYNC`.
enum StepCounterSync {
  /// At once.
  immediate(raw.YseDspStepCounterSync.YSE_DSP_STEP_COUNTER_IMMEDIATE),

  /// At the end of the step playing.
  afterStep(raw.YseDspStepCounterSync.YSE_DSP_STEP_COUNTER_AFTER_STEP),

  /// At the end of the last step.
  afterSequence(raw.YseDspStepCounterSync.YSE_DSP_STEP_COUNTER_AFTER_SEQUENCE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStepCounterSync native;
  const StepCounterSync(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StepCounterSync fromNative(raw.YseDspStepCounterSync native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a new [StepFunction] breakpoint pattern takes effect
/// ([StepFunction.setSyncUpdate]).
///
/// Values match `YSE::DSP::stepFunction::SYNC`.
enum StepFunctionSync {
  /// On the next sample.
  immediate(raw.YseDspStepFunctionSync.YSE_DSP_STEP_FUNCTION_IMMEDIATE),

  /// When the input next wraps.
  inputReset(raw.YseDspStepFunctionSync.YSE_DSP_STEP_FUNCTION_INPUT_RESET),

  /// When the sequence completes.
  sequenceEnd(raw.YseDspStepFunctionSync.YSE_DSP_STEP_FUNCTION_SEQUENCE_END);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStepFunctionSync native;
  const StepFunctionSync(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StepFunctionSync fromNative(raw.YseDspStepFunctionSync native) =>
      values.firstWhere((e) => e.native == native);
}

/// How the read position of a [SampleHoldMemory] or [SignalStash] moves on
/// an advance.
///
/// Values match `YSE::DSP::sampleHoldMemory::DIRECTION` and
/// `YSE::DSP::signalStash::DIRECTION`.
enum MemoryDirection {
  /// One place on.
  forward(raw.YseDspMemoryDirection.YSE_DSP_MEMORY_FORWARD),

  /// One place back.
  reverse(raw.YseDspMemoryDirection.YSE_DSP_MEMORY_REVERSE),

  /// Any place, with replacement.
  random(raw.YseDspMemoryDirection.YSE_DSP_MEMORY_RANDOM),

  /// Each place once per round, in random order.
  urn(raw.YseDspMemoryDirection.YSE_DSP_MEMORY_URN);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspMemoryDirection native;
  const MemoryDirection(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static MemoryDirection fromNative(raw.YseDspMemoryDirection native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [SampleHoldMemory] reads its advance trigger
/// ([SampleHoldMemory.setMode]).
///
/// Values match `YSE::DSP::sampleHoldMemory::MODE`.
enum SashMode {
  /// A rise past the level advances.
  level(raw.YseDspSashMode.YSE_DSP_SASH_LEVEL),

  /// The trigger is the read position. (`INDEX` in C++; `index` is taken by
  /// every Dart enum.)
  indexed(raw.YseDspSashMode.YSE_DSP_SASH_INDEX),

  /// The trigger is a phase across the memory.
  subdivision(raw.YseDspSashMode.YSE_DSP_SASH_SUBDIVISION);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSashMode native;
  const SashMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SashMode fromNative(raw.YseDspSashMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a [SignalStash] trigger fires.
///
/// Values match `YSE::DSP::signalStash::TRIGGER_MODE`.
enum StashTrigger {
  /// From at or below the level to above it.
  ascending(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_ASCENDING),

  /// From at or above the level to below it.
  descending(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_DESCENDING),

  /// [ascending] or [descending].
  both(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_BOTH),

  /// Every sample equal to the level.
  equals(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_EQUALS),

  /// From 0 to any other value; the level is ignored.
  zeroToNonzero(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_ZERO_TO_NONZERO),

  /// From any other value to 0; the level is ignored.
  nonzeroToZero(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_NONZERO_TO_ZERO),

  /// Passing the level as a 0 .. 1 phase in either direction, so level 0
  /// fires at each reset of a phasor of either sign.
  phase(raw.YseDspStashTrigger.YSE_DSP_STASH_TRIGGER_PHASE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStashTrigger native;
  const StashTrigger(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StashTrigger fromNative(raw.YseDspStashTrigger native) =>
      values.firstWhere((e) => e.native == native);
}

/// Where a [SignalStash] recording goes, or what its output reads.
///
/// Values match `YSE::DSP::signalStash::MODE`.
enum StashMode {
  /// The write or read position.
  next(raw.YseDspStashMode.YSE_DSP_STASH_NEXT),

  /// The place an index names. (`INDEX` in C++; `index` is taken by every
  /// Dart enum.)
  indexed(raw.YseDspStashMode.YSE_DSP_STASH_INDEX),

  /// An index as a 0 .. 1 share of the size.
  normalized(raw.YseDspStashMode.YSE_DSP_STASH_NORMALIZED);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStashMode native;
  const StashMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StashMode fromNative(raw.YseDspStashMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [SignalStash] reads an index outside its memory
/// ([SignalStash.setRange]).
///
/// Values match `YSE::DSP::signalStash::RANGE`.
enum StashRange {
  /// Reads 0; a write is dropped.
  zero(raw.YseDspStashRange.YSE_DSP_STASH_RANGE_ZERO),

  /// Reads the first or the last place.
  extend(raw.YseDspStashRange.YSE_DSP_STASH_RANGE_EXTEND),

  /// Wraps into the size: with size 128, 130 is place 2.
  wrap(raw.YseDspStashRange.YSE_DSP_STASH_RANGE_WRAP),

  /// Changes nothing: the output keeps its value and a write is dropped.
  keep(raw.YseDspStashRange.YSE_DSP_STASH_RANGE_KEEP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStashRange native;
  const StashRange(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StashRange fromNative(raw.YseDspStashRange native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [SignalStash] reads an index between places
/// ([SignalStash.setInterpolation]).
///
/// Values match `YSE::DSP::signalStash::INTERPOLATION`.
enum StashInterpolation {
  /// Rounds down.
  truncate(raw.YseDspStashInterpolation.YSE_DSP_STASH_TRUNCATE),

  /// Mixes the place below and the one above (playback only; a write
  /// rounds down).
  linear(raw.YseDspStashInterpolation.YSE_DSP_STASH_LINEAR),

  /// Rounds to the nearest place.
  round(raw.YseDspStashInterpolation.YSE_DSP_STASH_ROUND);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStashInterpolation native;
  const StashInterpolation(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StashInterpolation fromNative(raw.YseDspStashInterpolation native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [Snowfall] particle's dimension does at a boundary
/// ([Snowfall.setBoundaryMode]).
///
/// Values match `YSE::DSP::snowfall::BOUNDARY_MODE`.
enum SnowfallBoundary {
  /// Reflect.
  bounce(raw.YseDspSnowfallBoundary.YSE_DSP_SNOWFALL_BOUNCE),

  /// End the particle.
  end(raw.YseDspSnowfallBoundary.YSE_DSP_SNOWFALL_END),

  /// Continue from the other boundary.
  wrap(raw.YseDspSnowfallBoundary.YSE_DSP_SNOWFALL_WRAP),

  /// Stay at the boundary.
  clip(raw.YseDspSnowfallBoundary.YSE_DSP_SNOWFALL_CLIP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSnowfallBoundary native;
  const SnowfallBoundary(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SnowfallBoundary fromNative(raw.YseDspSnowfallBoundary native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [Snowfall] outputs once its particle ends
/// ([Snowfall.setEndMode]).
///
/// Values match `YSE::DSP::snowfall::END_MODE`.
enum SnowfallEnd {
  /// The end value ([Snowfall.setEndValue]).
  endValue(raw.YseDspSnowfallEnd.YSE_DSP_SNOWFALL_END_VALUE),

  /// Hold the last output.
  currentValue(raw.YseDspSnowfallEnd.YSE_DSP_SNOWFALL_CURRENT_VALUE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSnowfallEnd native;
  const SnowfallEnd(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SnowfallEnd fromNative(raw.YseDspSnowfallEnd native) =>
      values.firstWhere((e) => e.native == native);
}

/// Where a [Snowfall] particle starts ([Snowfall.setStartMode]).
///
/// Values match `YSE::DSP::snowfall::START_MODE`.
enum SnowfallStart {
  /// Around the initial value.
  initial(raw.YseDspSnowfallStart.YSE_DSP_SNOWFALL_START_INITIAL),

  /// Where the last particle left.
  current(raw.YseDspSnowfallStart.YSE_DSP_SNOWFALL_START_CURRENT);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSnowfallStart native;
  const SnowfallStart(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SnowfallStart fromNative(raw.YseDspSnowfallStart native) =>
      values.firstWhere((e) => e.native == native);
}

/// The operation of a [Bitwise] processor.
///
/// Values match `YSE::DSP::bitwise::OP`.
enum BitwiseOp {
  /// 1 where both operands have a 1 (the default).
  and(raw.YseDspBitwiseOp.YSE_DSP_BITWISE_AND),

  /// 1 where either operand has a 1.
  or(raw.YseDspBitwiseOp.YSE_DSP_BITWISE_OR),

  /// 1 where exactly one operand has a 1.
  xor(raw.YseDspBitwiseOp.YSE_DSP_BITWISE_XOR);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspBitwiseOp native;
  const BitwiseOp(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static BitwiseOp fromNative(raw.YseDspBitwiseOp native) =>
      values.firstWhere((e) => e.native == native);
}

/// How the bit operators ([Bitwise], [Bitnot], [Bitshift]) read their
/// operands: as the bit pattern of the float (1.0 is `0x3F800000`) or as
/// the 32-bit integer it converts to (toward zero, saturating, NaN as 0).
///
/// Values match `YSE::DSP::BIT_MODE`.
enum BitMode {
  /// Both operands as their float bit pattern (the default).
  bits(raw.YseDspBitMode.YSE_DSP_BIT_RAW),

  /// Both operands converted to 32-bit integers.
  integer(raw.YseDspBitMode.YSE_DSP_BIT_INTEGER),

  /// The left operand as its bit pattern, the right one an integer.
  bitsInteger(raw.YseDspBitMode.YSE_DSP_BIT_RAW_INTEGER),

  /// The left operand an integer, the right one as its bit pattern.
  integerBits(raw.YseDspBitMode.YSE_DSP_BIT_INTEGER_RAW);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspBitMode native;
  const BitMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static BitMode fromNative(raw.YseDspBitMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// The test of a [Compare] processor: 1 where `input OP right` holds.
///
/// Values match `YSE::DSP::compare::OP`.
enum CompareOp {
  /// `input == right` (the default).
  equal(raw.YseDspCompareOp.YSE_DSP_COMPARE_EQUAL),

  /// `input != right`.
  notEqual(raw.YseDspCompareOp.YSE_DSP_COMPARE_NOT_EQUAL),

  /// `input > right`.
  greater(raw.YseDspCompareOp.YSE_DSP_COMPARE_GREATER),

  /// `input >= right`.
  greaterEqual(raw.YseDspCompareOp.YSE_DSP_COMPARE_GREATER_EQUAL),

  /// `input < right`.
  less(raw.YseDspCompareOp.YSE_DSP_COMPARE_LESS),

  /// `input <= right`.
  lessEqual(raw.YseDspCompareOp.YSE_DSP_COMPARE_LESS_EQUAL);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspCompareOp native;
  const CompareOp(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static CompareOp fromNative(raw.YseDspCompareOp native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [Fold] processor does with a sample outside its range.
///
/// Values match `YSE::DSP::fold::MODE`.
enum FoldMode {
  /// Reflected back from the limits (the default).
  fold(raw.YseDspFoldMode.YSE_DSP_FOLD_MODE_FOLD),

  /// Carried around to the other side.
  wrap(raw.YseDspFoldMode.YSE_DSP_FOLD_MODE_WRAP),

  /// Pinned to the nearest limit.
  clip(raw.YseDspFoldMode.YSE_DSP_FOLD_MODE_CLIP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspFoldMode native;
  const FoldMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static FoldMode fromNative(raw.YseDspFoldMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// The mapping formula of a [Scale] processor.
///
/// Values match `YSE::DSP::scale::MODE`.
enum ScaleMode {
  /// A power curve on the normalized input (the default).
  modern(raw.YseDspScaleMode.YSE_DSP_SCALE_MODERN),

  /// The legacy "linedrive" formula.
  classic(raw.YseDspScaleMode.YSE_DSP_SCALE_CLASSIC),

  /// [modern], inverted for a downward output range.
  modernInverse(raw.YseDspScaleMode.YSE_DSP_SCALE_MODERN_INVERSE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspScaleMode native;
  const ScaleMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static ScaleMode fromNative(raw.YseDspScaleMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// The function of a [Trig] processor, in radians.
///
/// Values match `YSE::DSP::trig::FN`.
enum TrigFunction {
  /// Cosine (the default).
  cos(raw.YseDspTrigFunction.YSE_DSP_TRIG_COS),

  /// Sine.
  sin(raw.YseDspTrigFunction.YSE_DSP_TRIG_SIN),

  /// Tangent.
  tan(raw.YseDspTrigFunction.YSE_DSP_TRIG_TAN),

  /// Arc-cosine, the input clamped to -1 .. 1.
  acos(raw.YseDspTrigFunction.YSE_DSP_TRIG_ACOS),

  /// Arc-sine, the input clamped to -1 .. 1.
  asin(raw.YseDspTrigFunction.YSE_DSP_TRIG_ASIN),

  /// Arc-tangent.
  atan(raw.YseDspTrigFunction.YSE_DSP_TRIG_ATAN),

  /// Hyperbolic cosine, the input clamped to -88 .. 88.
  cosh(raw.YseDspTrigFunction.YSE_DSP_TRIG_COSH),

  /// Hyperbolic sine, the input clamped to -88 .. 88.
  sinh(raw.YseDspTrigFunction.YSE_DSP_TRIG_SINH),

  /// Hyperbolic tangent.
  tanh(raw.YseDspTrigFunction.YSE_DSP_TRIG_TANH),

  /// Hyperbolic arc-cosine, the input clamped to 1 and above.
  acosh(raw.YseDspTrigFunction.YSE_DSP_TRIG_ACOSH),

  /// Hyperbolic arc-sine.
  asinh(raw.YseDspTrigFunction.YSE_DSP_TRIG_ASINH),

  /// Hyperbolic arc-tangent, the input clamped inside -1 .. 1.
  atanh(raw.YseDspTrigFunction.YSE_DSP_TRIG_ATANH);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspTrigFunction native;
  const TrigFunction(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static TrigFunction fromNative(raw.YseDspTrigFunction native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [MovingAverage] averages.
///
/// Values match `YSE::DSP::movingAverage::MODE`.
enum AverageMode {
  /// The samples themselves (the default).
  bipolar(raw.YseDspAverageMode.YSE_DSP_AVERAGE_BIPOLAR),

  /// Their absolute values.
  absolute(raw.YseDspAverageMode.YSE_DSP_AVERAGE_ABSOLUTE),

  /// The root mean square.
  rms(raw.YseDspAverageMode.YSE_DSP_AVERAGE_RMS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspAverageMode native;
  const AverageMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static AverageMode fromNative(raw.YseDspAverageMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// Which samples a full [SampleCapture] keeps.
///
/// Values match `YSE::DSP::sampleCapture::MODE`.
enum CaptureMode {
  /// The most recent ones (the default).
  last(raw.YseDspCaptureMode.YSE_DSP_CAPTURE_LAST),

  /// The first ones, until cleared.
  first(raw.YseDspCaptureMode.YSE_DSP_CAPTURE_FIRST);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspCaptureMode native;
  const CaptureMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static CaptureMode fromNative(raw.YseDspCaptureMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [LevelMeter] measures over a window.
///
/// Values match `YSE::DSP::levelMeter::DETECTOR`.
enum LevelDetector {
  /// The largest absolute sample (the default).
  peak(raw.YseDspLevelDetector.YSE_DSP_LEVEL_PEAK),

  /// The root mean square of the window.
  rms(raw.YseDspLevelDetector.YSE_DSP_LEVEL_RMS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspLevelDetector native;
  const LevelDetector(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static LevelDetector fromNative(raw.YseDspLevelDetector native) =>
      values.firstWhere((e) => e.native == native);
}

/// The standard meters a [LevelMeter] can imitate
/// ([LevelMeter.setBallistics]): an attack, a release and an offset each.
///
/// Values match `YSE::DSP::levelMeter::BALLISTICS`.
enum LevelBallistics {
  /// No ballistics, no offset.
  fast(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_FAST),

  /// A VU meter: 330 ms, 330 ms, -20 dB.
  vu(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_VU),

  /// A DIN 45406 PPM: 10 ms, 1500 ms, -14 dB.
  din(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_DIN),

  /// A BBC PPM: 10 ms, 3000 ms, -14 dB.
  bbc(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_BBC),

  /// A Nordic PPM: 5 ms, 2000 ms, -14 dB.
  nordic(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_NORDIC),

  /// An EBU digital meter: 0 ms, 1500 ms, -14 dB.
  ebu(raw.YseDspLevelBallistics.YSE_DSP_BALLISTICS_EBU);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspLevelBallistics native;
  const LevelBallistics(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static LevelBallistics fromNative(raw.YseDspLevelBallistics native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a [ScopeCapture] starts a trace.
///
/// Values match `YSE::DSP::scopeCapture::TRIGGER`.
enum ScopeTrigger {
  /// At once (the default).
  none(raw.YseDspScopeTrigger.YSE_DSP_SCOPE_TRIGGER_NONE),

  /// On a rise through the level.
  up(raw.YseDspScopeTrigger.YSE_DSP_SCOPE_TRIGGER_UP),

  /// On a fall through the level.
  down(raw.YseDspScopeTrigger.YSE_DSP_SCOPE_TRIGGER_DOWN);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspScopeTrigger native;
  const ScopeTrigger(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static ScopeTrigger fromNative(raw.YseDspScopeTrigger native) =>
      values.firstWhere((e) => e.native == native);
}

/// The algorithm of a [PitchShifter], a [Retune], or the pitch shifter of a
/// [FileStreamPlayer] or a [FilePlaylist].
///
/// Values match `YSE::DSP::pitchShifter::QUALITY`.
enum PitchQuality {
  /// Granular, 1024-sample grains: the least latency (the default).
  basic(raw.YseDspPitchQuality.YSE_DSP_PITCH_BASIC),

  /// Granular, 2048-sample grains.
  good(raw.YseDspPitchQuality.YSE_DSP_PITCH_GOOD),

  /// Phase vocoder, 2048-sample frames at an overlap of 4.
  better(raw.YseDspPitchQuality.YSE_DSP_PITCH_BETTER),

  /// Phase vocoder, 4096-sample frames at an overlap of 8.
  best(raw.YseDspPitchQuality.YSE_DSP_PITCH_BEST);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspPitchQuality native;
  const PitchQuality(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static PitchQuality fromNative(raw.YseDspPitchQuality native) =>
      values.firstWhere((e) => e.native == native);
}

/// How the gain of a [Limiter] recovers after a peak.
///
/// Values match `YSE::DSP::lookaheadLimiter::MODE`.
enum LimiterMode {
  /// A straight line from gain 0 to 1 in the release time.
  linear(raw.YseDspLimiterMode.YSE_DSP_LIMITER_LINEAR),

  /// A one-pole curve, the release time its time constant (the default).
  exponential(raw.YseDspLimiterMode.YSE_DSP_LIMITER_EXPONENTIAL);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspLimiterMode native;
  const LimiterMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static LimiterMode fromNative(raw.YseDspLimiterMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a new connection of a [MixMatrix] disconnects.
///
/// Values match `YSE::DSP::mixMatrix`'s `EXCLUSIVE_*` constants.
enum MixExclusive {
  /// No connection limits another (the default).
  off(raw.YseDspMixExclusive.YSE_DSP_MIX_EXCLUSIVE_OFF),

  /// An input reaches one output at a time.
  inputs(raw.YseDspMixExclusive.YSE_DSP_MIX_EXCLUSIVE_INPUTS),

  /// An output hears one input at a time.
  outputs(raw.YseDspMixExclusive.YSE_DSP_MIX_EXCLUSIVE_OUTPUTS),

  /// An input reaches one output and an output hears one input at a time.
  both(raw.YseDspMixExclusive.YSE_DSP_MIX_EXCLUSIVE_BOTH);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspMixExclusive native;
  const MixExclusive(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static MixExclusive fromNative(raw.YseDspMixExclusive native) =>
      values.firstWhere((e) => e.native == native);
}

/// The window [SampleBuffer.applyWindow] multiplies a buffer by.
///
/// Values match `YSE::DSP::SAMPLE_WINDOW` (see
/// `dsp/sampling/sampleBuffer.hpp`).
enum SampleWindow {
  triangle(raw.YseDspSampleWindow.YSE_DSP_WINDOW_TRIANGLE),

  hamming(raw.YseDspSampleWindow.YSE_DSP_WINDOW_HAMMING),

  hanning(raw.YseDspSampleWindow.YSE_DSP_WINDOW_HANNING),

  blackman(raw.YseDspSampleWindow.YSE_DSP_WINDOW_BLACKMAN),

  welch(raw.YseDspSampleWindow.YSE_DSP_WINDOW_WELCH),

  /// Shaped by the `beta` of [SampleBuffer.applyWindow].
  kaiser(raw.YseDspSampleWindow.YSE_DSP_WINDOW_KAISER);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSampleWindow native;
  const SampleWindow(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SampleWindow fromNative(raw.YseDspSampleWindow native) =>
      values.firstWhere((e) => e.native == native);
}

/// The file format [SampleBuffer.write] saves a buffer as.
///
/// Values match `YSE::DSP::SAMPLE_FILE`.
enum SampleFile {
  /// From the extension: `.aif` / `.aiff` is AIFF, `.flac` FLAC, anything else WAV.
  auto(raw.YseDspSampleFile.YSE_DSP_SAMPLE_FILE_AUTO),

  /// WAV, 32-bit float.
  wav(raw.YseDspSampleFile.YSE_DSP_SAMPLE_FILE_WAV),

  /// AIFF, 32-bit float.
  aiff(raw.YseDspSampleFile.YSE_DSP_SAMPLE_FILE_AIFF),

  /// FLAC, 24-bit integer.
  flac(raw.YseDspSampleFile.YSE_DSP_SAMPLE_FILE_FLAC);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspSampleFile native;
  const SampleFile(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static SampleFile fromNative(raw.YseDspSampleFile native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [GroovePlayer] does at its loop points.
///
/// Values match `YSE::DSP::GROOVE_LOOP` (see
/// `dsp/sampling/groovePlayer.hpp`).
enum GrooveLoop {
  /// Play through them, to an end of the buffer (the default).
  off(raw.YseDspGrooveLoop.YSE_DSP_GROOVE_LOOP_OFF),

  /// Jump back to the other loop point.
  on(raw.YseDspGrooveLoop.YSE_DSP_GROOVE_LOOP_ON),

  /// Turn round: back and forth.
  pendulum(raw.YseDspGrooveLoop.YSE_DSP_GROOVE_LOOP_PENDULUM);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspGrooveLoop native;
  const GrooveLoop(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static GrooveLoop fromNative(raw.YseDspGrooveLoop native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [TableLookup] reads between two entries.
///
/// Values match `YSE::DSP::tableLookup::interpolation`.
enum TableInterp {
  /// The entry at or below the index (the default).
  none(raw.YseDspTableInterp.YSE_DSP_TABLE_INTERP_NONE),

  /// A straight line between the two around it.
  linear(raw.YseDspTableInterp.YSE_DSP_TABLE_INTERP_LINEAR),

  /// The nearest entry.
  round(raw.YseDspTableInterp.YSE_DSP_TABLE_INTERP_ROUND);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspTableInterp native;
  const TableInterp(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static TableInterp fromNative(raw.YseDspTableInterp native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [TableLookup] reads outside its table.
///
/// Values match `YSE::DSP::tableLookup::outOfRange`.
enum TableExtend {
  /// 0 (the default).
  zero(raw.YseDspTableExtend.YSE_DSP_TABLE_ZERO),

  /// The first or the last entry.
  extend(raw.YseDspTableExtend.YSE_DSP_TABLE_EXTEND),

  /// The entry a repeating table reaches.
  wrap(raw.YseDspTableExtend.YSE_DSP_TABLE_WRAP),

  /// The output as it was.
  hold(raw.YseDspTableExtend.YSE_DSP_TABLE_HOLD);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspTableExtend native;
  const TableExtend(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static TableExtend fromNative(raw.YseDspTableExtend native) =>
      values.firstWhere((e) => e.native == native);
}

/// What the input of a [TableLookup] is.
///
/// Values match `YSE::DSP::tableLookup::inputMode`.
enum TableMode {
  /// The input is the index (the default).
  lookup(raw.YseDspTableMode.YSE_DSP_TABLE_LOOKUP),

  /// A trigger steps to the next entry.
  increment(raw.YseDspTableMode.YSE_DSP_TABLE_INCREMENT),

  /// A trigger draws an entry at random, in proportion to its value.
  random(raw.YseDspTableMode.YSE_DSP_TABLE_RANDOM);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspTableMode native;
  const TableMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static TableMode fromNative(raw.YseDspTableMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [TableLookup] counts as a trigger in [TableMode.increment] and
/// [TableMode.random].
///
/// Values match `YSE::DSP::tableLookup::triggerMode`.
enum TableTrigger {
  /// A change from 0 to anything else (the default).
  rising(raw.YseDspTableTrigger.YSE_DSP_TABLE_TRIGGER_RISING),

  /// Any change.
  change(raw.YseDspTableTrigger.YSE_DSP_TABLE_TRIGGER_CHANGE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspTableTrigger native;
  const TableTrigger(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static TableTrigger fromNative(raw.YseDspTableTrigger native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [WaveReader] reads between two samples.
///
/// Values match `YSE::DSP::waveReader::interpolation`.
enum WaveInterp {
  none(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_NONE),

  /// The default.
  linear(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_LINEAR),

  /// Reads as [linear].
  linearLow(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_LINEAR_LOW),

  cosine(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_COSINE),

  cubic(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_CUBIC),

  spline(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_SPLINE),

  /// Shaped by [WaveReader.bias] and [WaveReader.tension].
  hermite(raw.YseDspWaveInterp.YSE_DSP_WAVE_INTERP_HERMITE);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveInterp native;
  const WaveInterp(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveInterp fromNative(raw.YseDspWaveInterp native) =>
      values.firstWhere((e) => e.native == native);
}

/// The analysis frame and overlap of a [TimeStretch].
///
/// Values match `YSE::DSP::timeStretch::QUALITY`.
enum StretchQuality {
  /// 1024-sample frames, overlap 4.
  basic(raw.YseDspStretchQuality.YSE_DSP_STRETCH_BASIC),

  /// 2048-sample frames, overlap 4.
  good(raw.YseDspStretchQuality.YSE_DSP_STRETCH_GOOD),

  /// 2048-sample frames, overlap 8 (the default).
  better(raw.YseDspStretchQuality.YSE_DSP_STRETCH_BETTER),

  /// 4096-sample frames, overlap 8.
  best(raw.YseDspStretchQuality.YSE_DSP_STRETCH_BEST);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStretchQuality native;
  const StretchQuality(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StretchQuality fromNative(raw.YseDspStretchQuality native) =>
      values.firstWhere((e) => e.native == native);
}

/// The material a [TimeStretch] is tuned for: its frame size relative to
/// the [StretchQuality] and how it treats transients.
///
/// Values match `YSE::DSP::timeStretch::MODE`.
enum StretchMode {
  /// The quality's frame, no transient handling (the default).
  basic(raw.YseDspStretchMode.YSE_DSP_STRETCH_MODE_BASIC),

  /// Half frames, for one voice.
  monophonic(raw.YseDspStretchMode.YSE_DSP_STRETCH_MONOPHONIC),

  /// Half frames, transients kept, sensitive.
  rhythmic(raw.YseDspStretchMode.YSE_DSP_STRETCH_RHYTHMIC),

  /// The quality's frame, transients kept.
  general(raw.YseDspStretchMode.YSE_DSP_STRETCH_GENERAL),

  /// Double frames, transients kept.
  polyphonic(raw.YseDspStretchMode.YSE_DSP_STRETCH_POLYPHONIC),

  /// Double frames, no transient handling.
  pads(raw.YseDspStretchMode.YSE_DSP_STRETCH_PADS),

  /// Four times the frame, for very long stretches.
  extreme(raw.YseDspStretchMode.YSE_DSP_STRETCH_EXTREME),

  /// Half frames at an overlap of 4.
  efficient(raw.YseDspStretchMode.YSE_DSP_STRETCH_EFFICIENT);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStretchMode native;
  const StretchMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StretchMode fromNative(raw.YseDspStretchMode native) =>
      values.firstWhere((e) => e.native == native);
}

/// Why [TimeStretch.setMarkers] refused a marker list.
///
/// Values match `YSE::DSP::timeStretch::MARKER_ERROR`.
enum StretchMarkerError {
  /// Accepted.
  ok(raw.YseDspStretchMarkerError.YSE_DSP_MARKERS_OK),

  /// A time is not a finite number.
  notFinite(raw.YseDspStretchMarkerError.YSE_DSP_MARKER_NOT_FINITE),

  /// A time is below 0.
  negative(raw.YseDspStretchMarkerError.YSE_DSP_MARKER_NEGATIVE),

  /// A source time is not after the one before.
  sourceOrder(raw.YseDspStretchMarkerError.YSE_DSP_MARKER_SOURCE_ORDER),

  /// A destination time is not after the one before.
  destinationOrder(
    raw.YseDspStretchMarkerError.YSE_DSP_MARKER_DESTINATION_ORDER,
  ),

  /// A segment's stretch is out of range.
  stretch(raw.YseDspStretchMarkerError.YSE_DSP_MARKER_STRETCH),

  /// A pitch is below 0 or not finite.
  pitch(raw.YseDspStretchMarkerError.YSE_DSP_MARKER_PITCH);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStretchMarkerError native;
  const StretchMarkerError(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StretchMarkerError fromNative(raw.YseDspStretchMarkerError native) =>
      values.firstWhere((e) => e.native == native);
}

/// When a [WaveformView] gesture reports the selection.
///
/// Values match `YSE::DSP::waveformView::OUTPUT`.
enum WaveformOutput {
  /// Never.
  none(raw.YseDspWaveformOutput.YSE_DSP_WAVEFORM_OUTPUT_NONE),

  /// When the button goes down.
  down(raw.YseDspWaveformOutput.YSE_DSP_WAVEFORM_OUTPUT_DOWN),

  /// When the button comes up.
  up(raw.YseDspWaveformOutput.YSE_DSP_WAVEFORM_OUTPUT_UP),

  /// When the button goes down and when it comes up.
  downup(raw.YseDspWaveformOutput.YSE_DSP_WAVEFORM_OUTPUT_DOWNUP),

  /// Down, every drag and up (the default).
  continuous(raw.YseDspWaveformOutput.YSE_DSP_WAVEFORM_OUTPUT_CONTINUOUS);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveformOutput native;
  const WaveformOutput(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveformOutput fromNative(raw.YseDspWaveformOutput native) =>
      values.firstWhere((e) => e.native == native);
}

/// A mouse state passed to [WaveformView.mouse].
///
/// Values match `YSE::DSP::waveformView::MOUSE`.
enum WaveformMouse {
  /// The button came up.
  up(raw.YseDspWaveformMouse.YSE_DSP_WAVEFORM_UP),

  /// The button went down.
  down(raw.YseDspWaveformMouse.YSE_DSP_WAVEFORM_DOWN),

  /// The mouse moved with the button down.
  drag(raw.YseDspWaveformMouse.YSE_DSP_WAVEFORM_DRAG);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspWaveformMouse native;
  const WaveformMouse(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static WaveformMouse fromNative(raw.YseDspWaveformMouse native) =>
      values.firstWhere((e) => e.native == native);
}

/// A setting a [FilePlaylist] clip may have of its own
/// ([FilePlaylist.setSetting]) rather than follow the playlist's.
///
/// Values match `YSE::DSP::filePlaylist::SETTING`.
enum PlaylistSetting {
  /// Whether the clip loops: 0 or not 0.
  loop(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_LOOP),

  /// The playback speed: 1 normal, below 0 backward.
  speed(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_SPEED),

  /// The pitch shift as a ratio, above 0.
  pitchShift(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_PITCHSHIFT),

  /// The pitch shift in cents, on top of [pitchShift].
  pitchShiftCents(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_PITCHSHIFTCENT),

  /// Whether the speed changes only the tempo: 0 or not 0.
  timeStretch(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_TIMESTRETCH),

  /// The pitch shifter's algorithm, a [PitchQuality] index (0 to 3).
  quality(raw.YseDspPlaylistSetting.YSE_DSP_PLAYLIST_QUALITY);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspPlaylistSetting native;
  const PlaylistSetting(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static PlaylistSetting fromNative(raw.YseDspPlaylistSetting native) =>
      values.firstWhere((e) => e.native == native);
}

/// The kind of file a [FileRecorder] makes ([FileRecorder.open]).
///
/// Values match `YSE::DSP::fileRecorder::FILE_TYPE`.
enum RecorderFileType {
  /// From the path's extension; AIFF for an extension it does not know.
  auto(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_AUTO),
  aiff(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_AIFF),
  wav(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_WAV),

  /// 8, 16 or 24-bit integers; 24-bit for any other sample type.
  flac(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_FLAC),

  /// Ogg Vorbis; it takes no sample type.
  ogg(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_OGG),
  au(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_AU),
  caf(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_CAF),
  w64(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_W64),

  /// Raw samples without a header.
  headerless(raw.YseDspRecorderFileType.YSE_DSP_RECORDER_FILE_RAW);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRecorderFileType native;
  const RecorderFileType(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RecorderFileType fromNative(raw.YseDspRecorderFileType native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [FileRecorder] stores each sample of the next file.
///
/// Values match `YSE::DSP::fileRecorder::SAMPLE_TYPE`.
enum RecorderSampleType {
  int8(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_INT8),

  /// The default.
  int16(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_INT16),
  int24(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_INT24),
  int32(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_INT32),
  float32(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_FLOAT32),
  float64(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_FLOAT64),
  mulaw(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_MULAW),
  alaw(raw.YseDspRecorderSampleType.YSE_DSP_RECORDER_ALAW);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRecorderSampleType native;
  const RecorderSampleType(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RecorderSampleType fromNative(raw.YseDspRecorderSampleType native) =>
      values.firstWhere((e) => e.native == native);
}

/// What a [FileRecorder] adds before it quantizes integer samples.
///
/// Values match `YSE::DSP::fileRecorder::DITHER`.
enum RecorderDither {
  /// Nothing (the default).
  off(raw.YseDspRecorderDither.YSE_DSP_RECORDER_DITHER_OFF),

  /// Triangular noise of one step either way.
  triangular(raw.YseDspRecorderDither.YSE_DSP_RECORDER_DITHER_TRIANGULAR),

  /// Triangular noise with first-order error feedback.
  noiseShaped(raw.YseDspRecorderDither.YSE_DSP_RECORDER_DITHER_NOISE_SHAPED);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRecorderDither native;
  const RecorderDither(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RecorderDither fromNative(raw.YseDspRecorderDither native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [FileRecorder] quantizes integer samples.
///
/// Values match `YSE::DSP::fileRecorder::QUANTIZE`.
enum RecorderQuantize {
  /// To the nearest step (the default).
  round(raw.YseDspRecorderQuantize.YSE_DSP_RECORDER_ROUND),

  /// To the step below.
  floor(raw.YseDspRecorderQuantize.YSE_DSP_RECORDER_FLOOR);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspRecorderQuantize native;
  const RecorderQuantize(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static RecorderQuantize fromNative(raw.YseDspRecorderQuantize native) =>
      values.firstWhere((e) => e.native == native);
}

/// The window a short-time Fourier transform ([Stft], [StftAnalysis],
/// [StftSynthesis]) weights its frames with.
///
/// Values match `YSE::DSP::stftWindow::TYPE`.
enum StftWindow {
  /// 1 everywhere: no window.
  square(raw.YseDspStftWindow.YSE_DSP_STFT_SQUARE),
  triangle(raw.YseDspStftWindow.YSE_DSP_STFT_TRIANGLE),

  /// The default.
  hanning(raw.YseDspStftWindow.YSE_DSP_STFT_HANNING),
  hamming(raw.YseDspStftWindow.YSE_DSP_STFT_HAMMING),
  blackman(raw.YseDspStftWindow.YSE_DSP_STFT_BLACKMAN);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspStftWindow native;
  const StftWindow(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static StftWindow fromNative(raw.YseDspStftWindow native) =>
      values.firstWhere((e) => e.native == native);
}

/// How a [Vectral] smooths a value against the frames before.
///
/// Values match `YSE::DSP::vectral::MODE`.
enum VectralMode {
  /// A straight ramp over a number of frames.
  rampSmooth(raw.YseDspVectralMode.YSE_DSP_VECTRAL_RAMPSMOOTH),

  /// A part of the distance each frame.
  slide(raw.YseDspVectralMode.YSE_DSP_VECTRAL_SLIDE),

  /// A limited change per frame.
  deltaClip(raw.YseDspVectralMode.YSE_DSP_VECTRAL_DELTACLIP);

  /// The raw FFI enum value used by the C ABI.
  final raw.YseDspVectralMode native;
  const VectralMode(this.native);

  /// Maps a raw C-side value to its Dart enum.
  static VectralMode fromNative(raw.YseDspVectralMode native) =>
      values.firstWhere((e) => e.native == native);
}
