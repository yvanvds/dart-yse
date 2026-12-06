// The spec tool/gen_dsp_processors.dart generates the DSP processor
// accessors from (#113): per category header, the Dart class of each C
// class, the members it renames, the docs the header lacks and the
// functions it leaves to the hand-written library.
//
// Adding a category (#120 .. #125): add a DspCategory, create
// lib/src/<library> with `part '<generatedFile>';` and one
// `final class X extends DspProcessor with _XGenerated` per class, run the
// tool (`--report` lists what it leaves to you), then hand-write that. The
// coverage test in test/gen_dsp_processors_test.dart fails until every
// function of the header is wrapped or listed in `unwrapped`.

/// C enum type → the Dart enum in lib/src/enums.dart that mirrors it.
const dspEnums = <String, String>{
  'YseDspFrequencyMode': 'FrequencyMode',
  'YseDspFilterType': 'FilterType',
  'YseDspDesignResponse': 'DesignResponse',
  'YseDspDesignTopology': 'DesignTopology',
  'YseDspDesignUnits': 'DesignUnits',
  'YseDspBandMode': 'BandMode',
  'YseDspAdsrStage': 'AdsrStage',
  'YseDspCurveShape': 'CurveShape',
  'YseDspZigzagLoop': 'ZigzagLoop',
  'YseDspZigzagMode': 'ZigzagMode',
  'YseDspRampDurationMode': 'RampDurationMode',
  'YseDspRateSync': 'RateSync',
  'YseDspSubdivSilent': 'SubdivSilent',
  'YseDspSubdivUpdate': 'SubdivUpdate',
  'YseDspPhasorWhatMode': 'PhasorWhatMode',
  'YseDspStepCounterDirection': 'StepCounterDirection',
  'YseDspStepCounterSync': 'StepCounterSync',
  'YseDspStepFunctionSync': 'StepFunctionSync',
  'YseDspMemoryDirection': 'MemoryDirection',
  'YseDspSashMode': 'SashMode',
  'YseDspStashTrigger': 'StashTrigger',
  'YseDspStashMode': 'StashMode',
  'YseDspStashRange': 'StashRange',
  'YseDspStashInterpolation': 'StashInterpolation',
  'YseDspSnowfallBoundary': 'SnowfallBoundary',
  'YseDspSnowfallEnd': 'SnowfallEnd',
  'YseDspSnowfallStart': 'SnowfallStart',
  'YseDspBitwiseOp': 'BitwiseOp',
  'YseDspBitMode': 'BitMode',
  'YseDspCompareOp': 'CompareOp',
  'YseDspFoldMode': 'FoldMode',
  'YseDspScaleMode': 'ScaleMode',
  'YseDspTrigFunction': 'TrigFunction',
  'YseDspAverageMode': 'AverageMode',
  'YseDspCaptureMode': 'CaptureMode',
  'YseDspLevelDetector': 'LevelDetector',
  'YseDspLevelBallistics': 'LevelBallistics',
  'YseDspScopeTrigger': 'ScopeTrigger',
  'YseDspScopeMode': 'ScopeMode',
  'YseDspSpectrumMode': 'SpectrumMode',
  'YseDspPlotScale': 'PlotScale',
  'YseDspPlotFilter': 'PlotFilter',
};

/// Member suffix → the doc of a member with that suffix and no doc of its
/// own, in every category.
const dspCommonDocs = <String, String>{
  'clear':
      'Clears the state (the memory of past samples) to silence; the '
      'settings stay.',
};

/// One category header and the library that wraps it.
final class DspCategory {
  /// A category.
  const DspCategory({
    required this.header,
    required this.library,
    required this.classes,
    this.names = const {},
    this.docs = const {},
    this.bools = const {},
    this.optionalOutputs = const {},
    this.optionalInputs = const {},
    this.droppedResults = const {},
    this.handWritten = const {},
    this.unwrapped = const {},
    this.signalsAreSettings = false,
  });

  /// The header under YseEngine/c_api/include/yse_c/.
  final String header;

  /// The hand-written library under lib/src/ the part file belongs to.
  final String library;

  /// The generated part file under lib/src/.
  String get generatedFile => library.replaceFirst('.dart', '.g.dart');

  /// C class token (`one_pole`, from `yse_dsp_one_pole_create`) → Dart
  /// class name.
  final Map<String, String> classes;

  /// C function → the Dart member name, where the mechanical one (the
  /// function name without `get_` / `set_`, in camelCase) is not wanted.
  final Map<String, String> names;

  /// C function → the doc text of its Dart member, where the header's doc
  /// is missing or reads as C. For a get/set pair either function's entry
  /// documents the property.
  final Map<String, String> docs;

  /// C functions whose `int` value is a flag (a `bool` in Dart) without
  /// being called `on`.
  final Set<String> bools;

  /// Block process function → its outputs that may be skipped (NULL).
  final Map<String, Set<String>> optionalOutputs;

  /// Block process function → its per-sample inputs that may be skipped
  /// (NULL).
  final Map<String, Set<String>> optionalInputs;

  /// List setters whose `int` result the Dart API drops: it only reports a
  /// refusal the typed API cannot cause (a NULL array).
  final Set<String> droppedResults;

  /// C functions with a generatable shape that are hand-written anyway, for
  /// a better Dart API.
  final Set<String> handWritten;

  /// C functions deliberately not wrapped → why.
  final Map<String, String> unwrapped;

  /// Whether a per-sample input of a block process call is the setting of
  /// the same name, updated as it is read (the filters), rather than a
  /// signal of its own (a phase offset, a trigger, a sync signal).
  final bool signalsAreSettings;
}

/// Every wrapped category, in the order the tool processes them.
const dspCategories = <DspCategory>[
  filters,
  filterDesign,
  oscillators,
  envelopes,
  phasorToolkit,
  operators,
  analysis,
];

/// yse_dsp_filters.h.
const filters = DspCategory(
  header: 'yse_dsp_filters.h',
  library: 'dsp_filters.dart',
  signalsAreSettings: true,
  handWritten: {
    // A list setter, hand-written for its doc.
    'yse_dsp_biquad_cascade_set_coefficients',
  },
  classes: {
    'one_pole': 'OnePole',
    'lores': 'Lores',
    'reson': 'Reson',
    'svf': 'StateVariableFilter',
    'allpass': 'Allpass',
    'phase_shift': 'PhaseShift',
    'biquad_cascade': 'BiquadCascade',
    'crossover': 'Crossover',
    'filter_bank': 'FilterBank',
    'filter_coefficients': 'FilterCoefficients',
    'slide': 'Slide',
    'ramp_smooth': 'RampSmooth',
    'slew_limiter': 'SlewLimiter',
  },
  docs: {
    'yse_dsp_one_pole_set_frequency':
        'The cutoff, read as [mode] says (in Hz by default). Non-finite: '
        'ignored.',
    'yse_dsp_one_pole_set_mode':
        'How [frequency] is read; [FrequencyMode.hz] by default.',
    'yse_dsp_lores_set_cutoff':
        'The cutoff in Hz, as set; the filter reads it clamped to 0 .. half '
        'the sample rate. A cutoff of 0 passes nothing. Non-finite: ignored.',
    'yse_dsp_lores_set_resonance':
        'The resonance, as set: 0 (no peak, the flat Butterworth response) '
        '.. 1 (a sharp, ringing peak at the cutoff). The filter reads it '
        'clamped to 0 .. 0.999.',
    'yse_dsp_reson_set_gain':
        'The gain at the center frequency, exactly, whatever the frequency '
        'and the Q. Any finite number, negative included.',
    'yse_dsp_reson_set_frequency':
        'The center frequency in Hz, as set; the filter reads it clamped to '
        '0 .. half the sample rate. Non-finite: ignored.',
    'yse_dsp_reson_set_q':
        'The Q (the center frequency over the bandwidth), as set; the filter '
        'reads it clamped to 0.01 .. 10000.',
    'yse_dsp_svf_set_frequency':
        'The center frequency, read as [mode] says, within 0 .. a quarter of '
        'the sample rate.',
    'yse_dsp_svf_set_resonance':
        'The resonance: 0 (no peak) .. 1 (the sharpest), clamped.',
    'yse_dsp_svf_set_mode':
        'How [frequency] is read; [FrequencyMode.hz] by default.',
    'yse_dsp_allpass_set_delay':
        'The delay in milliseconds, clamped to one sample .. the maximum '
        'delay. A fractional delay is interpolated.',
    'yse_dsp_allpass_set_gain':
        'The gain of the feedforward and feedback paths, clamped to -1 .. 1. '
        'A gain of 0 is a plain delay.',
    'yse_dsp_allpass_get_maximum_delay':
        'The maximum delay in milliseconds, fixed at construction.',
    'yse_dsp_phase_shift_set_frequency':
        'The center frequency in Hz, where the phase has turned by 180 '
        'degrees; 1000 by default.',
    'yse_dsp_phase_shift_set_q':
        'The Q: the higher, the narrower the band over which the phase '
        'turns; 1 by default.',
    'yse_dsp_biquad_cascade_get_sections':
        'The sections in use: the last [setCoefficients] list\'s length over '
        'five, at most [capacity].',
    'yse_dsp_biquad_cascade_get_capacity':
        'The most sections the cascade holds, fixed at construction.',
    'yse_dsp_crossover_set_cutoff':
        'The crossover frequency in Hz, clamped to 0 .. 0.49 times the sample '
        'rate. At the cutoff each band is 3 dB down.',
    'yse_dsp_filter_bank_get_size':
        'The number of filters, fixed at construction.',
    'yse_dsp_filter_bank_set_frequency':
        'The center frequency in Hz of filter [index]. An index past the '
        'bank is ignored when setting and reads the last filter.',
    'yse_dsp_filter_bank_set_q':
        'The Q of filter [index]: its center frequency over its -3 dB '
        'bandwidth.',
    'yse_dsp_filter_bank_set_gain':
        'The gain of filter [index] at its center frequency.',
    'yse_dsp_filter_bank_set_frequency_all':
        'Sets the center frequency of every filter to [hz].',
    'yse_dsp_filter_bank_set_q_all': 'Sets the Q of every filter to [value].',
    'yse_dsp_filter_bank_set_gain_all':
        'Sets the gain of every filter to [value].',
    'yse_dsp_filter_coefficients_set_type':
        'The design; [FilterType.lowpass] by default.',
    'yse_dsp_filter_coefficients_set_gain':
        'The linear gain of the design; 1 by default.',
    'yse_dsp_slew_limiter_set_value':
        'The current output. Setting it sets the output the next change '
        'starts from; non-finite: ignored.',
    'yse_dsp_filter_coefficients_set_frequency':
        'The frequency in Hz of the design; 1000 by default.',
  },
  optionalOutputs: {
    'yse_dsp_svf_process': {'lowpass', 'highpass', 'bandpass', 'notch'},
    'yse_dsp_svf_process_signal': {'lowpass', 'highpass', 'bandpass', 'notch'},
    'yse_dsp_crossover_process': {'lowpass', 'highpass'},
    'yse_dsp_crossover_process_signal': {'lowpass', 'highpass'},
    'yse_dsp_filter_coefficients_process': {'a0', 'a1', 'a2', 'b1', 'b2'},
    'yse_dsp_filter_coefficients_process_signal': {
      'a0',
      'a1',
      'a2',
      'b1',
      'b2',
    },
  },
);

