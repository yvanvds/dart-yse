/// Standalone DSP processors: the engine's `YSE::DSP` class library
/// (filters, oscillators, envelopes, the phasor toolkit, operators,
/// analysis, delays, dynamics, routing, sampling, streaming from disk,
/// spectral processing, ...) as objects your code runs one block at a time
/// on its own samples, and the shared sample buffers ([SampleBuffer]) they
/// and every patch's `~buffer` read.
///
/// A processor is not attached to a sound or channel and the engine never
/// runs it, so it needs no session and works on any isolate: offline
/// rendering, analysis, or a processing loop of your own. Samples cross in
/// [DspBlock]s, native float arrays allocated once and reused.
///
/// This library is the Dart counterpart of the C++ `YSE::DSP` namespace, as
/// `package:yse/yse.dart` is of `YSE::`. Import it with the prefix `dsp`,
/// so `YSE::DSP::onePole` reads `dsp.OnePole`:
///
/// ```dart
/// import 'package:yse/dsp.dart' as dsp;
///
/// final lowpass = dsp.Lores()
///   ..cutoff = 800
///   ..resonance = 0.3;
/// final block = dsp.DspBlock(128);
/// // ... fill block.samples ...
/// lowpass.process(block, block); // in place
/// lowpass.dispose();
/// ```
///
/// The processors keep their C++ names, even where `package:yse/yse.dart`
/// (the engine, sounds, channels and patchers) uses the same one:
/// `dsp.Scale` is `YSE::DSP::scale`, `Scale` the music scale. Without the
/// prefix, Dart reports such a name as ambiguous where it is used.
///
/// The readers of the display analysers ([ScopeCapture], [SpectrumAnalyzer],
/// [PlotData]) return the value classes a patcher's display objects read
/// into ([ScopeTrace], [SpectrumFrame], [PlotFrame]), and an [SfzSampler]
/// plays the [SfzInstrument] a synth's sampler voices play. Both libraries
/// export the same declarations, so those names never clash.
library;

export 'src/displays.dart'
    show PlotAxis, PlotFrame, PlotSubplot, ScopeTrace, SpectrumFrame;
export 'src/dsp_analysis.dart'
    show
        Direction,
        DspReports,
        EdgeDetector,
        LevelMeter,
        LevelReading,
        LoudnessMeter,
        MinMax,
        MovingAverage,
        PeakTracker,
        PitchTracker,
        PlotData,
        SampleCapture,
        SchmittTrigger,
        ScopeCapture,
        SpectrumAnalyzer,
        SpikeDetector,
        ZeroCrossing;
export 'src/dsp_delay.dart'
    show
        Comb,
        DelayLine,
        DelayTap,
        FrequencyShifter,
        PitchShifter,
        Retune,
        SampleDelay,
        Tuning;
export 'src/dsp_dynamics.dart'
    show GainFader, Limiter, MultibandCompressor, Normalize;
export 'src/dsp_filter_design.dart'
    show FilterBands, FilterDesign, FilterResponse, ZPlane;
export 'src/dsp_filters.dart'
    show
        Allpass,
        BiquadCascade,
        Crossover,
        FilterBank,
        FilterCoefficients,
        Lores,
        OnePole,
        PhaseShift,
        RampSmooth,
        Reson,
        SlewLimiter,
        Slide,
        StateVariableFilter;
export 'src/dsp_envelopes.dart'
    show
        Adsr,
        CurveSegments,
        EventSequencer,
        LineSegments,
        ShapeEnvelope,
        Techno,
        TriggeredRamp,
        Updown,
        Zigzag;
export 'src/dsp_oscillators.dart'
    show
        BandLimitedRandom,
        BlRect,
        BlSaw,
        BlTri,
        Click,
        Cycle,
        Kink,
        OscillatorBank,
        Phasor,
        PinkNoise,
        PulseTrain,
        SampleCounter,
        TrapezoidShape,
        TriangleShape;
