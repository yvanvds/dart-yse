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
    this.handWritten = const {},
    this.unwrapped = const {},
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

  /// C functions with a generatable shape that are hand-written anyway, for
  /// a better Dart API.
  final Set<String> handWritten;

  /// C functions deliberately not wrapped → why.
  final Map<String, String> unwrapped;
}

/// Every wrapped category, in the order the tool processes them.
const dspCategories = <DspCategory>[filters, filterDesign];

/// yse_dsp_filters.h.
const filters = DspCategory(
  header: 'yse_dsp_filters.h',
  library: 'dsp_filters.dart',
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