/// yse_dsp_filter_design.h.
const filterDesign = DspCategory(
  header: 'yse_dsp_filter_design.h',
  library: 'dsp_filter_design.dart',
  classes: {
    'filter_design': 'FilterDesign',
    'filter_response': 'FilterResponse',
    'filter_bands': 'FilterBands',
    'zplane': 'ZPlane',
  },
  handWritten: {
    // One getter by index and two setters: hand-written as the [frequency]
    // and [secondFrequency] properties plus setFrequencies.
    'yse_dsp_filter_design_get_frequency',
    'yse_dsp_filter_design_set_frequency',
    // Takes a sample rate that is 0 (the live rate) by default.
    'yse_dsp_filter_bands_get_sections',
    // Report success as a flag with a doc of their own.
    'yse_dsp_filter_design_design',
    'yse_dsp_zplane_move_zero',
    'yse_dsp_zplane_move_pole',
    // List setters with a doc of their own.
    'yse_dsp_filter_bands_set_cascade',
    'yse_dsp_zplane_set_cascade',
    'yse_dsp_filter_response_analyse',
  },
  names: {
    'yse_dsp_zplane_get_finite': 'hasFiniteZeroes',
    'yse_dsp_filter_bands_get_handle': 'showsHandle',
    'yse_dsp_filter_bands_set_handle': 'setShowsHandle',
  },
  docs: {
    'yse_dsp_filter_design_set_response':
        'The shape of the response; [DesignResponse.lowpass] by default.',
    'yse_dsp_filter_design_set_topology':
        'The family of the prototype; [DesignTopology.butterworth] by '
        'default.',
    'yse_dsp_filter_design_set_order':
        'The number of poles asked for, clamped to 1 .. 32; 2 by default. A '
        'bandpass or bandstop of odd order gets one more pole (see '
        '[poleCount]).',
    'yse_dsp_filter_design_set_units':
        'How the frequencies are read; [DesignUnits.hertz] by default.',
    'yse_dsp_filter_design_get_coefficients':
        'The sections of the last design, five values each (a0 a1 a2 b1 b2), '
        'ready for [BiquadCascade.setCoefficients]. Empty before the first '
        'design and after a failed one.',
    'yse_dsp_filter_design_get_coefficients_double':
        'As [coefficients], in double precision.',
    'yse_dsp_filter_design_get_zeroes':
        'The zeroes of the last design as real / imaginary pairs (two values '
        'per zero).',
    'yse_dsp_filter_design_get_poles':
        'The poles of the last design as real / imaginary pairs (two values '
        'per pole).',
    'yse_dsp_filter_design_get_numerator':
        'The transfer function\'s numerator: the coefficients of '
        'z^0 .. z^-n for the n poles of the last design, n + 1 values (a '
        'single 0 before a design and after a failed one).',
    'yse_dsp_filter_design_get_denominator':
        'The transfer function\'s denominator, as [numerator]; its first '
        'value is 1 after a design (0 before one).',
    'yse_dsp_filter_response_get_capacity':
        'The most points a curve holds, fixed at construction.',
    'yse_dsp_filter_response_get_magnitude':
        'The magnitude (linear gain) at each point\'s [frequency]: [points] '
        'values.',
    'yse_dsp_filter_response_get_phase':
        'The unwrapped phase in radians at each point\'s [frequency]: '
        '[points] values.',
    'yse_dsp_filter_response_get_phase_delay':
        'The phase delay in samples at each point\'s [frequency]: [points] '
        'values.',
    'yse_dsp_filter_response_get_group_delay':
        'The group delay in samples at each point\'s [frequency]: [points] '
        'values.',
    'yse_dsp_filter_response_get_impulse':
        'The first [points] samples of the impulse response.',
    'yse_dsp_filter_response_get_step':
        'The first [points] samples of the step response.',
    'yse_dsp_filter_bands_set_bands':
        'The bands in use, clamped to 1 .. 24. Bands past the count keep '
        'their settings.',
    'yse_dsp_filter_bands_set_frequency':
        'The frequency in Hz of band [band], clamped into its constraints.',
    'yse_dsp_filter_bands_set_gain':
        'The linear gain of band [band], clamped into its constraints.',
    'yse_dsp_filter_bands_set_mode':
        'The mode of band [band]; a new band is a [BandMode.lowpass].',
    'yse_dsp_filter_bands_set_handle':
        'Whether a host shows a draggable handle on band [band] when it is a '
        '[BandMode.display] band. Stored only.',
    'yse_dsp_filter_bands_set_coefficient':
        'Sets coefficient [index] (0 .. 4: a0 a1 a2 b1 b2) of band [band], '
        'used while it is a [BandMode.display] band.',
    'yse_dsp_zplane_get_coefficients':
        'The sections in use, five values each (a0 a1 a2 b1 b2), ready for '
        '[BiquadCascade.setCoefficients].',
    'yse_dsp_zplane_get_gains':
        'The gain (a0) of each section in use, one value per section.',
    'yse_dsp_zplane_set_sections':
        'The sections in use, clamped to 1 .. 24. Sections past the count '
        'keep their coefficients.',
    'yse_dsp_zplane_get_zeroes':
        'The zeroes of the sections in use as real / imaginary pairs, four '
        'values (two zeroes) per section.',
    'yse_dsp_zplane_get_poles':
        'The poles of the sections in use as real / imaginary pairs, four '
        'values (two poles) per section.',
    'yse_dsp_zplane_set_constrain_poles':
        'Whether [movePole] keeps poles inside the unit circle (within a '
        'radius of 0.9999); off by default. Coefficients set directly are '
        'kept as they are.',
  },
);

