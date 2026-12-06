/// Standalone DSP processors: the engine's `YSE::DSP` class library (filters,
/// oscillators, envelopes, the phasor toolkit, analysis, ...) as objects your code runs one
/// block at a time on its own samples.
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
library;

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
export 'src/enums.dart'
    show
        AdsrStage,
        BandMode,
        CurveShape,
        DesignResponse,
        DesignTopology,
        DesignUnits,
        FilterType,
        FrequencyMode,
        MemoryDirection,
        PhasorWhatMode,
        RampDurationMode,
        RateSync,
        SashMode,
        SnowfallBoundary,
        SnowfallEnd,
        SnowfallStart,
        StashInterpolation,
        StashMode,
        StashRange,
        StashTrigger,
        StepCounterDirection,
        StepCounterSync,
        StepFunctionSync,
        SubdivSilent,
        SubdivUpdate,
        ZigzagLoop,
        ZigzagMode;
