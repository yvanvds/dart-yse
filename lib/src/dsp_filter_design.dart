import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/yse_bindings.g.dart';
import 'dsp_processor.dart';
import 'enums.dart';
import 'library.dart';

part 'dsp_filter_design.g.dart';

// The filter-design toolkit (yse_dsp_filter_design.h, #113). None of these
// classes processes samples: they hold a design or an editor's state and
// produce coefficient lists for a BiquadCascade (five values per section,
// a0 a1 a2 b1 b2, the feedback coefficients subtracted). The plain
// accessors come from dsp_filter_design.g.dart
// (tool/gen_dsp_processors.dart).

/// Butterworth and Chebyshev filters of any order, designed into
/// second-order sections for a [BiquadCascade].
///
/// Set the specification ([response], [topology], [order], [frequency],
/// ...), call [design], then read the result as sections
/// ([coefficients]), as zeroes, poles and gain, or as a transfer function
/// ([numerator], [denominator]). A new design is a Butterworth lowpass of
/// order 2 at 1000 Hz (band edges 1000 and 2000 Hz), 1 dB ripple, 40 dB
/// attenuation, at the engine's sample rate; nothing is designed until
/// [design] runs.
///
/// Mirrors the engine's `YSE::DSP::filterDesign`.
final class FilterDesign extends DspProcessor with _FilterDesignGenerated {
  /// A filter design.
  FilterDesign()
    : super.adopt(
        bindings.dsp_filter_design_create(),
        'yse_dsp_filter_design_create',
      );

  /// The most poles a design has.
  static const maxOrder = 32;

  /// The most sections a design has.
  static const maxSections = 16;

  /// The cutoff, or the lower band edge of a bandpass or bandstop, in
  /// [units].
  double get frequency => bindings.dsp_filter_design_get_frequency(handle, 0);
  set frequency(double value) =>
      bindings.dsp_filter_design_set_frequency(handle, value);

  /// The upper band edge of a bandpass or bandstop, in [units]. Set it with
  /// [setFrequencies].
  double get secondFrequency =>
      bindings.dsp_filter_design_get_frequency(handle, 1);

  /// Designs the filter from the current settings. Returns false when the
  /// frequencies cannot be designed; the design then has no sections and no
  /// poles.
  bool design() => bindings.dsp_filter_design_design(handle) != 0;

  /// The five coefficients (a0 a1 a2 b1 b2) of section [index] of the last
  /// design; all 0 past the last section.
  Float32List section(int index) => readFive(
    (out) => bindings.dsp_filter_design_get_section(
      handle,
      checkUnsigned(index, 'index'),
      out,
    ),
  )!;

  /// The zeroes and poles of one section, [coefficients] (a0 a1 a2 b1 b2):
  /// two real / imaginary pairs each, a complex pair upper half first, a
  /// real pair the larger first. No design needed.
  ///
  /// [valid] is false when a0 is 0 or a coefficient is not finite; the
  /// zeroes then read 0 (the poles are still computed, as 0 for a
  /// coefficient that is not finite).
  static ({Float64List zeroes, Float64List poles, bool valid}) sectionRoots(
    List<double> coefficients,
  ) {
    _checkLength(coefficients, 5, 'coefficients');
    return using((arena) {
      final c = arena<Float>(5);
      c.asTypedList(5).setAll(0, coefficients);
      final zeroes = arena<Double>(4);
      final poles = arena<Double>(4);
      final ok = bindings.dsp_filter_design_section_roots(c, zeroes, poles);
      return (
        zeroes: Float64List.fromList(zeroes.asTypedList(4)),
        poles: Float64List.fromList(poles.asTypedList(4)),
        valid: ok != 0,
      );
    });
  }

  /// The section (a0 a1 a2 b1 b2) with [gain], [zeroes] and [poles] (two
  /// real / imaginary pairs each, as [sectionRoots] gives them): its
  /// inverse. Each pair should be two real roots or a conjugate pair; of any
  /// other pair the real parts are taken.
  static Float32List sectionFromRoots(
    double gain,
    List<double> zeroes,
    List<double> poles,
  ) {
    _checkLength(zeroes, 4, 'zeroes');
    _checkLength(poles, 4, 'poles');
    return using((arena) {
      final z = arena<Double>(4);
      final p = arena<Double>(4);
      z.asTypedList(4).setAll(0, zeroes);
      p.asTypedList(4).setAll(0, poles);
      final out = arena<Float>(5);
      bindings.dsp_filter_design_section_from_roots(gain, z, p, out);
      return Float32List.fromList(out.asTypedList(5));
    });
  }
}