/// yse_dsp_oscillators.h.
const oscillators = DspCategory(
  header: 'yse_dsp_oscillators.h',
  library: 'dsp_oscillators.dart',
  classes: {
    'phasor': 'Phasor',
    'cycle': 'Cycle',
    'bl_saw': 'BlSaw',
    'bl_rect': 'BlRect',
    'bl_tri': 'BlTri',
    'pink_noise': 'PinkNoise',
    'band_limited_random': 'BandLimitedRandom',
    'click': 'Click',
    'pulse_train': 'PulseTrain',
    'kink': 'Kink',
    'oscillator_bank': 'OscillatorBank',
    'triangle_shape': 'TriangleShape',
    'trapezoid_shape': 'TrapezoidShape',
    'sample_counter': 'SampleCounter',
  },
  bools: {'yse_dsp_oscillator_bank_get_interpolating'},
  optionalOutputs: {
    'yse_dsp_pulse_train_process': {'onsets'},
    'yse_dsp_pulse_train_process_interval': {'onsets'},
    'yse_dsp_pulse_train_process_signal': {'onsets'},
    'yse_dsp_sample_counter_process': {'carry'},
    'yse_dsp_sample_counter_process_signal': {'carry'},
  },
  optionalInputs: {
    'yse_dsp_oscillator_bank_process_signal': {'phase'},
  },
  names: {
    'yse_dsp_click_set': 'setWaveform',
    'yse_dsp_oscillator_bank_set': 'setOscillator',
  },
  handWritten: {
    // The table is not copied: hand-written to keep the block alive.
    'yse_dsp_cycle_set_table',
    // `count` is the number of pairs, half the values.
    'yse_dsp_oscillator_bank_set_pairs',
  },
  unwrapped: {
    'yse_dsp_cycle_set_buffer':
        'takes a YseDspSampleBuffer, which arrives with the sample buffers '
        '(#123)',
  },
  docs: {
    'yse_dsp_phasor_set_phase':
        'The phase the next sample will have, in 0 .. 1. Setting it jumps '
        'there now, wrapped into 0 .. 1.',
    'yse_dsp_bl_saw_set_phase':
        'The phase the next sample will have, in 0 .. 1. Setting it jumps '
        'there now, wrapped into 0 .. 1.',
    'yse_dsp_bl_rect_set_phase':
        'The phase the next sample will have, in 0 .. 1. Setting it jumps '
        'there now, wrapped into 0 .. 1.',
    'yse_dsp_bl_tri_set_phase':
        'The phase the next sample will have, in 0 .. 1. Setting it jumps '
        'there now, wrapped into 0 .. 1.',
    'yse_dsp_bl_rect_set_sync_threshold':
        'The level a sync signal must rise across to reset the phase; 0.5 by '
        'default.',
    'yse_dsp_bl_tri_set_sync_threshold':
        'The level a sync signal must rise across to reset the phase; 0.5 by '
        'default.',
    'yse_dsp_click_set':
        'Copies [values] as the waveform, at most 256 of them (the rest is '
        'dropped). An empty list goes back to the unit impulse.',
    'yse_dsp_click_get_length': 'How many samples the waveform has: 1 .. 256.',
    'yse_dsp_click_process': 'Plays only what [trigger] starts.',
    'yse_dsp_oscillator_bank_get_capacity':
        'The most oscillators the bank runs, fixed at construction.',
    'yse_dsp_oscillator_bank_get_interpolating':
        'Whether the bank reads its table between points, fixed at '
        'construction.',
    'yse_dsp_oscillator_bank_set_table':
        'Copies [samples] as the table in place of the sine: the first '
        '[tableSize] samples are used, missing ones are 0. An empty list goes '
        'back to the sine. Allocates when the table is larger than any this '
        'bank had before, so call it at a new size off a real-time loop.',
    'yse_dsp_oscillator_bank_get_custom_table':
        'Whether the table is one from [setTable] rather than the sine.',
    'yse_dsp_oscillator_bank_set_magnitude':
        'The magnitude (amplitude) of oscillator [index] as it is now, '
        'mid-ramp included; 0 past the capacity. Setting it ramps there over '
        '[magnitudeSmoothing] samples; an index past the capacity is ignored.',
    'yse_dsp_triangle_shape_get_lo':
        'The low end of the output range; -1 by default (see [setRange]).',
    'yse_dsp_triangle_shape_get_hi':
        'The high end of the output range; 1 by default (see [setRange]).',
    'yse_dsp_trapezoid_shape_get_lo':
        'The low end of the output range; 0 by default (see [setRange]).',
    'yse_dsp_trapezoid_shape_get_hi':
        'The high end of the output range; 1 by default (see [setRange]).',
    'yse_dsp_sample_counter_is_counting': 'Whether the counter is counting.',
    'yse_dsp_pulse_train_set_defer_interval':
        'Whether an interval change waits for the start of the next cycle; '
        'off by default.',
    'yse_dsp_pulse_train_process':
        '[onsets] gets 1 at every onset sample and 0 elsewhere: a sample at 1 '
        'after one at 0, or the first sample after [trigger].',
    'yse_dsp_trapezoid_shape_set_wrap':
        'Whether the phase is wrapped into 0 .. 1 (the default) rather than '
        'clipped.',
    'yse_dsp_oscillator_bank_set_size':
        'The oscillators that run, 0 .. size - 1; clamped to 1 .. [capacity], '
        'which it starts at.',
    'yse_dsp_oscillator_bank_set_frequency_smoothing':
        'The samples a new frequency ramps over; 0 or 1 jumps.',
    'yse_dsp_oscillator_bank_set_magnitude_smoothing':
        'The samples a new magnitude ramps over; 0 or 1 jumps.',
    'yse_dsp_oscillator_bank_set_table_size':
        'The points in the table, a power of two in 2 .. 65536 (a size set is '
        'rounded to one). Setting it goes back to the sine.',
    'yse_dsp_oscillator_bank_set_frequency':
        'The frequency in Hz of oscillator [index] as it is now, mid-ramp '
        'included; 0 past the capacity. Setting it ramps there over '
        '[frequencySmoothing] samples; an index past the capacity is ignored.',
    'yse_dsp_oscillator_bank_set_phase':
        'The running phase of oscillator [index], in cycles; 0 past the '
        'capacity. Setting it jumps there, wrapped into 0 .. 1.',
    'yse_dsp_oscillator_bank_set':
        'Oscillator [index] ramps to [frequency] (Hz) and [magnitude]. An '
        'index at or past the capacity is ignored, here and in the other '
        'per-oscillator calls.',
    'yse_dsp_sample_counter_process':
        'Counts while started ([start], [startAt]) and until stopped. '
        '[carry] gets how many times the counter has wrapped, as of each '
        'sample.',
    'yse_dsp_sample_counter_process_signal':
        'Counts while [enable] is not 0. [carry] gets how many times the '
        'counter has wrapped, as of each sample.',
    'yse_dsp_oscillator_bank_process_signal':
        'At sample i oscillator `index[i]` gets `frequency[i]` and '
        '`magnitude[i]`, and with [frameSync] `phase[i]`; without [phase] the '
        'phases run on through a frame.',
  },
);

