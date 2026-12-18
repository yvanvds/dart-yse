/// Dart bindings for the YSE sound engine.
///
/// All API calls must be made from the same isolate that called
/// [System.instance].`init()`. The standalone DSP processors of
/// `package:yse/dsp.dart` are the exception: they need no session and may
/// be used on any isolate. Call [System.instance].`update()` once per
/// frame to drive state transitions and listener-velocity updates, or use
/// [System.instance].`startUpdateTimer()` for a convenient periodic timer.
///
/// Typical usage:
/// ```dart
/// import 'package:yse/yse.dart';
///
/// final sys = System.instance;
/// sys.init();
/// sys.startUpdateTimer();
///
/// final sound = Sound.fromFile('drone.ogg', loop: true);
/// sound.play();
///
/// // ... game loop continues ...
///
/// sound.dispose();
/// sys.close();
/// ```
library;

export 'src/buffer_io.dart' show BufferIO;
export 'src/bus.dart'
    show Bus, BusBang, BusFloat, BusFrame, BusInt, BusList, BusString, BusValue;
export 'src/channel.dart' show Channel;
export 'src/clip.dart' show ClipEvent, ClipTransport;
export 'src/device.dart' show Device, DeviceSetup;
export 'src/displays.dart'
    show
        GridMeterState,
        MeterState,
        PlotAxis,
        PlotFrame,
        PlotSubplot,
        ScopeTrace,
        SignalNumberState,
        SpectrumFrame,
        WaveformViewState;
export 'src/dsp_buffer.dart'
    show DspBuffer, DrawableBuffer, DspMultiBuffer, FileBuffer, Wavetable;
export 'src/dsp_object.dart'
    show
        Chorus,
        Compressor,
        DspObject,
        FeedbackDelay,
        MorphingReverb,
        ParametricEq,
        PlateReverb,
        Underwater;
export 'src/enums.dart'
    show
        ChannelType,
        ChorusMode,
        CompressorDetector,
        DelayTap,
        EqBand,
        InletAccepts,
        LfoType,
        LogLevel,
        OutType,
        PCategory,
        PatcherConnectResult,
        PlotFilter,
        PlotScale,
        ReconnectState,
        ReverbPreset,
        ScopeMode,
        SpectrumMode,
        SweepShape,
        VaWaveform,
        WaveformMode,
        WaveformSnap,
        WaveformUnit;
export 'src/exception.dart' show YseException;
export 'src/listener.dart' show Listener;
export 'src/live_coding.dart' show LiveCoding;
export 'src/log.dart' show Log;
export 'src/midi.dart'
    show MidiFile, MidiIn, MidiInParsedMessage, MidiInRawMessage, MidiOut;
export 'src/music.dart' show Motif, Note, PNote, Player, Scale;
export 'src/patcher.dart'
    show
        Obj,
        PHandle,
        Patcher,
        PatcherFileAccess,
        PatcherFileRequest,
        PatcherInlet,
        PatcherMessage,
        PatcherObjectType,
        PatcherOutlet,
        PatcherParam,
        PatcherPathResolver,
        PatcherRegistry;
export 'src/pos.dart' show Pos;
export 'src/reverb.dart' show Reverb, ReverbPresetValues;
export 'src/sound.dart' show Sound;
export 'src/synth.dart' show Dx7Bank, PositionHandler, SfzInstrument, Synth;
export 'src/system.dart' show DomainClock, OcclusionFn, System;
