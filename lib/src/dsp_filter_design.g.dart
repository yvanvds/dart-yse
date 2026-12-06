// GENERATED FILE — DO NOT EDIT.
// Regenerate with `dart run tool/gen_dsp_processors.dart`.
// Source: yse_dsp_filter_design.h of the pinned engine.

part of 'dsp_filter_design.dart';

/// The generated accessors of [FilterDesign].
base mixin _FilterDesignGenerated on DspProcessor {
  /// The shape of the response; [DesignResponse.lowpass] by default.
  DesignResponse get response => DesignResponse.fromNative(
    bindings.dsp_filter_design_get_response(handle),
  );
  set response(DesignResponse value) =>
      bindings.dsp_filter_design_set_response(handle, value.native);

  /// The family of the prototype; [DesignTopology.butterworth] by default.
  DesignTopology get topology => DesignTopology.fromNative(
    bindings.dsp_filter_design_get_topology(handle),
  );
  set topology(DesignTopology value) =>
      bindings.dsp_filter_design_set_topology(handle, value.native);

  /// The number of poles asked for, clamped to 1 .. 32; 2 by default. A
  /// bandpass or bandstop of odd order gets one more pole (see [poleCount]).
  int get order => bindings.dsp_filter_design_get_order(handle);
  set order(int value) => bindings.dsp_filter_design_set_order(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// Both band edges, in either order. A non-finite value leaves that edge.
  void setFrequencies(double first, double second) =>
      bindings.dsp_filter_design_set_frequencies(handle, first, second);

  /// How the frequencies are read; [DesignUnits.hertz] by default.
  DesignUnits get units =>
      DesignUnits.fromNative(bindings.dsp_filter_design_get_units(handle));
  set units(DesignUnits value) =>
      bindings.dsp_filter_design_set_units(handle, value.native);

  /// The rate hertz are read against; 0 (the default) is the engine's sample
  /// rate when the design runs.
  double get sampleRate => bindings.dsp_filter_design_get_sample_rate(handle);
  set sampleRate(double value) =>
      bindings.dsp_filter_design_set_sample_rate(handle, value);

  /// Chebyshev type 1 passband ripple, in dB.
  double get passbandRipple =>
      bindings.dsp_filter_design_get_passband_ripple(handle);
  set passbandRipple(double value) =>
      bindings.dsp_filter_design_set_passband_ripple(handle, value);

  /// Chebyshev type 2 stopband attenuation, in dB.
  double get stopbandAttenuation =>
      bindings.dsp_filter_design_get_stopband_attenuation(handle);
  set stopbandAttenuation(double value) =>
      bindings.dsp_filter_design_set_stopband_attenuation(handle, value);

  /// The sections of the last design: 0 before the first and after a failed
  /// one.
  int get sections => bindings.dsp_filter_design_get_sections(handle);

  /// The sections of the last design, five values each (a0 a1 a2 b1 b2), ready
  /// for [BiquadCascade.setCoefficients]. Empty before the first design and
  /// after a failed one.
  Float32List coefficients() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_design_get_coefficients(handle, out, capacity),
  );

  /// As [coefficients], in double precision.
  Float64List coefficientsDouble() => readDoubleList(
    (out, capacity) => bindings.dsp_filter_design_get_coefficients_double(
      handle,
      out,
      capacity,
    ),
  );

  /// The poles of the last design, which has as many zeroes.
  int get poleCount => bindings.dsp_filter_design_get_pole_count(handle);

  /// The zeroes of the last design as real / imaginary pairs (two values per
  /// zero).
  Float64List zeroes() => readDoubleList(
    (out, capacity) =>
        bindings.dsp_filter_design_get_zeroes(handle, out, capacity),
  );

  /// The poles of the last design as real / imaginary pairs (two values per
  /// pole).
  Float64List poles() => readDoubleList(
    (out, capacity) =>
        bindings.dsp_filter_design_get_poles(handle, out, capacity),
  );

  /// The overall gain of the last design.
  double get gain => bindings.dsp_filter_design_get_gain(handle);

  /// The transfer function's numerator: the coefficients of z^0 .. z^-n for the
  /// n poles of the last design, n + 1 values (a single 0 before a design and
  /// after a failed one).
  Float64List numerator() => readDoubleList(
    (out, capacity) =>
        bindings.dsp_filter_design_get_numerator(handle, out, capacity),
  );

  /// The transfer function's denominator, as [numerator]; its first value is 1
  /// after a design (0 before one).
  Float64List denominator() => readDoubleList(
    (out, capacity) =>
        bindings.dsp_filter_design_get_denominator(handle, out, capacity),
  );
}

