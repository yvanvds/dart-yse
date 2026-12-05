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

DspCategory _specFor(String header) => const DspCategory(
  header: 'thing.h',
  library: 'thing.dart',
  classes: {'thing': 'Thing'},
);