export 'src/dsp_operators.dart'
    show
        Accumulator,
        AmpToDb,
        ArcTangent2,
        Bitnot,
        Bitsafe,
        Bitshift,
        Bitwise,
        CartToPolar,
        Compare,
        DbToAmp,
        Degrade,
        Delta,
        Downsample,
        Fold,
        Maximum,
        Minimum,
        Modulo,
        MsToSamples,
        Overdrive,
        PhaseWrap,
        PolarToCart,
        ReverseDivide,
        ReverseSubtract,
        Round,
        SamplesToMs,
        Scale,
        Trig,
        Trunc;
export 'src/dsp_phasor_toolkit.dart'
    show
        BeatSpan,
        ClockFollower,
        PhasorRate,
        PhasorStepDiv,
        PhasorSubdiv,
        PhasorSwing,
        PhasorTwist,
        PhasorWhat,
        PhasorWhere,
        SampleHoldMemory,
        SignalStash,
        Snowfall,
        StepCounter,
        StepFunction;
export 'src/dsp_processor.dart' show DspBlock, DspProcessor;
export 'src/dsp_routing.dart' show MixMatrix, SignalSelector, VoiceAllocator;
export 'src/dsp_sample_buffer.dart'
    show
        SampleBuffer,
        SampleBufferInfo,
        SampleInstrument,
        SampleLoop,
        SampleReader,
        SampleSet,
        SampleShape,
        SampleWriter;
export 'src/dsp_sampling.dart'
    show
        BufferPlayer,
        BufferRecorder,
        FirFilter,
        GroovePlayer,
        SampleAccess,
        SampleIndexReader,
        SampleIndexWriter,
        Stutter,
        StretchMarker,
        TableLookup,
        TimeStretch,
        TransferLookup,
        WaveReader,
        WaveformEvent,
        WaveformView;
export 'src/dsp_spectral.dart'
    show
        FrameAccumulate,
        FrameAverage,
        FrameClock,
        FrameDelta,
        FrameSmooth,
        FrameSnapshot,
        FrameSource,
        SpectralFreqShift,
        SpectralPitchShift,
        Stft,
        StftAnalysis,
        StftFrame,
        StftSynthesis,
        StreamingFft,
        StreamingInverseFft,
        StreamingTransform,
        Vectral;
export 'src/dsp_streaming.dart'
    show
        FilePlaylist,
        FileRecorder,
        FileStreamCues,
        FileStreamPlayer,
        PlaylistClip,
        SfzSampler,
        StreamCue;
export 'src/enums.dart'
    show
        AdsrStage,
        AverageMode,
        BandMode,
        BitMode,
        BitwiseOp,
        CaptureMode,
        CompareOp,
        CompressorDetector,
        CurveShape,
        DesignResponse,
        DesignTopology,
        DesignUnits,
        FilterType,
        FoldMode,
        FrequencyMode,
        GrooveLoop,
        LevelBallistics,
        LevelDetector,
        LimiterMode,
        MemoryDirection,
        MixExclusive,
        PhasorWhatMode,
        PitchQuality,
        PlotFilter,
        PlaylistSetting,
        PlotScale,
        RampDurationMode,
        RecorderDither,
        RecorderFileType,
        RecorderQuantize,
        RecorderSampleType,
        RateSync,
        SampleFile,
        SampleWindow,
        SashMode,
        ScaleMode,
        ScopeMode,
        ScopeTrigger,
        SnowfallBoundary,
        SnowfallEnd,
        SnowfallStart,
        SpectrumMode,
        StashInterpolation,
        StashMode,
        StashRange,
        StashTrigger,
        StepCounterDirection,
        StepCounterSync,
        StepFunctionSync,
        StftWindow,
        StretchMarkerError,
        StretchMode,
        StretchQuality,
        SubdivSilent,
        SubdivUpdate,
        TableExtend,
        TableInterp,
        TableMode,
        TableTrigger,
        TrigFunction,
        VectralMode,
        WaveInterp,
        WaveformMode,
        WaveformMouse,
        WaveformOutput,
        WaveformSnap,
        WaveformUnit,
        ZigzagLoop,
        ZigzagMode;
export 'src/synth.dart' show SfzInstrument;