/// The generated accessors of [FilterResponse].
base mixin _FilterResponseGenerated on DspProcessor {
  /// The points the next analysis computes, clamped to 1 .. the capacity.
  int get points => bindings.dsp_filter_response_get_points(handle);
  set points(int value) => bindings.dsp_filter_response_set_points(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The most points a curve holds, fixed at construction.
  int get capacity => bindings.dsp_filter_response_get_capacity(handle);

  /// The sections of the last analysis.
  int get sections => bindings.dsp_filter_response_get_sections(handle);

  /// The frequency of point `index` in radians per sample: pi * index / points.
  double frequency(int index) => bindings.dsp_filter_response_get_frequency(
    handle,
    checkUnsigned(index, 'index'),
  );

  /// The magnitude (linear gain) at each point's [frequency]: [points] values.
  Float32List magnitude() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_magnitude(handle, out, capacity),
  );

  /// The unwrapped phase in radians at each point's [frequency]: [points]
  /// values.
  Float32List phase() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_phase(handle, out, capacity),
  );

  /// The phase delay in samples at each point's [frequency]: [points] values.
  Float32List phaseDelay() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_phase_delay(handle, out, capacity),
  );

  /// The group delay in samples at each point's [frequency]: [points] values.
  Float32List groupDelay() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_group_delay(handle, out, capacity),
  );

  /// The first [points] samples of the impulse response.
  Float32List impulse() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_impulse(handle, out, capacity),
  );

  /// The first [points] samples of the step response.
  Float32List step() => readFloatList(
    (out, capacity) =>
        bindings.dsp_filter_response_get_step(handle, out, capacity),
  );
}

/// The generated accessors of [FilterBands].
base mixin _FilterBandsGenerated on DspProcessor {
  /// The bands in use, clamped to 1 .. 24. Bands past the count keep their
  /// settings.
  int get bands => bindings.dsp_filter_bands_get_bands(handle);
  set bands(int value) => bindings.dsp_filter_bands_set_bands(
    handle,
    checkUnsigned(value, 'value'),
  );

  /// The mode of band [band]; a new band is a [BandMode.lowpass].
  BandMode mode(int band) => BandMode.fromNative(
    bindings.dsp_filter_bands_get_mode(handle, checkUnsigned(band, 'band')),
  );

  /// Sets what [mode] reads for `band` to `mode`.
  void setMode(int band, BandMode mode) => bindings.dsp_filter_bands_set_mode(
    handle,
    checkUnsigned(band, 'band'),
    mode.native,
  );

  /// Frequency, gain and Q at once, each clamped into the band's constraints.
  void setParameters(
    int band, {
    required double frequency,
    required double gain,
    required double q,
  }) => bindings.dsp_filter_bands_set_parameters(
    handle,
    checkUnsigned(band, 'band'),
    frequency,
    gain,
    q,
  );

  /// The frequency in Hz of band [band], clamped into its constraints.
  double frequency(int band) => bindings.dsp_filter_bands_get_frequency(
    handle,
    checkUnsigned(band, 'band'),
  );

  /// Sets what [frequency] reads for `band` to `hz`.
  void setFrequency(int band, double hz) => bindings
      .dsp_filter_bands_set_frequency(handle, checkUnsigned(band, 'band'), hz);

  /// The linear gain of band [band], clamped into its constraints.
  double gain(int band) =>
      bindings.dsp_filter_bands_get_gain(handle, checkUnsigned(band, 'band'));

  /// Sets what [gain] reads for `band` to `value`.
  void setGain(int band, double value) => bindings.dsp_filter_bands_set_gain(
    handle,
    checkUnsigned(band, 'band'),
    value,
  );

  /// The Q, or the slope of a shelf.
  double q(int band) =>
      bindings.dsp_filter_bands_get_q(handle, checkUnsigned(band, 'band'));

  /// Sets what [q] reads for `band` to `value`.
  void setQ(int band, double value) => bindings.dsp_filter_bands_set_q(
    handle,
    checkUnsigned(band, 'band'),
    value,
  );

  /// Whether a lowpass, highpass, bandpass, bandstop or resonant band reads its
  /// gain (off by default).
  bool gainEnabled(int band) =>
      bindings.dsp_filter_bands_get_gain_enabled(
        handle,
        checkUnsigned(band, 'band'),
      ) !=
      0;

  /// Sets what [gainEnabled] reads for `band` to `on`.
  void setGainEnabled(int band, bool on) =>
      bindings.dsp_filter_bands_set_gain_enabled(
        handle,
        checkUnsigned(band, 'band'),
        on ? 1 : 0,
      );

  /// Whether a bandpass or peak/notch band uses the matched "imitation analog"
  /// design (off by default).
  bool analog(int band) =>
      bindings.dsp_filter_bands_get_analog(
        handle,
        checkUnsigned(band, 'band'),
      ) !=
      0;

  /// Sets what [analog] reads for `band` to `on`.
  void setAnalog(int band, bool on) => bindings.dsp_filter_bands_set_analog(
    handle,
    checkUnsigned(band, 'band'),
    on ? 1 : 0,
  );

  /// Whether a host shows a draggable handle on band [band] when it is a
  /// [BandMode.display] band. Stored only.
  bool showsHandle(int band) =>
      bindings.dsp_filter_bands_get_handle(
        handle,
        checkUnsigned(band, 'band'),
      ) !=
      0;

  /// Sets what [showsHandle] reads for `band` to `on`.
  void setShowsHandle(int band, bool on) =>
      bindings.dsp_filter_bands_set_handle(
        handle,
        checkUnsigned(band, 'band'),
        on ? 1 : 0,
      );

  /// Bounds on the band's frequency, gain and Q; 0 is none. Clamps the current
  /// values into them.
  void setConstraints(
    int band, {
    required double minFrequency,
    required double maxFrequency,
    required double minGain,
    required double maxGain,
    required double minQ,
    required double maxQ,
  }) => bindings.dsp_filter_bands_set_constraints(
    handle,
    checkUnsigned(band, 'band'),
    minFrequency,
    maxFrequency,
    minGain,
    maxGain,
    minQ,
    maxQ,
  );

  /// Constraint `which`: 0 .. 5 for the minimum and maximum frequency, gain and
  /// Q (0 for none, and for `which` past 5).
  double constraint(int band, int which) =>
      bindings.dsp_filter_bands_get_constraint(
        handle,
        checkUnsigned(band, 'band'),
        checkUnsigned(which, 'which'),
      );

  /// Sets coefficient [index] (0 .. 4: a0 a1 a2 b1 b2) of band [band], used
  /// while it is a [BandMode.display] band.
  void setCoefficient(int band, int index, double value) =>
      bindings.dsp_filter_bands_set_coefficient(
        handle,
        checkUnsigned(band, 'band'),
        checkUnsigned(index, 'index'),
        value,
      );

  /// Flattens a band: a lowpass or highpass gets Q 0.7071 and gain 1, a
  /// bandpass or bandstop is left alone, any other gets gain 1.
  void flat(int band) =>
      bindings.dsp_filter_bands_flat(handle, checkUnsigned(band, 'band'));

  /// The band's frequency over its Q, in Hz.
  double bandwidth(int band) => bindings.dsp_filter_bands_get_bandwidth(
    handle,
    checkUnsigned(band, 'band'),
  );
}