/// yse_dsp_envelopes.h.
const envelopes = DspCategory(
  header: 'yse_dsp_envelopes.h',
  library: 'dsp_envelopes.dart',
  classes: {
    'adsr': 'Adsr',
    'curve_segments': 'CurveSegments',
    'line_segments': 'LineSegments',
    'zigzag': 'Zigzag',
    'techno': 'Techno',
    'event_sequencer': 'EventSequencer',
    'updown': 'Updown',
    'shape_envelope': 'ShapeEnvelope',
    'triggered_ramp': 'TriggeredRamp',
  },
  bools: {
    'yse_dsp_zigzag_insert',
    'yse_dsp_zigzag_remove',
    'yse_dsp_zigzag_set_point',
  },
  optionalOutputs: {
    'yse_dsp_adsr_process': {'gate_out'},
    'yse_dsp_adsr_process_gate': {'gate_out'},
    'yse_dsp_adsr_process_signal': {'gate_out'},
    'yse_dsp_adsr_process_gate_signal': {'gate_out'},
    'yse_dsp_line_segments_process': {'activity'},
    'yse_dsp_zigzag_process': {'index_out'},
    'yse_dsp_zigzag_process_signal': {'index_out'},
    'yse_dsp_techno_process': {'envelope', 'position'},
  },
  optionalInputs: {
    'yse_dsp_zigzag_process_signal': {'input', 'speed'},
  },
  handWritten: {
    // Optional arguments with defaults.
    'yse_dsp_zigzag_append',
    // Flags with a getter of another name: hand-written as properties.
    'yse_dsp_event_sequencer_set_play',
    'yse_dsp_event_sequencer_is_playing',
    'yse_dsp_event_sequencer_set_record',
    'yse_dsp_event_sequencer_is_recording',
    'yse_dsp_event_sequencer_set_overdub',
    'yse_dsp_event_sequencer_is_overdubbing',
  },
  docs: {
    'yse_dsp_adsr_set_attack': 'The attack time in milliseconds; 0 by default.',
    'yse_dsp_adsr_set_decay': 'The decay time in milliseconds; 0 by default.',
    'yse_dsp_adsr_set_release':
        'The release time in milliseconds; 0 by default.',
    'yse_dsp_adsr_is_active': 'Whether the envelope is not at rest.',
    'yse_dsp_adsr_get_stage':
        'The segment the envelope is in after the last '
        'sample.',
    'yse_dsp_adsr_process':
        'Triggered by [trigger] only, at the set times. [gateOut] gets 1 '
        'during attack, decay and sustain, else 0.',
    'yse_dsp_adsr_process_gate':
        'Triggered by [gate] too, a 0 / non-zero signal. [gateOut] gets 1 '
        'during attack, decay and sustain, else 0.',
    'yse_dsp_adsr_process_signal':
        'Per-sample attack, decay and release (ms) and sustain level. '
        '[gateOut] gets 1 during attack, decay and sustain, else 0.',
    'yse_dsp_adsr_process_gate_signal':
        'A [gate] signal and per-sample times and sustain. [gateOut] gets 1 '
        'during attack, decay and sustain, else 0.',
    'yse_dsp_curve_segments_get_capacity':
        'The most segments a list holds, fixed at construction.',
    'yse_dsp_curve_segments_resume': 'Carries on with a list [pause] held.',
    'yse_dsp_curve_segments_is_paused': 'Whether a list is paused.',
    'yse_dsp_line_segments_get_capacity':
        'The most segments a list holds, fixed at construction.',
    'yse_dsp_line_segments_stop': 'Holds the value and drops the list.',
    'yse_dsp_line_segments_pause':
        'Holds the value, keeping the place in the list; [resume] carries on.',
    'yse_dsp_line_segments_resume': 'Carries on with a list [pause] held.',
    'yse_dsp_line_segments_is_active':
        'Whether a list plays (not paused, not finished).',
    'yse_dsp_line_segments_is_paused': 'Whether a list is paused.',
    'yse_dsp_line_segments_get_remaining':
        'Segments not yet finished, the running one included.',
    'yse_dsp_line_segments_get_finished':
        'Whether the list ran out (or a [setTarget] jumped) during the last '
        'process call.',
    'yse_dsp_line_segments_process':
        '[activity] gets 1 while a list heads for a target, else 0.',
    'yse_dsp_zigzag_get_capacity':
        'The most points the list holds, fixed at construction.',
    'yse_dsp_zigzag_get_point_value':
        'The value of point [index]; 0 past the '
        'end.',
    'yse_dsp_zigzag_get_point_delta':
        'The delta (ms) of point [index], the time to ramp to it; 0 past the '
        'end.',
    'yse_dsp_zigzag_insert':
        'Inserts a point before [index] (at the end past it). False when the '
        'list is full or the value is not finite.',
    'yse_dsp_zigzag_remove': 'Removes point [index]. False past the end.',
    'yse_dsp_zigzag_set_point':
        'Sets the value and delta (ms) of point [index] without playing. '
        'False past the end or when the value is not finite.',
    'yse_dsp_zigzag_jump_start':
        'Ramps to the start of the range over [ms], and plays on.',
    'yse_dsp_zigzag_jump_end':
        'Ramps to the end of the range over [ms], and plays on.',
    'yse_dsp_zigzag_next': 'Ramps to the next point over [ms], and plays on.',
    'yse_dsp_zigzag_prev':
        'Ramps to the previous point over [ms], and plays on.',
    'yse_dsp_zigzag_set_end':
        'The last point of the range; negative (the default) for the last '
        'point of the list.',
    'yse_dsp_zigzag_bound':
        'Sets the range: [first] as [setStart], [last] as [setEnd].',
    'yse_dsp_zigzag_get_finished':
        'Whether play reached the end of the range during the last process '
        'call ([ends] is not 0).',
    'yse_dsp_zigzag_process':
        '[indexOut] gets the point the running ramp heads for, or the point '
        'last reached once play stops.',
    'yse_dsp_zigzag_process_signal':
        '[input] is an index in [ZigzagMode.start] and a trigger in the other '
        'modes; [speed] is read at the first sample of every 128-sample '
        'block. [indexOut] gets the point the running ramp heads for, the '
        'point last reached once play stops, or the input index in '
        '[ZigzagMode.start].',
    'yse_dsp_techno_get_capacity':
        'The most steps, fixed at construction. A step index at or past it is '
        'ignored by a setter and reads 0.',
    'yse_dsp_techno_set_decay':
        'The exponent of the decay of step [step]; 1 by default.',
    'yse_dsp_techno_set_attack':
        'The exponent of the rise of step [step]; 1 by default.',
    'yse_dsp_techno_set_length':
        'The steps in use, the first [length] of them, evenly spaced; clamped '
        'to 1 .. [capacity].',
    'yse_dsp_techno_repeat_positions':
        'Repeats a pattern of step starts over the sequence: [starts] holds '
        'n increasing values strictly between 0 and 1, where steps 1 .. n of '
        'each segment of n + 1 steps start, as fractions of the segment. With '
        '8 steps, `[0.66]` swings every pair of steps two thirds to one '
        'third. False, changing nothing, when the length is not a multiple of '
        'n + 1 or the values are out of order or out of range. An empty list '
        'spaces the steps evenly.',
    'yse_dsp_techno_process':
        'The pitch in Hz for a 0 .. 1 phase over the sequence. [envelope] '
        'gets the amplitude envelope and [position] the position in steps.',
    'yse_dsp_event_sequencer_get_capacity':
        'The most events stored over all sequences, fixed at construction.',
    'yse_dsp_event_sequencer_get_fired_capacity':
        'The most events one 128-sample block fires, fixed at construction; '
        'more are missed ([missed]).',
    'yse_dsp_event_sequencer_get_selected':
        'The sequence played and recorded into ([select]); 0 by default.',
    'yse_dsp_event_sequencer_get_event_sequence':
        'The sequence of stored event [index] (0 .. [size] - 1, sorted by '
        'sequence, phase and the order they were stored); 0 past the end.',
    'yse_dsp_event_sequencer_get_event_phase':
        'The phase of stored event [index]; 0 past the end.',
    'yse_dsp_event_sequencer_get_event_length':
        'The length in bytes of the text of stored event [index]; 0 past the '
        'end.',
    'yse_dsp_event_sequencer_get_fired':
        'How many events the last process call fired.',
    'yse_dsp_updown_set_up':
        'The rise time in milliseconds; 10 by default, below 0 is instant.',
    'yse_dsp_updown_set_down':
        'The fall time in milliseconds; 10 by default, below 0 is instant.',
    'yse_dsp_shape_envelope_get_capacity':
        'The most breakpoints, fixed at construction.',
    'yse_dsp_shape_envelope_get_count':
        'The breakpoints of the playing envelope.',
    'yse_dsp_shape_envelope_get_initial':
        'The initial value of the playing envelope.',
    'yse_dsp_shape_envelope_get_value':
        'The value of breakpoint [point]; 0 past the count.',
    'yse_dsp_shape_envelope_get_time':
        'The time (ms) of breakpoint [point]; 0 past the count.',
    'yse_dsp_shape_envelope_get_curve':
        'The curve (-1 .. 1) of breakpoint [point]; 0 past the count.',
    'yse_dsp_triggered_ramp_set_start':
        'The value the ramp starts from; 0 by default.',
    'yse_dsp_triggered_ramp_set_end':
        'The value the ramp ends on; 1 by default.',
  },
);