/// The curves of a cascade of sections: magnitude, phase, phase delay and
/// group delay at [points] frequencies, and the impulse and step responses.
///
/// Every curve is 0 until an analysis runs ([analyse], [analyseDesign] or
/// [FilterBands.response]).
///
/// Mirrors the engine's `YSE::DSP::filterResponse`.
final class FilterResponse extends DspProcessor with _FilterResponseGenerated {
  /// Curves of [capacity] points each (clamped to 1 .. 16384), all in use.
  FilterResponse({int capacity = 512})
    : super.adopt(
        bindings.dsp_filter_response_create(
          checkUnsigned(capacity, 'capacity'),
        ),
        'yse_dsp_filter_response_create',
      );

  /// Analyses [coefficients], sections in sets of five (at most 64
  /// sections; an incomplete trailing set is ignored). Returns false,
  /// changing nothing, without one complete set or with a value that is not
  /// finite.
  bool analyse(List<double> coefficients) => withFloats(
    coefficients,
    (p) =>
        bindings.dsp_filter_response_analyse(handle, p, coefficients.length) !=
        0,
  );

  /// As [analyse], in double precision.
  bool analyseDouble(List<double> coefficients) => withDoubles(
    coefficients,
    (p) =>
        bindings.dsp_filter_response_analyse_double(
          handle,
          p,
          coefficients.length,
        ) !=
        0,
  );

  /// Analyses the sections of [design], in double precision. Returns false,
  /// changing nothing, when it has no sections.
  bool analyseDesign(FilterDesign design) =>
      bindings.dsp_filter_response_analyse_design(handle, design.handle) != 0;
}

/// The state of a filter editor: up to [maxBands] biquad bands, each a
/// [BandMode] with a frequency (Hz), a linear gain and a Q, or five
/// coefficients as they are ([BandMode.display]). The model behind the
/// patcher's `~filtergraph`.
///
/// A band index at or past [maxBands] is ignored by the setters and reads
/// as a default band. A `sampleRate` of 0 (the default) means the live
/// engine sample rate. A new editor has one band in use: a lowpass at
/// 1000 Hz, gain 1, Q 0.7071 (flat).
///
/// Mirrors the engine's `YSE::DSP::filterBands`.
final class FilterBands extends DspProcessor with _FilterBandsGenerated {
  /// A filter editor.
  FilterBands()
    : super.adopt(
        bindings.dsp_filter_bands_create(),
        'yse_dsp_filter_bands_create',
      );

  /// The most bands an editor holds.
  static const maxBands = 24;

  /// Sets the five coefficients (a0 a1 a2 b1 b2) band [band] uses while it
  /// is a [BandMode.display] band. Ignored when one is not finite.
  void setCoefficients(int band, List<double> coefficients) {
    _checkLength(coefficients, 5, 'coefficients');
    withFloats(
      coefficients,
      (p) => bindings.dsp_filter_bands_set_coefficients(
        handle,
        checkUnsigned(band, 'band'),
        p,
      ),
    );
  }

  /// Makes a cascade, [coefficients] in sets of five, the bands: as many
  /// bands (at most [maxBands]) become [BandMode.display] bands with those
  /// coefficients and the bands in use. Returns the bands set, or 0
  /// (nothing changed) without one complete set or with a value that is not
  /// finite.
  int setCascade(List<double> coefficients) => withFloats(
    coefficients,
    (p) =>
        bindings.dsp_filter_bands_set_cascade(handle, p, coefficients.length),
  );

  /// The five coefficients (a0 a1 a2 b1 b2) of band [band] at [sampleRate].
  Float32List coefficients(int band, {double sampleRate = 0}) => readFive(
    (out) => bindings.dsp_filter_bands_get_coefficients(
      handle,
      checkUnsigned(band, 'band'),
      sampleRate,
      out,
    ),
  )!;

  /// The bands in use at [sampleRate], five values each (a0 a1 a2 b1 b2),
  /// ready for [BiquadCascade.setCoefficients].
  Float32List sections({double sampleRate = 0}) => readFloatList(
    (out, capacity) => bindings.dsp_filter_bands_get_sections(
      handle,
      sampleRate,
      out,
      capacity,
    ),
  );