/// The generated accessors of [ZPlane].
base mixin _ZPlaneGenerated on DspProcessor {
  /// The sections in use, clamped to 1 .. 24. Sections past the count keep
  /// their coefficients.
  int get sections => bindings.dsp_zplane_get_sections(handle);
  set sections(int value) =>
      bindings.dsp_zplane_set_sections(handle, checkUnsigned(value, 'value'));

  /// The number of poles, rounded up to whole sections (2 .. 48). Twice the
  /// sections in use.
  int get order => bindings.dsp_zplane_get_order(handle);
  set order(int value) =>
      bindings.dsp_zplane_set_order(handle, checkUnsigned(value, 'value'));

  /// Coefficient `index` (0 .. 4: a0 a1 a2 b1 b2) of `section`.
  void setCoefficient(int section, int index, double value) =>
      bindings.dsp_zplane_set_coefficient(
        handle,
        checkUnsigned(section, 'section'),
        checkUnsigned(index, 'index'),
        value,
      );

  /// The sections in use, five values each (a0 a1 a2 b1 b2), ready for
  /// [BiquadCascade.setCoefficients].
  Float32List coefficients() => readFloatList(
    (out, capacity) =>
        bindings.dsp_zplane_get_coefficients(handle, out, capacity),
  );

  /// Whether `section` has two finite zeroes (its a0 is not 0).
  bool hasFiniteZeroes(int section) =>
      bindings.dsp_zplane_get_finite(
        handle,
        checkUnsigned(section, 'section'),
      ) !=
      0;

  /// The gain of `section`, its a0.
  double gain(int section) =>
      bindings.dsp_zplane_get_gain(handle, checkUnsigned(section, 'section'));

  /// The zeroes of the sections in use as real / imaginary pairs, four values
  /// (two zeroes) per section.
  Float32List zeroes() => readFloatList(
    (out, capacity) => bindings.dsp_zplane_get_zeroes(handle, out, capacity),
  );

  /// The poles of the sections in use as real / imaginary pairs, four values
  /// (two poles) per section.
  Float32List poles() => readFloatList(
    (out, capacity) => bindings.dsp_zplane_get_poles(handle, out, capacity),
  );

  /// The gain (a0) of each section in use, one value per section.
  Float32List gains() => readFloatList(
    (out, capacity) => bindings.dsp_zplane_get_gains(handle, out, capacity),
  );

  /// Whether [movePole] keeps poles inside the unit circle (within a radius of
  /// 0.9999); off by default. Coefficients set directly are kept as they are.
  bool get constrainPoles =>
      bindings.dsp_zplane_get_constrain_poles(handle) != 0;
  set constrainPoles(bool value) =>
      bindings.dsp_zplane_set_constrain_poles(handle, value ? 1 : 0);
}
