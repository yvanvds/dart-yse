/// Standalone DSP processors: the engine's `YSE::DSP` class library (filters,
/// oscillators, envelopes, analysis, ...) as objects your code runs one
/// block at a time on its own samples.
///
/// A processor is not attached to a sound or channel and the engine never
/// runs it, so it needs no session and works on any isolate: offline
/// rendering, analysis, or a processing loop of your own. Samples cross in
/// [DspBlock]s, native float arrays allocated once and reused.
///
/// ```dart
/// import 'package:yse/dsp.dart';
///
/// final lowpass = Lores()
///   ..cutoff = 800
///   ..resonance = 0.3;
/// final block = DspBlock(128);
/// // ... fill block.samples ...
/// lowpass.process(block, block); // in place
/// lowpass.dispose();
/// ```
///
/// This library is separate from `package:yse/yse.dart` (the engine,
/// sounds, channels and patchers) and shares no names with it, so the two
/// can be imported side by side without a prefix.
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
export 'src/dsp_processor.dart' show DspBlock, DspProcessor;
export 'src/enums.dart'
    show
        BandMode,
        DesignResponse,
        DesignTopology,
        DesignUnits,
        FilterType,
        FrequencyMode;