/// yse_dsp_phasor_toolkit.h.
const phasorToolkit = DspCategory(
  header: 'yse_dsp_phasor_toolkit.h',
  library: 'dsp_phasor_toolkit.dart',
  classes: {
    'phasor_rate': 'PhasorRate',
    'phasor_subdiv': 'PhasorSubdiv',
    'phasor_step_div': 'PhasorStepDiv',
    'phasor_swing': 'PhasorSwing',
    'phasor_twist': 'PhasorTwist',
    'phasor_where': 'PhasorWhere',
    'phasor_what': 'PhasorWhat',
    'step_counter': 'StepCounter',
    'step_function': 'StepFunction',
    'sample_hold_memory': 'SampleHoldMemory',
    'signal_stash': 'SignalStash',
    'snowfall': 'Snowfall',
    'beat_span': 'BeatSpan',
    'clock_follower': 'ClockFollower',
  },
  bools: {'yse_dsp_clock_follower_get_tempo_changed'},
  optionalOutputs: {
    'yse_dsp_phasor_subdiv_process': {'index_out'},
    'yse_dsp_phasor_step_div_process': {'index_out'},
    'yse_dsp_phasor_step_div_process_free': {'index_out'},
    'yse_dsp_phasor_where_process': {'remaining_out'},
    'yse_dsp_step_counter_process': {'counts_out', 'steps_out'},
  },
  droppedResults: {
    'yse_dsp_phasor_subdiv_set_prob',
    'yse_dsp_phasor_step_div_set_pattern',
    'yse_dsp_phasor_step_div_set_onsets',
    'yse_dsp_phasor_what_set_matches',
    'yse_dsp_step_counter_set_sequence',
    'yse_dsp_step_function_set_pattern',
    'yse_dsp_step_function_set_curve_pattern',
    'yse_dsp_sample_hold_memory_load',
    'yse_dsp_signal_stash_load',
  },
  docs: {
    'yse_dsp_phasor_subdiv_set_div':
        'The number of subdivisions, 1 .. 16384; 1 by default. Reads the last '
        'one set, landed or not.',
    'yse_dsp_phasor_subdiv_set_prob':
        'Sets the probability pattern: the chance, 0 .. 1, that each step '
        'plays. An empty list clears it.',
    'yse_dsp_phasor_subdiv_get_pattern_length':
        'The steps in the duration pattern ([setPattern]).',
    'yse_dsp_phasor_subdiv_get_prob_length':
        'The steps in the probability pattern ([setProb]).',
    'yse_dsp_phasor_subdiv_set_lock_prob':
        'Whether there is one probability per duration step rather than one '
        'per subdivision unit; off by default.',
    'yse_dsp_phasor_subdiv_set_silent_mode':
        'The index a sub-ramp that does not play reports; '
        '[SubdivSilent.hold] by default.',
    'yse_dsp_phasor_subdiv_set_sync_update':
        'When a new subdivision or duration pattern lands; '
        '[SubdivUpdate.now] by default.',
    'yse_dsp_phasor_subdiv_process':
        '[indexOut] gets the number of the step playing (-1 for a silent step '
        'in [SubdivSilent.minusOne]).',
    'yse_dsp_phasor_step_div_set_pattern':
        'Sets the step times as they are. An empty list clears them.',
    'yse_dsp_phasor_step_div_set_onsets':
        'Sets the step times from the moments the steps end. An empty list '
        'clears them.',
    'yse_dsp_phasor_step_div_get_pattern_length':
        'The number of steps in the last pattern set, landed or not.',
    'yse_dsp_phasor_step_div_get_time':
        'Time [index] of the last pattern set; 0 past the end.',
    'yse_dsp_phasor_step_div_process':
        'Driven by the [phase] ramp. [indexOut] gets the number of the step '
        'playing.',
    'yse_dsp_phasor_step_div_process_free':
        'Free running, in milliseconds. A length that is not a multiple of '
        '128 ends with per-sample steps, identical to a block\'s. [indexOut] '
        'gets the number of the step playing.',
    'yse_dsp_phasor_where_process':
        'The output is the time elapsed in the cycle in milliseconds; '
        '[remainingOut] gets the time left of it.',
    'yse_dsp_phasor_what_set_matches':
        'Sets the phase values, each wrapped into 0 .. 1, at most 64. An '
        'empty list clears them.',
    'yse_dsp_step_counter_set_sequence':
        'Sets the counts, each rounded to a whole number of at least 1, at '
        'most 64. An empty list clears them.',
    'yse_dsp_step_counter_set_start_mode':
        'Whether the first jump after a start or a reset gives an impulse '
        '(the default) rather than being the first counted.',
    'yse_dsp_step_counter_process':
        'The output is 1 on an impulse, else 0. [countsOut] gets the count of '
        'the step playing and [stepsOut] its index in the sequence.',
    'yse_dsp_step_function_set_pattern':
        'Sets the breakpoint values, at most 64; the curves are kept. An '
        'empty list clears them.',
    'yse_dsp_step_function_set_curve_pattern':
        'Sets one curve per step, -1 .. 1 (0 linear); steps past the list are '
        'linear.',
    'yse_dsp_step_function_process_signal':
        'Takes the step from [step] (rounded down, wrapped into the pattern) '
        'instead of counting the wraps of [phase].',
    'yse_dsp_step_function_process_sample_signal':
        'Takes the step from [step] (rounded down, wrapped into the pattern) '
        'instead of counting the wraps of [phase].',
    'yse_dsp_sample_hold_memory_set_sample_level':
        'Sets the level of the sample trigger; 0.5 by default.',
    'yse_dsp_sample_hold_memory_set_advance_level':
        'Sets the level of the advance trigger; 0.5 by default.',
    'yse_dsp_sample_hold_memory_seed':
        'Seeds the random source of [MemoryDirection.random] and '
        '[MemoryDirection.urn].',
    'yse_dsp_sample_hold_memory_load':
        'Fills the memory with the finite [values] (up to the capacity) and '
        'sets the size to their number.',
    'yse_dsp_sample_hold_memory_get_write_position':
        'The place the next sample is written to.',
    'yse_dsp_sample_hold_memory_get_read_position':
        'The place the output reads.',
    'yse_dsp_signal_stash_set_sample_level':
        'Sets the level of the sample trigger; 0.5 by default.',
    'yse_dsp_signal_stash_set_advance_level':
        'Sets the level of the advance trigger; 0.5 by default.',
    'yse_dsp_signal_stash_set_sample_trigger_mode':
        'Sets when the sample trigger fires; [StashTrigger.ascending] by '
        'default.',
    'yse_dsp_signal_stash_set_advance_trigger_mode':
        'Sets when the advance trigger fires; [StashTrigger.ascending] by '
        'default.',
    'yse_dsp_signal_stash_set_mode':
        'Sets what the output reads; [StashMode.next] by default.',
    'yse_dsp_signal_stash_set_write_mode':
        'Sets where a recording goes; [StashMode.next] by default.',
    'yse_dsp_signal_stash_seed':
        'Seeds the random source of [MemoryDirection.random] and '
        '[MemoryDirection.urn].',
    'yse_dsp_signal_stash_load':
        'Fills the memory with the finite [values] (up to the capacity) and '
        'sets the size to their number.',
    'yse_dsp_signal_stash_get_write_position':
        'The place the next recording is written to.',
    'yse_dsp_signal_stash_get_read_position': 'The place the output reads.',
    'yse_dsp_snowfall_set_dimensions':
        'The number of values (dimensions) of the particle, and of outputs, '
        '1 .. 4 (clamped).',
    'yse_dsp_snowfall_set_direction':
        'Sets the starting velocity of [dimension] in units per second.',
    'yse_dsp_snowfall_set_direction_deviation':
        'Sets the random deviation, either way, of the starting velocity of '
        '[dimension].',
    'yse_dsp_snowfall_set_energy_ramp':
        'Sets how much the input ramp speeds [dimension] up: 0 (the default) '
        'moves at a constant speed, 1 twice as fast at the end of the ramp as '
        'at its start.',
    'yse_dsp_snowfall_set_initial': 'Sets the starting value of [dimension].',
    'yse_dsp_snowfall_set_initial_deviation':
        'Sets the random deviation, either way, of the starting value of '
        '[dimension].',
    'yse_dsp_snowfall_set_minimum':
        'Sets the lower boundary of [dimension] (the bounds may be in either '
        'order).',
    'yse_dsp_snowfall_set_maximum':
        'Sets the upper boundary of [dimension] (the bounds may be in either '
        'order).',
    'yse_dsp_snowfall_set_scale_minimum':
        'Sets the output the lower boundary of [dimension] maps to; 0 by '
        'default.',
    'yse_dsp_snowfall_set_scale_maximum':
        'Sets the output the upper boundary of [dimension] maps to; 1 by '
        'default.',
    'yse_dsp_snowfall_set_squish':
        'Sets the factor a bounce multiplies the velocity of [dimension] by; '
        '1 by default.',
    'yse_dsp_snowfall_set_wander_probability':
        'Sets the probability, 0 .. 1, that [dimension] reverses at an '
        'update.',
    'yse_dsp_snowfall_set_end_value':
        'Sets the output of [dimension] once a particle ends, in '
        '[SnowfallEnd.endValue] mode; 0 by default.',
    'yse_dsp_snowfall_set_interval':
        'Sets the time between trajectory updates in ms; 0 or less makes '
        'none.',
    'yse_dsp_snowfall_set_interval_deviation':
        'Sets the random deviation, either way, of the time between updates, '
        'drawn for each update.',
    'yse_dsp_snowfall_set_boundary_mode':
        'Sets what a dimension does at a boundary; [SnowfallBoundary.bounce] '
        'by default.',
    'yse_dsp_snowfall_set_end_mode':
        'Sets the output once a particle ends; [SnowfallEnd.endValue] by '
        'default.',
    'yse_dsp_snowfall_set_start_mode':
        'Sets where a particle starts; [SnowfallStart.initial] by default.',
    'yse_dsp_snowfall_get_value':
        'The value of [dimension] before scaling; 0 past the dimensions.',
    'yse_dsp_snowfall_get_velocity':
        'The velocity of [dimension] in units per second; 0 past the '
        'dimensions.',
    'yse_dsp_beat_span_read':
        'Takes this block\'s reading: the clock stands at [beat] at the end '
        'of a block of [length] samples (1 .. 128, clamped), at [bpm]. A '
        'reading that is not finite is taken as [lose].',
    'yse_dsp_beat_span_get_start': 'The beat at the block\'s first sample.',
    'yse_dsp_beat_span_get_end':
        'The beat at the block\'s end (the first sample of the next block).',
    'yse_dsp_beat_span_get_step': 'The beats from one sample to the next.',
    'yse_dsp_beat_span_get_at': 'The beat at sample [index] of the block.',
    'yse_dsp_clock_follower_set_offset':
        'The shift of the output, and of the MIDI clock out, as a part of a '
        'beat (wrapped into 0 .. 1); 0 by default.',
    'yse_dsp_clock_follower_set_clock_offset':
        'The shift of the MIDI clock out alone, as a part of a beat (wrapped '
        'into 0 .. 1); 0 by default.',
    'yse_dsp_clock_follower_set_ppq':
        'Ticks per beat, in and out, 1 .. 192; 24 by default. A change '
        'forgets the ticks received so far.',
    'yse_dsp_clock_follower_start':
        'Restarts the ramp from 0 and runs it; ignored while following a '
        'clock.',
    'yse_dsp_clock_follower_stop':
        'Holds the ramp where it is; ignored while following a clock.',
    'yse_dsp_clock_follower_is_running': 'Whether the ramp runs.',
    'yse_dsp_clock_follower_midi':
        'One MIDI byte, at the first sample of the next process call: 248 '
        'tick, 250 start, 251 continue, 252 stop; anything else is ignored.',
    'yse_dsp_clock_follower_is_following':
        'Whether a [processSpan] call has made it follow a beat clock; it '
        'does so until [reset].',
    'yse_dsp_clock_follower_get_taps':
        'The taps the last process call took, the [tap] calls made before it '
        'included.',
    'yse_dsp_clock_follower_get_clicks':
        'The clicks the last process call found in its click track.',
    'yse_dsp_clock_follower_get_ticks':
        'The MIDI ticks the last process call received.',
    'yse_dsp_clock_follower_get_tempo_changed':
        'Whether the tempo changed during the last process call.',
    'yse_dsp_clock_follower_reset':
        'Starts over at [bpm] (NaN: the default 120): the ramp at 0 and '
        'running, no taps, clicks or ticks remembered, not following a clock, '
        'nothing to report. [offset], [clockOffset] and [ppq] are kept.',
    'yse_dsp_clock_follower_set_tempo':
        'The tempo in BPM, held to 1 .. 1000; 120 by default. Setting it is '
        'ignored while following a clock.',
    'yse_dsp_phasor_step_div_is_running':
        'Free running: whether a sequence plays.',
    'yse_dsp_phasor_swing_set_swing':
        'The share of the cycle the first ramp takes, clamped to 0.15 .. '
        '0.85; 0.5 by default. Reads the last one set, landed or not.',
    'yse_dsp_phasor_twist_set_curve':
        'The curvature, -1 .. 1; 0 (linear) by default. Reads the last one '
        'set, landed or not.',
    'yse_dsp_sample_hold_memory_set_max_size':
        'The capacity: the most places [size] may use. Setting it (at least '
        '1) clears the memory and allocates, so set it off a real-time loop; '
        'if the allocation fails nothing changes.',
    'yse_dsp_signal_stash_set_max_size':
        'The capacity: the most places [size] may use. Setting it (at least '
        '1) clears the memory and allocates, so set it off a real-time loop; '
        'if the allocation fails nothing changes.',
  },
  handWritten: {
    // An int pattern.
    'yse_dsp_phasor_subdiv_set_pattern',
    // Lists of pairs or triples.
    'yse_dsp_phasor_step_div_set_breakpoints',
    'yse_dsp_step_function_set_breakpoints',
    // Per-sample calls with a second output: records.
    'yse_dsp_phasor_subdiv_process_sample',
    'yse_dsp_phasor_step_div_process_sample',
    'yse_dsp_phasor_step_div_process_free_sample',
    'yse_dsp_phasor_where_process_sample',
    'yse_dsp_step_counter_process_sample',
    // Gathered clock bytes.
    'yse_dsp_clock_follower_get_clock_bytes',
  },
);

