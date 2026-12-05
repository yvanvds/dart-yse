// Pure-Dart tests for the docs generator (tool/emit_api_rst.dart). No
// engine needed: the generator is lexical.

import 'dart:io';

import 'package:test/test.dart';

import '../tool/emit_api_rst.dart';

void main() {
  group('collectApiPages', () {
    test('emits record and function typedefs (#75)', () {
      const source = '''
/// A frame.
typedef Frame = ({String address, int value});

/// A callback.
typedef Cb = double Function(int a, int b);

/// Legacy form.
typedef int Legacy(String s);

typedef Hidden = int;
''';
      final pages = collectApiPages(source, {'Frame', 'Cb', 'Legacy'});
      expect(pages.keys, unorderedEquals(['Frame', 'Cb', 'Legacy']));
      expect(pages['Frame'], startsWith('typedef Frame\n============='));
      expect(
        pages['Frame'],
        contains('typedef Frame = ({String address, int value});'),
      );
      expect(pages['Frame'], contains('A frame.'));
      expect(
        pages['Cb'],
        contains('typedef Cb = double Function(int a, int b);'),
      );
      expect(pages['Legacy'], contains('typedef int Legacy(String s);'));
    });
  });

  group('coverageErrors', () {
    test('reports re-exported names with no page', () {
      final errors = coverageErrors(
        exports: (names: {'A', 'B', 'C'}, withoutShow: const []),
        emitted: {'A'},
      );
      expect(errors, hasLength(1));
      expect(errors.single, contains('2 re-exported name(s)'));
      expect(errors.single, contains('B, C'));
    });

    test('reports exports without a show clause', () {
      final exports = parseReExports(
        "export 'src/a.dart' show A;\nexport 'src/b.dart';\n",
      );
      expect(exports.names, {'A'});
      expect(exports.withoutShow, ['src/b.dart']);
      final errors = coverageErrors(exports: exports, emitted: {'A'});
      expect(errors.single, contains("export 'src/b.dart'"));
    });

    test('is empty when everything is covered', () {
      expect(
        coverageErrors(
          exports: (names: {'A'}, withoutShow: const []),
          emitted: {'A'},
        ),
        isEmpty,
      );
    });
  });

  group('private mixins (#113)', () {
    test('their members are listed on the class that mixes them in', () {
      const generated = '''
base mixin _ThingGenerated on Base {
  /// The level.
  double get level => 0;

  /// Clears it.
  void clear() {}

  void _hidden() {}
}

mixin Public {}
''';
      const library = '''
/// A thing.
final class Thing extends Base with _ThingGenerated {
  /// Makes one.
  Thing();

  /// Runs it.
  void run() {}
}
''';
      final mixins = collectPrivateMixins(generated);
      expect(mixins.keys, ['_ThingGenerated']);
      final page = collectApiPages(library, {
        'Thing',
      }, mixins: mixins)['Thing']!;
      expect(page, contains('double get level'));
      expect(page, contains('The level.'));
      expect(page, contains('void clear()'));
      expect(page, contains('void run()'));
      expect(page, isNot(contains('_hidden')));
    });

    test('parseExportsByUri keeps each export\'s names apart', () {
      expect(
        parseExportsByUri(
          "export 'src/a.dart' show A, B;\n"
          "export 'src/b.dart' show C;\n"
          "export 'src/c.dart';",
        ),
        {
          'src/a.dart': {'A', 'B'},
          'src/b.dart': {'C'},
        },
      );
    });
  });

  group('libraries as namespaces (#113)', () {
    test('a name both libraries export gets a page in each', () {
      final lib = Directory.systemTemp.createTempSync('emit_api_rst_');
      addTearDown(() => lib.deleteSync(recursive: true));
      Directory('${lib.path}/src').createSync();
      File(
        '${lib.path}/src/music.dart',
      ).writeAsStringSync('/// A musical scale.\nclass Scale {}\n');
      File(
        '${lib.path}/src/dsp_operators.dart',
      ).writeAsStringSync('/// Scales a signal.\nfinal class Scale {}\n');
      final engine = collectLibraryPages(
        lib: lib,
        library: publicLibraries.firstWhere((l) => l.file == 'yse.dart'),
        exportsByUri: parseExportsByUri("export 'src/music.dart' show Scale;"),
      );
      final dsp = collectLibraryPages(
        lib: lib,
        library: publicLibraries.firstWhere((l) => l.file == 'dsp.dart'),
        exportsByUri: parseExportsByUri(
          "export 'src/dsp_operators.dart' show Scale;",
        ),
      );
      expect(engine.pages.keys, ['scale']);
      expect(dsp.pages.keys, ['dsp/scale']);
      expect(engine.pages['scale'], startsWith('Scale\n=====\n'));
      expect(engine.pages['scale'], contains('A musical scale.'));
      expect(dsp.pages['dsp/scale'], startsWith('dsp.Scale\n=========\n'));
      expect(dsp.pages['dsp/scale'], contains('Scales a signal.'));
      expect(engine.emitted, {'Scale'});
      expect(dsp.emitted, {'Scale'});
    });

    test('a public class declared in a part file gets its page', () {
      final lib = Directory.systemTemp.createTempSync('emit_api_rst_');
      addTearDown(() => lib.deleteSync(recursive: true));
      Directory('${lib.path}/src').createSync();
      File('${lib.path}/src/a.dart').writeAsStringSync("part 'a_part.dart';\n");
      File('${lib.path}/src/a_part.dart').writeAsStringSync(
        "part of 'a.dart';\n\n/// In a part.\nclass InPart {}\n",
      );
      final found = collectLibraryPages(
        lib: lib,
        library: publicLibraries.first,
        exportsByUri: parseExportsByUri("export 'src/a.dart' show InPart;"),
      );
      expect(found.emitted, {'InPart'});
    });

    test('apiPageSlug files a namespaced page under its namespace', () {
      expect(apiPageSlug('OnePole'), 'one_pole');
      expect(apiPageSlug('OnePole', namespace: 'dsp'), 'dsp/one_pole');
    });
  });

  group('the real public surface', () {
    final lib = Directory('lib');
    final mixins = {
      for (final f in Directory('lib/src').listSync().whereType<File>())
        if (f.path.endsWith('.dart'))
          ...collectPrivateMixins(f.readAsStringSync()),
    };
    final pages = <String, String>{};
    final coverage = <String, List<String>>{};
    for (final library in publicLibraries) {
      final content = File('lib/${library.file}').readAsStringSync();
      final found = collectLibraryPages(
        lib: lib,
        library: library,
        exportsByUri: parseExportsByUri(content),
        mixins: mixins,
      );
      pages.addAll(found.pages);
      coverage[library.file] = coverageErrors(
        exports: parseReExports(content),
        emitted: found.emitted,
      );
    }

    test('a DSP processor page lists its generated members', () {
      expect(pages['dsp/one_pole'], startsWith('dsp.OnePole\n'));
      expect(pages['dsp/one_pole'], contains('double get frequency'));
      expect(pages['dsp/one_pole'], contains('int processSignal('));
    });

    test('every public library export gets an API page', () {
      for (final MapEntry(key: library, value: errors) in coverage.entries) {
        expect(errors, isEmpty, reason: 'lib/$library');
      }
    });

    test('every generated page is included from docs/source/api', () {
      final included = <String>{};
      final include = RegExp(r'^\.\. include:: _generated/(\S+)\.rst\s*$');
      for (final f in Directory(
        'docs/source/api',
      ).listSync().whereType<File>()) {
        if (!f.path.endsWith('.rst')) continue;
        for (final line in f.readAsLinesSync()) {
          final m = include.firstMatch(line);
          if (m != null) included.add(m.group(1)!);
        }
      }
      final orphans = pages.keys
          .where((slug) => !included.contains(slug))
          .toList();
      expect(orphans, isEmpty, reason: 'pages no .rst includes');
    });
  });
}
