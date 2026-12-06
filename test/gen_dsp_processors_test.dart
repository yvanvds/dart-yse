// The DSP processor accessor generator (tool/gen_dsp_processors.dart, #113)
// and the coverage of the category headers it reads. No engine needed:
// these read the pinned headers and the Dart sources.

import 'dart:io';

import 'package:test/test.dart';

import '../tool/dsp_processor_spec.dart';
import '../tool/gen_dsp_processors.dart';
import 'support/dart_script.dart';

const _headerDir = 'third_party/yse-soundengine/YseEngine/c_api/include/yse_c';

const _header = '''
/* ─── thing: a test class ─── */
YSE_C_API YseDspProcessor* yse_dsp_thing_create(unsigned int size);
/** The level, 0 .. 1. Non-finite: ignored. */
YSE_C_API void yse_dsp_thing_set_level(YseDspProcessor* p, float value);
/** 0 for a NULL handle. */
YSE_C_API float yse_dsp_thing_get_level(YseDspProcessor* p);
/** Whether the thing runs. */
YSE_C_API void yse_dsp_thing_set_running(YseDspProcessor* p, int on);
YSE_C_API int yse_dsp_thing_get_running(YseDspProcessor* p);
YSE_C_API void yse_dsp_thing_set_mode(YseDspProcessor* p, YseDspFrequencyMode mode);
YSE_C_API YseDspFrequencyMode yse_dsp_thing_get_mode(YseDspProcessor* p);
/** The gain of slot `index`. */
YSE_C_API void yse_dsp_thing_set_gain(YseDspProcessor* p, unsigned int index, float value);
YSE_C_API float yse_dsp_thing_get_gain(YseDspProcessor* p, unsigned int index);
/** The samples so far. */
YSE_C_API unsigned int yse_dsp_thing_get_count(YseDspProcessor* p);
YSE_C_API void yse_dsp_thing_clear(YseDspProcessor* p);
YSE_C_API unsigned int yse_dsp_thing_process(YseDspProcessor* p, const float* in, float* out,
                                             unsigned int length);
YSE_C_API unsigned int yse_dsp_thing_process_signal(YseDspProcessor* p, const float* in,
                                                    const float* level, float* low,
                                                    float* high, unsigned int length);
YSE_C_API float yse_dsp_thing_process_sample(YseDspProcessor* p, float in);
/** The history, one value per sample. */
YSE_C_API unsigned int yse_dsp_thing_get_history(YseDspProcessor* p, double* out,
                                                 unsigned int capacity);
YSE_C_API int yse_dsp_thing_get_pair(YseDspProcessor* p, float* out);
''';

DspCategory _spec({Map<String, String> docs = const {}}) => DspCategory(
  header: 'thing.h',
  library: 'thing.dart',
  classes: const {'thing': 'Thing'},
  docs: {'yse_dsp_thing_set_mode': 'How the level is read.', ...docs},
  optionalOutputs: const {
    'yse_dsp_thing_process_signal': {'high'},
  },
);