/// yse_dsp_operators.h.
const operators = DspCategory(
  header: 'yse_dsp_operators.h',
  library: 'dsp_operators.dart',
  classes: {
    'accumulator': 'Accumulator',
    'reverse_subtract': 'ReverseSubtract',
    'reverse_divide': 'ReverseDivide',
    'modulo': 'Modulo',
    'bitwise': 'Bitwise',
    'bitnot': 'Bitnot',
    'bitshift': 'Bitshift',
    'bitsafe': 'Bitsafe',
    'compare': 'Compare',
    'minimum': 'Minimum',
    'maximum': 'Maximum',
    'degrade': 'Degrade',
    'delta': 'Delta',
    'downsample': 'Downsample',
    'fold': 'Fold',
    'overdrive': 'Overdrive',
    'cart_to_polar': 'CartToPolar',
    'polar_to_cart': 'PolarToCart',
    'phase_wrap': 'PhaseWrap',
    'round': 'Round',
    'trunc': 'Trunc',
    'scale': 'Scale',
    'trig': 'Trig',
    'arc_tangent2': 'ArcTangent2',
    'amp_to_db': 'AmpToDb',
    'db_to_amp': 'DbToAmp',
    'ms_to_samples': 'MsToSamples',
    'samples_to_ms': 'SamplesToMs',
  },
  names: {'yse_dsp_compare_get_operator': 'op'},
  bools: {'yse_dsp_round_get_nearest'},
  optionalOutputs: {
    'yse_dsp_cart_to_polar_process': {'magnitude', 'phase'},
    'yse_dsp_cart_to_polar_process_signal': {'magnitude', 'phase'},
    'yse_dsp_polar_to_cart_process': {'re', 'im'},
    'yse_dsp_polar_to_cart_process_signal': {'re', 'im'},
  },
  handWritten: {
    // A sum and a remembered sample set and read: hand-written as
    // properties.
    'yse_dsp_accumulator_set',
    'yse_dsp_accumulator_get_sum',
    'yse_dsp_delta_set',
    'yse_dsp_delta_get_previous',
  },
  docs: {
    'yse_dsp_accumulator_reset': 'Sets the sum to 0.',
    'yse_dsp_accumulator_process_sample_reset':
        'A [reset] that is not 0 sets the sum to 0 first, so the output is '
        '[input].',
    'yse_dsp_accumulator_process_reset':
        'The sum is set to 0 before every sample where [reset] is not 0.',
    'yse_dsp_bitwise_set_op': 'The operation; [BitwiseOp.and] by default.',
    'yse_dsp_bitwise_set_mask':
        'The 32 bits [process] works against, used as they are in every '
        'mode; 0 by default.',
    'yse_dsp_bitwise_set_mode':
        'How the operands are read; [BitMode.bits] by default.',
    'yse_dsp_bitwise_process': 'Works against [mask].',
    'yse_dsp_bitwise_process_signal':
        'Works against [right] sample by sample, read with the right half of '
        '[mode].',
    'yse_dsp_bitnot_set_mode':
        'How the samples are read; [BitMode.bits] by default. Only the left '
        'half counts: [BitMode.bitsInteger] acts as [BitMode.bits] and '
        '[BitMode.integerBits] as [BitMode.integer].',
    'yse_dsp_bitshift_set_shift':
        'The shift in bits: a positive one moves bits left (toward the sign '
        'bit), a negative one right; 0 by default.',
    'yse_dsp_bitshift_set_mode':
        'How the samples are read; [BitMode.bits] by default. Only the left '
        'half counts: [BitMode.bitsInteger] acts as [BitMode.bits] and '
        '[BitMode.integerBits] as [BitMode.integer].',
    'yse_dsp_bitsafe_process':
        'NaN and infinity become 0; every other sample passes bit for bit.',
    'yse_dsp_compare_set_operator':
        'The comparison, read as `input op right`; [CompareOp.equal] by '
        'default.',
    'yse_dsp_compare_set_fuzzy':
        'The equality tolerance: samples this close count as equal for '
        '[CompareOp.equal], [CompareOp.notEqual], [CompareOp.greaterEqual] '
        'and [CompareOp.lessEqual]; 0 (exact) by default. A negative value '
        'is taken as 0.',
    'yse_dsp_degrade_set_ratio':
        'The fraction of the sample rate at which the input is taken, clamped '
        'to 0 .. 1: 1 (the default) takes every sample, 0.5 every second '
        'one, 0 holds the last one for good. NaN is ignored.',
    'yse_dsp_degrade_set_bits':
        'The bits the output is quantized to, clamped to 1 .. 24; 24 by '
        'default. With b bits the output is `floor(held * q) / q` for '
        '`q = 2^(b - 1)`; nothing is clipped.',
    'yse_dsp_degrade_reset':
        'Sets the held sample to 0 and makes the next sample a take; the '
        'settings stay.',
    'yse_dsp_degrade_process_signal':
        'The last values read stay as [ratio] and [bits]; a fractional '
        'number of bits is truncated.',
    'yse_dsp_delta_reset':
        'Sets the remembered sample to 0, as after construction.',
    'yse_dsp_downsample_set_period':
        'The samples each take is held, at least 1 (a shorter period is '
        'raised to it); 1 by default. A fractional period takes at uneven '
        'distances whose average is exact. NaN is ignored.',
    'yse_dsp_downsample_reset':
        'Sets the held sample to 0 and makes the next sample a take; the '
        'period stays.',
    'yse_dsp_downsample_get_held': 'The sample last taken.',
    'yse_dsp_downsample_process_signal':
        'The last period read stays as [period].',
    'yse_dsp_fold_set_mode':
        'What happens to a sample outside the range; [FoldMode.fold] by '
        'default.',
    'yse_dsp_fold_set_low':
        'The lower limit; 0 by default. A limit that is not finite is '
        'ignored; the limits may be in either order.',
    'yse_dsp_fold_set_high':
        'The upper limit; 1 by default. A limit that is not finite is '
        'ignored; the limits may be in either order.',
    'yse_dsp_fold_set_range':
        'Sets [low] and [high] in one call; a limit that is not finite is '
        'ignored.',
    'yse_dsp_fold_process_signal':
        'The last limits read stay as [low] and [high].',
    'yse_dsp_overdrive_set_drive':
        'The drive factor: 1 (the default) is linear, above 1 amplifies small '
        'samples and rounds the peaks off (the usual range is 1 to 10), '
        'below 1 bends the curve the other way. Not finite: ignored.',
    'yse_dsp_overdrive_process_signal': 'The last drive read stays as [drive].',
    'yse_dsp_round_set_step':
        'The step the samples are rounded to a multiple of; its sign is '
        'ignored, and 0 passes the signal through.',
    'yse_dsp_round_set_nearest':
        'Whether a sample rounds to the nearest multiple (halfway away from '
        'zero) rather than down.',
    'yse_dsp_round_process': 'Rounds against [step].',
    'yse_dsp_round_process_signal':
        'Rounds against [step] sample by sample; the [step] property keeps '
        'the step that was set.',
    'yse_dsp_scale_set_mode':
        'The mapping formula; [ScaleMode.modern] by default.',
    'yse_dsp_scale_set_in_low':
        'The input value that maps to [outLow]; 0 by default. Not finite: '
        'ignored.',
    'yse_dsp_scale_set_in_high':
        'The input value that maps to [outHigh]; 1 by default. Not finite: '
        'ignored.',
    'yse_dsp_scale_set_out_low':
        'The output for [inLow]; 0 by default. Not finite: ignored.',
    'yse_dsp_scale_set_out_high':
        'The output for [inHigh]; 1 by default. Not finite: ignored.',
    'yse_dsp_scale_set_exponent':
        'The curve: a power in [ScaleMode.modern] and '
        '[ScaleMode.modernInverse], a base in [ScaleMode.classic]; 1 (a '
        'straight line) by default. Not finite: ignored.',
    'yse_dsp_scale_set_in_range': 'Sets [inLow] and [inHigh] in one call.',
    'yse_dsp_scale_set_out_range': 'Sets [outLow] and [outHigh] in one call.',
    'yse_dsp_scale_process_signal':
        'Reads every setting per sample; the last values read stay as the '
        'settings.',
    'yse_dsp_trig_set_function': 'The function; [TrigFunction.cos] by default.',
  },
);