  /// The cascade's linear gain and phase (radians, -pi .. pi) at [hz], or
  /// null for a frequency that is not finite or a live sample rate of 0.
  ({double amplitude, double phase})? responseAt(
    double hz, {
    double sampleRate = 0,
  }) {
    return using((arena) {
      final amplitude = arena<Float>();
      final phase = arena<Float>();
      final ok = bindings.dsp_filter_bands_response_at(
        handle,
        hz,
        sampleRate,
        amplitude,
        phase,
      );
      if (ok == 0) return null;
      return (amplitude: amplitude.value, phase: phase.value);
    });
  }

  /// Analyses the cascade into [curves]. Returns false when the analysis
  /// fails.
  bool response(FilterResponse curves, {double sampleRate = 0}) =>
      bindings.dsp_filter_bands_response(handle, curves.handle, sampleRate) !=
      0;
}

/// Second-order sections read and edited as poles and zeroes: the model
/// behind the patcher's `~zplane`.
///
/// Up to [maxSections] sections, each a0 a1 a2 b1 b2. Section `s` owns
/// zeroes and poles `2s` and `2s + 1`, and its gain is its a0. Setters
/// ignore values that are not finite and indices out of range; nothing
/// depends on the sample rate. A new plane has one section in use,
/// 1 0 0 0 0 (the input unchanged).
///
/// Mirrors the engine's `YSE::DSP::zPlane`.
final class ZPlane extends DspProcessor with _ZPlaneGenerated {
  /// A z-plane editor.
  ZPlane() : super.adopt(bindings.dsp_zplane_create(), 'yse_dsp_zplane_create');

  /// The most sections a plane holds.
  static const maxSections = 24;

  /// Sets the coefficients (a0 a1 a2 b1 b2) of [section]. Ignored when one
  /// is not finite.
  void setCoefficients(int section, List<double> coefficients) {
    _checkLength(coefficients, 5, 'coefficients');
    withFloats(
      coefficients,
      (p) => bindings.dsp_zplane_set_coefficients(
        handle,
        checkUnsigned(section, 'section'),
        p,
      ),
    );
  }

  /// Makes a cascade, [coefficients] in sets of five, the sections: as many
  /// sections (at most [maxSections]) are set and become the sections in
  /// use. Returns the sections set, or 0 (nothing changed) without one
  /// complete set or with a value that is not finite.
  int setCascade(List<double> coefficients) => withFloats(
    coefficients,
    (p) => bindings.dsp_zplane_set_cascade(handle, p, coefficients.length),
  );

  /// The coefficients (a0 a1 a2 b1 b2) of [section]; 1 0 0 0 0 past the
  /// last section.
  Float32List section(int section) => readFive(
    (out) => bindings.dsp_zplane_get_section(
      handle,
      checkUnsigned(section, 'section'),
      out,
    ),
  )!;

  /// Zero [index] (0 .. [order] - 1), in double precision; 0 past the
  /// order.
  ({double real, double imaginary}) zero(int index) =>
      _root(bindings.dsp_zplane_get_zero, index);

  /// Pole [index] (0 .. [order] - 1), in double precision; 0 past the
  /// order.
  ({double real, double imaginary}) pole(int index) =>
      _root(bindings.dsp_zplane_get_pole, index);

  ({double real, double imaginary}) _root(
    int Function(Pointer<YseDspProcessor>, int, Pointer<Double>) get,
    int index,
  ) {
    return using((arena) {
      final out = arena<Double>(2);
      get(handle, checkUnsigned(index, 'index'), out);
      return (real: out[0], imaginary: out[1]);
    });
  }

  /// Moves zero [index] to [real] + i [imaginary], keeping the coefficients
  /// real (a conjugate partner follows). Returns false, changing nothing,
  /// for an index past the [order] or a value that is not finite.
  bool moveZero(int index, double real, double imaginary) =>
      bindings.dsp_zplane_move_zero(
        handle,
        checkUnsigned(index, 'index'),
        real,
        imaginary,
      ) !=
      0;

  /// Moves pole [index], as [moveZero] moves a zero; within a radius of
  /// 0.9999 while [constrainPoles] is on.
  bool movePole(int index, double real, double imaginary) =>
      bindings.dsp_zplane_move_pole(
        handle,
        checkUnsigned(index, 'index'),
        real,
        imaginary,
      ) !=
      0;
}

void _checkLength(List<double> values, int length, String name) {
  if (values.length != length) {
    throw ArgumentError.value(
      values,
      name,
      'must hold exactly $length values, not ${values.length}',
    );
  }
}