void main() {
  group('parseHeader', () {
    test('reads prototypes, types and docs', () {
      final fns = parseHeader(_header);
      expect(fns, hasLength(16));
      final create = fns.first;
      expect(create.name, 'yse_dsp_thing_create');
      expect(create.returnType, 'YseDspProcessor*');
      expect(create.params.single.type, 'unsigned int');
      final process = fns.firstWhere((f) => f.name == 'yse_dsp_thing_process');
      expect(process.params.map((p) => p.type), [
        'YseDspProcessor*',
        'const float*',
        'float*',
        'unsigned int',
      ]);
      expect(fns[1].doc, 'The level, 0 .. 1. Non-finite: ignored.');
      expect(fns[3].doc, 'Whether the thing runs.');
      expect(fns[4].doc, isNull);
    });
  });

  group('generateCategory', () {
    late GeneratedCategory gen;
    setUp(() => gen = generateCategory(_spec(), parseHeader(_header)));

    test('emits one mixin with the mechanical members', () {
      final src = gen.source;
      expect(src, contains("part of 'thing.dart';"));
      expect(src, contains('base mixin _ThingGenerated on DspProcessor {'));
      expect(src, contains('double get level =>'));
      expect(src, contains('set level(double value) =>'));
      expect(src, contains('bool get running =>'));
      expect(src, contains('value ? 1 : 0'));
      expect(src, contains('FrequencyMode.fromNative('));
      expect(src, contains('double gain(int index)'));
      expect(src, contains('void setGain(int index, double value)'));
      expect(src, contains('int get count =>'));
      expect(src, contains('void clear() =>'));
      expect(
        src,
        contains('int process(DspBlock input, DspBlock output, {int? length})'),
      );
      expect(src, contains('required DspBlock level'));
      expect(src, contains('required DspBlock low'));
      expect(src, contains('DspBlock? high'));
      expect(src, contains("DspBlock.optional(n, high, 'high')"));
      expect(src, contains('double processSample(double input)'));
      expect(src, contains('Float64List history() => readDoubleList('));
    });

    test('drops the C-only sentences of a doc', () {
      // get_level's only sentence is about a NULL handle; set_level's doc
      // documents the property.
      expect(
        gen.source,
        contains('/// The level, 0 .. 1. Non-finite: ignored.'),
      );
      expect(gen.source, isNot(contains('NULL')));
    });

    test('leaves constructors and odd shapes to the hand-written library', () {
      expect(gen.handWritten, [
        'yse_dsp_thing_create',
        'yse_dsp_thing_get_pair',
      ]);
      expect(gen.generated, hasLength(14));
    });

    test('is deterministic', () {
      final again = generateCategory(_spec(), parseHeader(_header));
      expect(again.source, gen.source);
    });
  });

  group('generateCategory, generator shapes (#120)', () {
    const header = '''
YSE_C_API YseDspProcessor* yse_dsp_osc_create(void);
/** Hold a new value until the ramp wraps (0 / 1). Off. */
YSE_C_API void yse_dsp_osc_set_sync(YseDspProcessor* p, int on);
YSE_C_API int yse_dsp_osc_get_sync(YseDspProcessor* p);
/** What happens at the end. YSE_DSP_FREQUENCY_LINEAR. */
YSE_C_API void yse_dsp_osc_set_mode(YseDspProcessor* p, YseDspFrequencyMode mode);
YSE_C_API YseDspFrequencyMode yse_dsp_osc_get_mode(YseDspProcessor* p);
/** 1 while a ramp runs. */
YSE_C_API int yse_dsp_osc_is_running(YseDspProcessor* p);
/** The samples so far. */
YSE_C_API long long yse_dsp_osc_get_total(YseDspProcessor* p);
/** Remove point `index`. 0 past the end. */
YSE_C_API int yse_dsp_osc_remove(YseDspProcessor* p, unsigned int index);
/** Copies the waveform. */
YSE_C_API void yse_dsp_osc_set_table(YseDspProcessor* p, const float* values, unsigned int count);
/** Sets the pattern. */
YSE_C_API int yse_dsp_osc_set_pattern(YseDspProcessor* p, const float* steps, unsigned int count);
/** Repeats the pattern. */
YSE_C_API int yse_dsp_osc_repeat(YseDspProcessor* p, const float* starts, unsigned int count);
YSE_C_API unsigned int yse_dsp_osc_process(YseDspProcessor* p, float frequency, float* out,
                                           float* gate_out, unsigned int length);
YSE_C_API unsigned int yse_dsp_osc_process_signal(YseDspProcessor* p, const float* input,
                                                  const float* speed, float* out,
                                                  unsigned int length);
YSE_C_API float yse_dsp_osc_process_sample_signal(YseDspProcessor* p, float phase,
                                                  float multiplier);
''';
    late GeneratedCategory gen;
    setUp(
      () => gen = generateCategory(
        const DspCategory(
          header: 'osc.h',
          library: 'osc.dart',
          classes: {'osc': 'Osc'},
          optionalOutputs: {
            'yse_dsp_osc_process': {'gate_out'},
          },
          optionalInputs: {
            'yse_dsp_osc_process_signal': {'speed'},
          },
          droppedResults: {'yse_dsp_osc_set_pattern'},
          bools: {'yse_dsp_osc_remove'},
        ),
        parseHeader(header),
        enumValues: enumValueRefs(
          File('lib/src/enums.dart').readAsStringSync(),
        ),
      ),
    );

    test('reads the header docs in Dart terms', () {
      final src = _joined(gen.source);
      // "(0 / 1)" goes, a bare default reads "... by default".
      expect(
        src,
        contains(' Hold a new value until the ramp wraps. Off by default.'),
      );
      // A C enum value becomes a reference to the Dart value.
      expect(src, contains('[FrequencyMode.linear] by default.'));
      // A flag's "1 while" reads "Whether".
      expect(src, contains(' Whether a ramp runs.'));
    });

    test('generates flags, 64-bit counts and calls with a result', () {
      final src = gen.source;
      expect(src, contains('bool get isRunning =>'));
      expect(src, contains('int get total =>'));
      expect(src, contains('bool remove(int index) =>'));
    });

    test('generates list setters', () {
      final src = gen.source;
      expect(src, contains('void setTable(List<double> values) {'));
      // A dropped result is void; a kept int result is a flag.
      expect(src, contains('void setPattern(List<double> steps) {'));
      expect(src, contains('bool repeat(List<double> starts) =>'));
      expect(src, contains('withFloats(values, (p) =>'));
    });

    test('generates block calls with settings, main blocks first', () {
      final src = gen.source;
      expect(
        src,
        contains(
          'int process(DspBlock output, {required double frequency, '
          'DspBlock? gateOut, int? length})',
        ),
      );
      final docs = _joined(src);
      expect(docs, contains('[gateOut] is optional: pass it only to read it.'));
      expect(
        src,
        contains(
          'int processSignal(DspBlock input, DspBlock output, '
          '{DspBlock? speed, int? length})',
        ),
      );
      expect(src, contains("DspBlock.optional(n, speed, 'speed')"));
      expect(docs, contains('[speed] is optional: leave it out for none.'));
      // Not a filter: a per-sample input is not claimed to be a setting.
      expect(docs, isNot(contains('updates the matching')));
    });

    test('generates per-sample calls with several inputs', () {
      expect(
        gen.source,
        contains(
          'double processSampleSignal(double phase, double multiplier) =>',
        ),
      );
    });
  });

  group('generateCategory, analyser shapes (#121)', () {
    const header = '''
YSE_C_API YseDspProcessor* yse_dsp_meter_create(void);
/** Takes `length` samples. */
YSE_C_API unsigned int yse_dsp_meter_process(YseDspProcessor* p, const float* in,
                                             unsigned int length);
/** Captures an X/Y pair. */
YSE_C_API unsigned int yse_dsp_meter_process_xy(YseDspProcessor* p, const float* x,
                                                const float* y, unsigned int length);
/** Whether a window ends here. */
YSE_C_API int yse_dsp_meter_process_sample(YseDspProcessor* p, float in);
/** One sample: 1, 0 or -1. */
YSE_C_API int yse_dsp_meter_process_sample_code(YseDspProcessor* p, float in);
/** Stores one sample. */
YSE_C_API void yse_dsp_meter_process_sample_store(YseDspProcessor* p, float in);
/** Signed mode (0 / 1). Off. */
YSE_C_API void yse_dsp_meter_set_signed(YseDspProcessor* p, int on);
YSE_C_API int yse_dsp_meter_is_signed(YseDspProcessor* p);
/** The blocks so far. */
YSE_C_API unsigned long long yse_dsp_meter_get_blocks(YseDspProcessor* p);
/** Sets the region of subplot `plot`. */
YSE_C_API void yse_dsp_meter_set_region(YseDspProcessor* p, unsigned int plot,
                                        unsigned int channel, float start, float end);
''';
    late GeneratedCategory gen;
    setUp(
      () => gen = generateCategory(
        const DspCategory(
          header: 'meter.h',
          library: 'meter.dart',
          classes: {'meter': 'Meter'},
          bools: {'yse_dsp_meter_process_sample'},
        ),
        parseHeader(header),
      ),
    );

    test('generates block calls that write no samples', () {
      final src = gen.source;
      expect(src, contains('int process(DspBlock input, {int? length})'));
      expect(
        src,
        contains(
          'int processXy({required DspBlock x, required DspBlock y, '
          'int? length})',
        ),
      );
      final docs = _joined(src);
      expect(docs, contains('Returns the number of samples taken.'));
      expect(docs, isNot(contains('in place')));
    });

    test('generates per-sample calls with a flag, a code or nothing', () {
      final src = gen.source;
      expect(src, contains('bool processSample(double input) =>'));
      expect(src, contains('int processSampleCode(double input) =>'));
      expect(src, contains('void processSampleStore(double input) =>'));
    });

    test('pairs an is_X flag with its set_X setter', () {
      final src = gen.source;
      expect(src, contains('bool get isSigned =>'));
      expect(src, contains('set isSigned(bool value) =>'));
      expect(gen.generated, contains('yse_dsp_meter_set_signed'));
    });

    test('reads unsigned 64-bit counts and takes plot and channel first', () {
      final src = gen.source;
      expect(src, contains('int get blocks =>'));
      expect(
        src,
        contains(
          'void setRegion(int plot, int channel, double start, double end)',
        ),
      );
    });
  });

  group('generateCategory, sample buffer shapes (#123)', () {
    const header = '''
YSE_C_API YseDspSampleBuffer* yse_dsp_tape_create(unsigned int frames);
YSE_C_API void yse_dsp_tape_destroy(YseDspSampleBuffer* tape);
YSE_C_API unsigned int yse_dsp_tape_get_frames(YseDspSampleBuffer* tape);
YSE_C_API YseDspSampleSet* yse_dsp_reel_acquire(const char* name);
YSE_C_API YseDspProcessor* yse_dsp_deck_create(void);
YSE_C_API YseStatus yse_dsp_deck_set_buffer(YseDspProcessor* p, YseDspSampleBuffer* buffer);
/** The outputs. Allocates. */
YSE_C_API YseStatus yse_dsp_deck_set_channels(YseDspProcessor* p, unsigned int channels);
YSE_C_API unsigned int yse_dsp_deck_get_channels(YseDspProcessor* p);
/** Whether a map is set. */
YSE_C_API int yse_dsp_deck_has_map(YseDspProcessor* p);
/** Rewinds. */
YSE_C_API YseStatus yse_dsp_deck_rewind(YseDspProcessor* p);
''';
    late GeneratedCategory gen;
    setUp(
      () => gen = generateCategory(
        const DspCategory(
          header: 'deck.h',
          library: 'deck.dart',
          classes: {'deck': 'Deck'},
          handles: {'tape': 'Tape', 'reel': 'Reel'},
        ),
        parseHeader(header),
      ),
    );

    test('leaves a handle that is not a processor to the library', () {
      expect(gen.source, isNot(contains('_TapeGenerated')));
      expect(gen.source, isNot(contains('_ReelGenerated')));
      expect(
        gen.handWritten,
        containsAll([
          'yse_dsp_tape_create',
          'yse_dsp_tape_destroy',
          'yse_dsp_tape_get_frames',
          'yse_dsp_reel_acquire',
        ]),
      );
    });

    test('binds a sample buffer with set_buffer', () {
      final src = gen.source;
      expect(src, contains('void setBuffer(SampleBuffer? buffer) {'));
      expect(src, contains('buffer?.handle ?? nullptr'));
      expect(src, contains('keepAlive(buffer);'));
      // The shared doc of every set_buffer.
      expect(_joined(src), contains('takes a share of the buffer of its own'));
    });

    test('checks the status of a setter and an action', () {
      final src = _joined(gen.source);
      expect(src, contains('int get channels =>'));
      expect(src, contains('set channels(int value) => checkStatus('));
      expect(src, contains('void rewind() => checkStatus('));
    });

    test('reads a has_X flag as a bool getter', () {
      expect(gen.source, contains('bool get hasMap =>'));
    });
  });

  group('generateCategory refuses', () {
    test('a member without docs', () {
      const header = '''
YSE_C_API YseDspProcessor* yse_dsp_thing_create(void);
YSE_C_API void yse_dsp_thing_set_width(YseDspProcessor* p, float value);
YSE_C_API float yse_dsp_thing_get_width(YseDspProcessor* p);
''';
      expect(
        () => generateCategory(_specFor(header), parseHeader(header)),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('has no header doc'),
          ),
        ),
      );
    });

    test('a doc that still reads as C', () {
      const header = '''
YSE_C_API YseDspProcessor* yse_dsp_thing_create(void);
/** As yse_dsp_thing_get_other(). */
YSE_C_API float yse_dsp_thing_get_width(YseDspProcessor* p);
''';
      expect(
        () => generateCategory(_specFor(header), parseHeader(header)),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('reads as C'),
          ),
        ),
      );
    });

    test('a member that would hide DspProcessor.handle', () {
      const header = '''
YSE_C_API YseDspProcessor* yse_dsp_thing_create(void);
/** Whether a handle shows. */
YSE_C_API int yse_dsp_thing_get_handle(YseDspProcessor* p);
''';
      expect(
        () => generateCategory(_specFor(header), parseHeader(header)),
        throwsFormatException,
      );
    });

    test('a class the spec does not know', () {
      const header = '''
YSE_C_API YseDspProcessor* yse_dsp_thing_create(void);
YSE_C_API YseDspProcessor* yse_dsp_other_create(void);
''';
      expect(
        () => generateCategory(_specFor(header), parseHeader(header)),
        throwsFormatException,
      );
    });
  });

  group('the wrapped categories', () {
    for (final category in dspCategories) {
      test('${category.header}: every function is wrapped', () {
        final fns = parseHeader(
          File('$_headerDir/${category.header}').readAsStringSync(),
        );
        final source = [
          File('lib/src/${category.library}').readAsStringSync(),
          File('lib/src/${category.generatedFile}').readAsStringSync(),
        ].join('\n');
        final missing = [
          for (final f in fns)
            if (!category.unwrapped.containsKey(f.name) &&
                !RegExp('\\.${f.bindingName}\\b').hasMatch(source))
              f.name,
        ];
        expect(
          missing,
          isEmpty,
          reason:
              'wrap these in lib/src/${category.library} or list them in the '
              "spec's `unwrapped` with a reason",
        );
      });
    }

    test('the generated files match the pinned headers', () async {
      final r = await runDartScript(
        'tool/gen_dsp_processors.dart',
        args: ['--check'],
      );
      expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}

/// [source] with its doc comments joined into running text, so a phrase
/// the generator wrapped across lines matches.
String _joined(String source) => source.replaceAll(RegExp(r'\n\s*/// '), ' ');

DspCategory _specFor(String header) => const DspCategory(
  header: 'thing.h',
  library: 'thing.dart',
  classes: {'thing': 'Thing'},
);