/// yse_dsp_analysis.h.
const analysis = DspCategory(
  header: 'yse_dsp_analysis.h',
  library: 'dsp_analysis.dart',
  classes: {
    'direction': 'Direction',
    'edge_detector': 'EdgeDetector',
    'schmitt_trigger': 'SchmittTrigger',
    'spike_detector': 'SpikeDetector',
    'zero_crossing': 'ZeroCrossing',
    'peak_tracker': 'PeakTracker',
    'moving_average': 'MovingAverage',
    'min_max': 'MinMax',
    'loudness_meter': 'LoudnessMeter',
    'pitch_tracker': 'PitchTracker',
    'sample_capture': 'SampleCapture',
    'level_meter': 'LevelMeter',
    'scope_capture': 'ScopeCapture',
    'spectrum_analyzer': 'SpectrumAnalyzer',
    'plot_data': 'PlotData',
  },
  names: {
    'yse_dsp_edge_detector_set': 'setHigh',
    'yse_dsp_schmitt_trigger_set': 'setOn',
    'yse_dsp_level_meter_set': 'setLevel',
    'yse_dsp_level_meter_set_db': 'setLevelDb',
  },
  bools: {
    'yse_dsp_edge_detector_set',
    'yse_dsp_spike_detector_process_sample',
    'yse_dsp_zero_crossing_process_sample',
    'yse_dsp_peak_tracker_process_sample',
    'yse_dsp_level_meter_process_sample',
    'yse_dsp_plot_data_publish',
  },
  optionalOutputs: {
    'yse_dsp_min_max_process': {'minimum', 'maximum'},
    'yse_dsp_min_max_process_reset': {'minimum', 'maximum'},
  },
  handWritten: {
    // A remembered sample set and read: hand-written as a property.
    'yse_dsp_direction_set',
    'yse_dsp_direction_get_previous',
    // The plot first.
    'yse_dsp_plot_data_process',
  },
  unwrapped: {
    'yse_dsp_plot_data_process_buffer':
        'takes a sample reader, which arrives with the sample buffers (#123)',
  },
  docs: {
    'yse_dsp_direction_process_sample':
        'Returns 1 when [input] is above the previous input, -1 when below it '
        'and 0 otherwise.',
    'yse_dsp_direction_reset': 'Sets the remembered sample to 0.',
    'yse_dsp_edge_detector_process_sample':
        'Returns 1 when [input] is a rise (non-zero after zero), -1 when it '
        'is a fall and 0 otherwise.',
    'yse_dsp_edge_detector_is_high': 'Whether the remembered sample is not 0.',
    'yse_dsp_edge_detector_set':
        'Sets the remembered state, high (non-zero) or not, and clears the '
        'reports.',
    'yse_dsp_edge_detector_reset':
        'Sets the remembered sample to 0 and clears the reports.',
    'yse_dsp_schmitt_trigger_set_low':
        'The low (reset) threshold: the output goes to 0 when the input falls '
        'below it; 0 by default. NaN is ignored.',
    'yse_dsp_schmitt_trigger_set_high':
        'The high (set) threshold: the output goes to 1 when the input rises '
        'above it; 0 by default. NaN is ignored.',
    'yse_dsp_schmitt_trigger_set': 'Sets the output state.',
    'yse_dsp_schmitt_trigger_reset': 'Sets the output to 0.',
    'yse_dsp_schmitt_trigger_is_on': 'Whether the output is 1.',
    'yse_dsp_schmitt_trigger_process_signal':
        'The last thresholds read stay as [low] and [high].',
    'yse_dsp_spike_detector_process_sample':
        'Returns whether [input] is a reported rise; its interval is then '
        '[lastInterval].',
    'yse_dsp_spike_detector_get_spikes':
        'The reported rises in the last process call.',
    'yse_dsp_spike_detector_set_refractory':
        'The refractory period in ms: a rise sooner than this after the last '
        'reported one is not reported; 0 by default. Negative or NaN is 0.',
    'yse_dsp_spike_detector_reset':
        'Forgets the past rises and clears the reports.',
    'yse_dsp_zero_crossing_process_sample':
        'Returns whether [input] is a zero crossing.',
    'yse_dsp_zero_crossing_set_volume':
        'The level of the click on each crossing; 1 by default. NaN is 0.',
    'yse_dsp_zero_crossing_reset':
        'Forgets the previous sample and clears the reports.',
    'yse_dsp_peak_tracker_process_sample':
        'Returns whether an interval report falls on [input]; its peak is '
        'then [lastReport].',
    'yse_dsp_peak_tracker_get_last_report':
        'The most recent report, from [take] or an interval; 0 before the '
        'first.',
    'yse_dsp_peak_tracker_set_signed':
        'Whether the peak keeps its sample\'s sign rather than being a '
        'magnitude; off by default.',
    'yse_dsp_peak_tracker_reset':
        'Starts a new window and forgets the last report and the reports.',
    'yse_dsp_moving_average_get_capacity':
        'The longest window in samples, fixed at construction.',
    'yse_dsp_moving_average_set_mode':
        'What is averaged; [AverageMode.bipolar] by default.',
    'yse_dsp_moving_average_accumulate':
        'Feeds the samples to the accumulation only: they count toward the '
        'next [take], but the window and [value] do not see them.',
    'yse_dsp_moving_average_get_accumulated':
        'The average, in the current mode, of every sample since the last '
        '[take], without starting over; 0 when there is none.',
    'yse_dsp_moving_average_get_accumulated_samples':
        'The number of samples since the last [take].',
    'yse_dsp_moving_average_take':
        'Returns [accumulated] and starts a new accumulation.',
    'yse_dsp_moving_average_reset':
        'Back to silence: forgets every sample, the accumulation too. The '
        'length, the mode and the capacity stay.',
    'yse_dsp_min_max_process_sample': 'Updates [minimum] and [maximum].',
    'yse_dsp_min_max_process_sample_reset':
        'Updates [minimum] and [maximum]; a [reset] that is not 0 (and not '
        'NaN) starts over at [input].',
    'yse_dsp_sample_capture_process_sample': 'Stores it.',
    'yse_dsp_min_max_process':
        '[minimum] and [maximum] get the minimum and maximum after each '
        'sample.',
    'yse_dsp_min_max_process_reset':
        'Starts over at every sample where [reset] is not 0. [minimum] and '
        '[maximum] get the minimum and maximum after each sample.',
    'yse_dsp_min_max_get_minimum': 'The smallest sample since the last reset.',
    'yse_dsp_min_max_get_maximum': 'The largest sample since the last reset.',
    'yse_dsp_min_max_is_empty':
        'Whether no sample has been tracked since the last reset.',
    'yse_dsp_min_max_reset': 'Starts over, with no sample tracked.',
    'yse_dsp_loudness_meter_get_channels':
        'The channels measured, fixed at construction.',
    'yse_dsp_loudness_meter_set_weight':
        'The weight of [channel] (from 0); 1 by default. A weight below 0 or '
        'not finite, or a channel out of range, is ignored when setting; out '
        'of range reads 0.',
    'yse_dsp_loudness_meter_process':
        'Measures [input] as channel 0; every other channel reads as silence.',
    'yse_dsp_loudness_meter_get_reports':
        'The interval periods ([interval]) that ended in the last process '
        'call.',
    'yse_dsp_loudness_meter_get_momentary':
        'The momentary loudness (the last 400 ms) in LUFS.',
    'yse_dsp_loudness_meter_get_short_term':
        'The short-term loudness (the last 3 s) in LUFS.',
    'yse_dsp_loudness_meter_get_max_momentary':
        'The highest momentary loudness since the last reset, in LUFS.',
    'yse_dsp_loudness_meter_get_max_short_term':
        'The highest short-term loudness since the last reset, in LUFS.',
    'yse_dsp_loudness_meter_get_integrated':
        'The gated integrated loudness since the last reset, in LUFS; -200 '
        'while no block has passed the gates.',
    'yse_dsp_loudness_meter_get_peak':
        'The sample peak in dBFS of [channel] counted from 1, or with 0 (or '
        'a channel out of range) the highest of all channels.',
    'yse_dsp_loudness_meter_get_true_peak':
        'The true peak in dBTP of [channel] counted from 1, or with 0 (or a '
        'channel out of range) the highest of all channels.',
    'yse_dsp_loudness_meter_set_interval':
        'The reporting interval in ms ([reports]); 0 (the default), a '
        'negative value or NaN turns it off.',
    'yse_dsp_loudness_meter_reset':
        'Starts over: clears the windows, the integrated loudness, the '
        'loudness range, the maxima and the peaks. The weights, the interval '
        'and the filter memory stay.',
    'yse_dsp_pitch_tracker_set_size':
        'The analysis buffer in samples, rounded down to a power of two '
        'within 128 .. 4096; 2048 by default. The lowest pitch a size finds '
        'is the sample rate over `size / 2 - 1`.',
    'yse_dsp_pitch_tracker_set_period':
        'The time between analyses in samples, within 16 .. 4096; 512 by '
        'default.',
    'yse_dsp_pitch_tracker_set_min_frequency':
        'The lowest pitch reported, in Hz; 40 by default. A value at or '
        'below 0, or not finite, is ignored.',
    'yse_dsp_pitch_tracker_set_max_frequency':
        'The highest pitch reported, in Hz; 4000 by default. A value at or '
        'below 0, or not finite, is ignored.',
    'yse_dsp_pitch_tracker_set_threshold':
        'The gate: an analysis whose peak amplitude is below this reports '
        'nothing; 0.01 by default. Below 0 is 0.',
    'yse_dsp_pitch_tracker_set_tolerance':
        'How strict the analysis is about what counts as periodic, 0 .. 1 '
        '(lower is stricter); 0.15 by default.',
    'yse_dsp_pitch_tracker_set_onset_amplitude':
        'The peak amplitude whose crossing from below is an onset; 0.1 by '
        'default, 0 turns amplitude onsets off.',
    'yse_dsp_pitch_tracker_set_onset_pitch':
        'The distance in semitones from the current note\'s pitch that is an '
        'onset; 1 by default, 0 turns pitch onsets off.',
    'yse_dsp_pitch_tracker_set_onset_period':
        'The shortest time between two onsets in samples; 2048 by default.',
    'yse_dsp_pitch_tracker_process':
        'An analysis runs every [period] samples; [analyses] then says how '
        'many ran in this call.',
    'yse_dsp_pitch_tracker_get_analyses':
        'The analyses the last process call ran.',
    'yse_dsp_pitch_tracker_get_reports':
        'The analyses of the last process call that passed the gate '
        '([threshold]).',
    'yse_dsp_pitch_tracker_get_pitches':
        'The analyses of the last process call that found a pitch.',
    'yse_dsp_pitch_tracker_get_onsets':
        'The onsets the last process call found.',
    'yse_dsp_pitch_tracker_get_clarity':
        'How periodic the last pitch found was: 0 .. 1, 1 the clearest.',
    'yse_dsp_pitch_tracker_get_amplitude':
        'The peak amplitude of the last analysis that passed the gate; 0 '
        'before any.',
    'yse_dsp_pitch_tracker_get_onset_frequency':
        'The pitch at the last onset in Hz; 0 when it had none.',
    'yse_dsp_pitch_tracker_get_onset_peak':
        'The peak amplitude at the last onset.',
    'yse_dsp_pitch_tracker_get_latency':
        'How far the centre of the analysis buffer lies behind the sample '
        'that completes it: [size] / 2 samples.',
    'yse_dsp_pitch_tracker_reset':
        'Starts over: silence in the history, the next analysis a whole '
        'period away, no values, no current note. The settings stay.',
    'yse_dsp_sample_capture_set_mode':
        'Which samples a full store keeps; [CaptureMode.last] by default. '
        'Setting it keeps what is stored.',
    'yse_dsp_sample_capture_process':
        'Stores every sample, or those at [indices] of each 128-sample '
        'block.',
    'yse_dsp_sample_capture_get_size':
        'How many samples are held, at most [capacity].',
    'yse_dsp_sample_capture_get_capacity':
        'How many samples the store holds when full, fixed at construction.',
    'yse_dsp_sample_capture_is_full':
        'Whether [size] has reached [capacity]. In [CaptureMode.first] the '
        'store then ignores new samples.',
    'yse_dsp_sample_capture_get_sample':
        'Held sample [index], 0 the oldest; 0 past [size].',
    'yse_dsp_sample_capture_get_samples': 'The held samples, oldest first.',
    'yse_dsp_sample_capture_clear':
        'Empties the store; the capacity, the mode and the indices stay.',
    'yse_dsp_level_meter_process_sample':
        'Returns whether a window ends on [input].',
    'yse_dsp_level_meter_process':
        '[reports] then says how many windows ended in it.',
    'yse_dsp_level_meter_set':
        'Shows [amplitude] now, as if a window with that value had just '
        'ended: it goes through the ballistics and the hold, and turns the '
        'clip indicator on above 1. NaN is ignored.',
    'yse_dsp_level_meter_set_db':
        'As [setLevel], from a reading in dB, the offset included.',
    'yse_dsp_level_meter_get_level':
        'The level after the ballistics, as an amplitude.',
    'yse_dsp_level_meter_get_level_db':
        'The level in dB, the offset included; -200 for silence.',
    'yse_dsp_level_meter_get_peak_hold': 'The held peak, as an amplitude.',
    'yse_dsp_level_meter_get_peak_hold_db':
        'The held peak in dB, the offset included; -200 for silence.',
    'yse_dsp_level_meter_is_clipped':
        'Whether a sample above 1 in magnitude came by since the last '
        '[clear].',
    'yse_dsp_level_meter_reset':
        'Back to silence: the level, the hold, the clip indicator and the '
        'window being measured. The settings stay.',
    'yse_dsp_level_meter_set_detector':
        'What one window is worth; [LevelDetector.peak] by default. Applies '
        'from the next window end.',
    'yse_dsp_level_meter_set_interval':
        'The update interval, the length of a window, in ms; 20 by default. '
        'Below one sample is one sample; NaN is ignored.',
    'yse_dsp_level_meter_set_attack':
        'The attack time in ms, the time constant of a rising level; 0 '
        '(jump) by default. Negative or NaN is 0.',
    'yse_dsp_level_meter_set_release':
        'The release time in ms, the time constant of a falling level; 0 '
        '(jump) by default. Negative or NaN is 0.',
    'yse_dsp_level_meter_set_hold':
        'How long the held peak stays, in ms; 0 (the held peak is the level) '
        'by default. Negative or NaN is 0.',
    'yse_dsp_level_meter_set_offset':
        'The reference level in dBFS that reads 0 dB; 0 by default.',
    'yse_dsp_scope_capture_set_size':
        'The points a trace has, clamped to 2 .. [capacity]; 128 (or the '
        'capacity when that is smaller) by default. A change drops the trace '
        'being captured.',
    'yse_dsp_scope_capture_set_period':
        'The samples a point stands for, clamped to 2 .. 8192; 256 by '
        'default. A change drops the trace being captured.',
    'yse_dsp_scope_capture_set_delay':
        'The wait between the end of a trace and the trigger, in ms; 0 by '
        'default. Below 0 is 0; NaN is ignored.',
    'yse_dsp_scope_capture_set_trigger':
        'When a new trace starts after the delay; [ScopeTrigger.none] by '
        'default.',
    'yse_dsp_scope_capture_set_level':
        'The level [ScopeTrigger.up] and [ScopeTrigger.down] watch for. NaN '
        'is ignored.',
    'yse_dsp_scope_capture_get_capacity':
        'The most points a trace has, fixed at construction.',
    'yse_dsp_scope_capture_process': 'Captures the samples as waveform points.',
    'yse_dsp_scope_capture_process_xy': 'Captures [x] and [y] as X/Y points.',
    'yse_dsp_scope_capture_restart':
        'Drops the trace being captured; the next one starts from the '
        'trigger, without the delay. Finished traces stay.',
    'yse_dsp_scope_capture_get_traces': 'How many traces have finished.',
    'yse_dsp_spectrum_analyzer_set_size':
        'The FFT size: the power of two at or above the value set, 16 .. '
        '[capacity]; 4096 (or the capacity when that is smaller) by default. '
        'Applies from the next frame.',
    'yse_dsp_spectrum_analyzer_set_interval':
        'The update interval in ms, held to 10 .. 2000; 20 by default. NaN '
        'is ignored.',
    'yse_dsp_spectrum_analyzer_set_mode':
        'What the bins hold; [SpectrumMode.amplitude] by default. Applies '
        'from the next frame.',
    'yse_dsp_spectrum_analyzer_get_capacity':
        'The largest FFT size, fixed at construction.',
    'yse_dsp_spectrum_analyzer_process':
        'Finishes a frame at every [interval].',
    'yse_dsp_spectrum_analyzer_reset':
        'Forgets the samples taken in and starts the interval again. '
        'Finished frames stay.',
    'yse_dsp_spectrum_analyzer_get_frames': 'How many frames have finished.',
    'yse_dsp_plot_data_get_plots': 'The subplots, fixed at construction.',
    'yse_dsp_plot_data_get_capacity':
        'The most values a subplot stores, fixed at construction.'
        'thread.',
    'yse_dsp_plot_data_set_points':
        'The values each subplot shows, clamped to 1 .. [capacity]; 4 (or '
        'the capacity when that is smaller) by default.',
    'yse_dsp_plot_data_set_frame_size':
        'The samples a signal frame ([process]) takes in; 0 (the default) is '
        '[points].',
    'yse_dsp_plot_data_set_frame_rate':
        'The signal frames a second, 0.1 .. 1000; 15 by default. NaN is '
        'ignored.',
    'yse_dsp_plot_data_get_value':
        'Stored value [index] of subplot [plot], unfiltered; 0 outside the '
        'plot.',
    'yse_dsp_plot_data_set_domain':
        'Sets the horizontal axis of subplot [plot]; NaN leaves an end as it '
        'is.',
    'yse_dsp_plot_data_set_range':
        'Sets the vertical axis of subplot [plot]; NaN leaves an end as it '
        'is.',
    'yse_dsp_plot_data_set_x_origin':
        'Where the vertical axis of subplot [plot] crosses the horizontal '
        'one.',
    'yse_dsp_plot_data_set_y_origin':
        'Where the horizontal axis of subplot [plot] crosses the vertical '
        'one.',
    'yse_dsp_plot_data_set_filter':
        'Whether subplot [plot] shows its values as they are or in decibels; '
        '[PlotFilter.none] by default.',
    'yse_dsp_plot_data_set_region':
        'Sets the part of a sample buffer subplot [plot] shows: [channel] '
        'from [startMs], up to [endMs] when that is past the start, else to '
        'the end of the buffer, at the buffer\'s own rate.',
    'yse_dsp_plot_data_get_region_channel':
        'The buffer channel subplot [plot] shows ([setRegion]).',
    'yse_dsp_plot_data_get_region_start':
        'Where in the buffer subplot [plot] starts, in ms ([setRegion]).',
    'yse_dsp_plot_data_get_region_end':
        'Where in the buffer subplot [plot] ends, in ms ([setRegion]).',
    'yse_dsp_plot_data_restart':
        'Drops the signal frame of subplot [plot] being collected.',
    'yse_dsp_plot_data_publish':
        'Publishes the subplots for [acquire] when anything changed since the '
        'last publish; returns whether it did.',
    'yse_dsp_plot_data_get_frames': 'How many frames have been published.',
  },
);
