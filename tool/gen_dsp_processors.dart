// Generates the plain accessors of the standalone DSP processors
// (package:yse/dsp.dart, #113) from the pinned engine's C headers.
//
// libYSE 3.2 exposes about 2150 `yse_dsp_*` processor functions over 14
// category headers. More than half of them have one of a few mechanical
// shapes: a get/set pair, a read-only getter, a no-result action, a
// one-in/one-out sample call, a block process call over host float arrays,
// and an snprintf-style list getter. This tool emits those as one private
// `base mixin _<Class>Generated on DspProcessor` per class, in a part file
// next to the hand-written library (`lib/src/dsp_<category>.g.dart`). The
// hand-written class mixes it in and adds the constructor and everything
// with a shape of its own (fixed-size array getters, multi-handle calls,
// static helpers, ...). Docs come from the header's own doc comment, with
// the C-only sentences ("... for a NULL handle") dropped; a member whose
// header doc is missing, or still reads as C after that, needs an entry in
// the spec's `docs` table, and the tool refuses to run without one.
//
// Usage (from the package root; no engine needed):
//   dart run tool/gen_dsp_processors.dart            # rewrite the files
//   dart run tool/gen_dsp_processors.dart --check    # exit 1 if stale
//   dart run tool/gen_dsp_processors.dart --report   # what is generated
//
// The output is deterministic: classes and members in header order, then
// `dart format`. The spec (classes, names, docs, optional outputs) lives in
// tool/dsp_processor_spec.dart.

// ignore_for_file: avoid_print

import 'dart:io';

import 'dsp_processor_spec.dart';

const _headerDir = 'third_party/yse-soundengine/YseEngine/c_api/include/yse_c';

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final report = args.contains('--report');
  var stale = false;
  for (final category in dspCategories) {
    final header = File('$_headerDir/${category.header}');
    if (!header.existsSync()) {
      stderr.writeln('Header not found: ${header.path}');
      exitCode = 66;
      return;
    }
    final functions = parseHeader(header.readAsStringSync());
    final GeneratedCategory gen;
    try {
      gen = generateCategory(category, functions);
    } on FormatException catch (e) {
      stderr.writeln('${category.header}: ${e.message}');
      exitCode = 1;
      return;
    }
    if (report) {
      print(
        '${category.header}: ${functions.length} functions, '
        '${gen.generated.length} generated, ${gen.handWritten.length} '
        'hand-written',
      );
      for (final name in gen.handWritten) {
        print('  hand: $name');
      }
    }
    final formatted = await _format(gen.source);
    final out = File('lib/src/${category.generatedFile}');
    final current = out.existsSync()
        ? out.readAsStringSync().replaceAll('\r\n', '\n')
        : null;
    if (check) {
      if (current != formatted) {
        stderr.writeln(
          '${out.path} is stale: run tool/gen_dsp_processors.dart',
        );
        stale = true;
      }
    } else if (current != formatted) {
      out.writeAsStringSync(formatted);
      print('Wrote ${out.path}');
    }
  }
  if (stale) exitCode = 1;
}

/// The `dart` CLI of the running SDK. The tests run this tool on the
/// standalone VM (`dartvm`, see test/support/dart_script.dart), which has no
/// `format` command, so a `dartvm` is swapped for the `dart` next to it.
String _dartExecutable() {
  final exe = File(Platform.resolvedExecutable);
  if (!exe.uri.pathSegments.last.startsWith('dartvm')) return exe.path;
  final name = Platform.isWindows ? 'dart.exe' : 'dart';
  return '${exe.parent.path}${Platform.pathSeparator}$name';
}

Future<String> _format(String source) async {
  // Format inside the package so `dart format` uses the package's language
  // version (and so its style) rather than the SDK default.
  await Directory('.dart_tool').create();
  final tmp = await Directory('.dart_tool').createTemp('gen_dsp_');
  try {
    final f = File('${tmp.path}/out.dart');
    await f.writeAsString(source);
    final r = await Process.run(_dartExecutable(), ['format', f.path]);
    if (r.exitCode != 0) {
      throw StateError('dart format failed: ${r.stdout}\n${r.stderr}');
    }
    return (await f.readAsString()).replaceAll('\r\n', '\n');
  } finally {
    await tmp.delete(recursive: true);
  }
}

// ─── the C header model ─────────────────────────────────────────────────

/// One parameter of a C prototype: its type with whitespace normalised
/// (`const float*`, `unsigned int`, `float* const*`) and its name.
final class CParam {
  /// A parameter of [type] called [name].
  const CParam(this.type, this.name);

  /// The C type, `*` attached to the type.
  final String type;

  /// The C name.
  final String name;

  @override
  String toString() => '$type $name';
}

/// One `YSE_C_API` prototype with the doc comment right above it.
final class CFunction {
  /// A prototype.
  const CFunction(this.name, this.returnType, this.params, this.doc);

  /// The C name (`yse_dsp_one_pole_set_frequency`).
  final String name;

  /// The C return type.
  final String returnType;

  /// The parameters, in order.
  final List<CParam> params;

  /// The `/** ... */` comment right above the prototype, as one line of
  /// text, or null.
  final String? doc;

  /// The bindings method name (the generated bindings strip `yse_`).
  String get bindingName => name.substring(4);

  @override
  String toString() => '$returnType $name(${params.join(', ')})';
}

final _prototype = RegExp(
  r'(?:/\*\*((?:(?!\*/).)*?)\*/\s*)?YSE_C_API\s+([^;(]*?)\s*\b(yse_\w+)\s*\(([^)]*)\)\s*;',
  dotAll: true,
);

/// Every `YSE_C_API` prototype in [source], in order.
List<CFunction> parseHeader(String source) => [
  for (final m in _prototype.allMatches(source))
    CFunction(
      m.group(3)!,
      _normaliseType(m.group(2)!),
      _parseParams(m.group(4)!),
      _docText(m.group(1)),
    ),
];

String _normaliseType(String type) => type
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'\s*\*'), '*')
    .replaceAll(RegExp(r'\*(?=\w)'), '* ')
    .trim();

List<CParam> _parseParams(String text) {
  final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.isEmpty || t == 'void') return const [];
  return [
    for (final part in t.split(','))
      () {
        final m = RegExp(r'^(.*?)\s*\b(\w+)$').firstMatch(part.trim())!;
        return CParam(_normaliseType(m.group(1)!), m.group(2)!);
      }(),
  ];
}

String? _docText(String? raw) {
  if (raw == null) return null;
  final text = raw
      .split('\n')
      .map((l) => l.trim().replaceFirst(RegExp(r'^\*\s?'), ''))
      .join(' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return text.isEmpty ? null : text;
}

// ─── classification ─────────────────────────────────────────────────────

const _scalarTypes = {'float', 'double', 'unsigned int', 'int'};

bool _isEnum(String type) => dspEnums.containsKey(type);

bool _isScalar(String type) => _scalarTypes.contains(type) || _isEnum(type);

bool _isHandle(CParam p) => p.type == 'YseDspProcessor*';

/// What the generator made of one header.
final class GeneratedCategory {
  /// The part file, unformatted.
  final String source;

  /// The C functions the part file wraps.
  final List<String> generated;

  /// The C functions left to the hand-written library.
  final List<String> handWritten;

  /// The result of a run.
  GeneratedCategory(this.source, this.generated, this.handWritten);
}

/// Renders the part file of [category] from its header's [functions].
///
/// Throws [FormatException] when the spec and the header disagree: a class
/// with no constructor, a member without docs, two members with one name.
GeneratedCategory generateCategory(
  DspCategory category,
  List<CFunction> functions,
) {
  final byName = {for (final f in functions) f.name: f};
  for (final name in [
    ...category.handWritten,
    ...category.docs.keys,
    ...category.names.keys,
    ...category.optionalOutputs.keys,
  ]) {
    if (!byName.containsKey(name)) {
      throw FormatException('spec names $name, which the header lacks');
    }
  }
  // Class token → its functions, by the longest constructor prefix.
  final tokens = [
    for (final f in functions)
      if (f.name.endsWith('_create'))
        f.name.substring('yse_dsp_'.length, f.name.length - '_create'.length),
  ]..sort((a, b) => b.length.compareTo(a.length));
  for (final token in category.classes.keys) {
    if (!tokens.contains(token)) {
      throw FormatException('no yse_dsp_${token}_create for class $token');
    }
  }
  for (final token in tokens) {
    if (!category.classes.containsKey(token)) {
      throw FormatException('yse_dsp_${token}_create has no class in the spec');
    }
  }
  final members = <String, List<CFunction>>{
    for (final t in category.classes.keys) t: [],
  };
  final handWritten = <String>[];
  for (final f in functions) {
    final token = tokens.firstWhere(
      (t) => f.name.startsWith('yse_dsp_${t}_'),
      orElse: () => throw FormatException('${f.name} belongs to no class'),
    );
    members[token]!.add(f);
  }

  final generated = <String>[];
  final problems = <String>[];
  final out = StringBuffer()
    ..writeln('// GENERATED FILE — DO NOT EDIT.')
    ..writeln('// Regenerate with `dart run tool/gen_dsp_processors.dart`.')
    ..writeln('// Source: ${category.header} of the pinned engine.')
    ..writeln()
    ..writeln("part of '${category.library}';")
    ..writeln();
  for (final MapEntry(key: token, value: fns) in members.entries) {
    final dartClass = category.classes[token]!;
    final cls = _ClassGen(category, token, dartClass, fns);
    cls.run();
    problems.addAll(cls.problems);
    generated.addAll(cls.generated);
    handWritten.addAll(cls.handWritten);
    out
      ..writeln('/// The generated accessors of [$dartClass].')
      ..writeln('base mixin _${dartClass}Generated on DspProcessor {')
      ..write(cls.body)
      ..writeln('}')
      ..writeln();
  }
  if (problems.isNotEmpty) throw FormatException(problems.join('\n'));
  return GeneratedCategory(out.toString(), generated, handWritten);
}

final class _ClassGen {
  _ClassGen(this.category, this.token, this.dartClass, this.functions);

  final DspCategory category;
  final String token;
  final String dartClass;
  final List<CFunction> functions;

  final generated = <String>[];
  final handWritten = <String>[];
  final body = StringBuffer();
  final problems = <String>[];
  final _memberNames = <String>{};

  late final _byName = {for (final f in functions) f.name: f};

  String _suffix(CFunction f) => f.name.substring('yse_dsp_${token}_'.length);

  void run() {
    final consumed = <String>{};
    for (var f in functions) {
      if (consumed.contains(f.name)) continue;
      // A setter declared before its getter: generate the pair now.
      if (_suffix(f).startsWith('set_')) {
        final getter = _byName[f.name.replaceFirst('_set_', '_get_')];
        if (getter != null && _setterFor(getter) == f) {
          consumed.add(getter.name);
          f = getter;
        }
      }
      if (!_tryGenerate(f, consumed)) handWritten.add(f.name);
    }
  }

  /// The setter [getter] forms a property (or indexed pair) with: same
  /// leading parameters plus the value, of the getter's type.
  CFunction? _setterFor(CFunction getter) {
    if (category.handWritten.contains(getter.name)) return null;
    if (getter.params.isEmpty || !_isHandle(getter.params.first)) return null;
    if (!getter.params.skip(1).every((p) => _isScalar(p.type))) return null;
    if (!_isScalar(getter.returnType)) return null;
    final setter = _byName[getter.name.replaceFirst('_get_', '_set_')];
    if (setter == null ||
        category.handWritten.contains(setter.name) ||
        setter.returnType != 'void' ||
        setter.params.length != getter.params.length + 1 ||
        setter.params.last.type != getter.returnType) {
      return null;
    }
    for (var i = 0; i < getter.params.length; i++) {
      if (setter.params[i].type != getter.params[i].type) return null;
    }
    return setter;
  }

  bool _tryGenerate(CFunction f, Set<String> consumed) {
    if (category.handWritten.contains(f.name)) return false;
    if (f.name.endsWith('_create')) return false;
    if (f.params.isEmpty || !_isHandle(f.params.first)) return false;
    final rest = f.params.sublist(1);
    if (rest.any(_isHandle)) return false;
    final suffix = _suffix(f);
    final allScalar = rest.every((p) => _isScalar(p.type));

    // get_X (+ set_X): a property, an indexed pair or a read-only getter.
    if (suffix.startsWith('get_') && allScalar && _isScalar(f.returnType)) {
      final setter = _setterFor(f);
      if (setter != null) {
        consumed.add(setter.name);
        _pair(f, setter);
        generated.addAll([f.name, setter.name]);
      } else {
        _reader(f);
        generated.add(f.name);
      }
      return true;
    }
    // set_X without a getter, or any other void call: a method.
    if (f.returnType == 'void' && allScalar) {
      _action(f);
      generated.add(f.name);
      return true;
    }
    if (suffix == 'process_sample' &&
        f.returnType == 'float' &&
        rest.length == 1 &&
        rest.single.type == 'float') {
      _processSample(f);
      generated.add(f.name);
      return true;
    }
    if (suffix.startsWith('process') && _isBlockProcess(f)) {
      _processBlock(f);
      generated.add(f.name);
      return true;
    }
    if (suffix.startsWith('get_') && _isListGetter(f)) {
      _listGetter(f);
      generated.add(f.name);
      return true;
    }
    return false;
  }

  // ─── naming and types ──────────────────────────────────────────────────

  // Members of DspProcessor (and Object) a generated member must not hide.
  static const _reserved = {
    'handle',
    'isDisposed',
    'dispose',
    'hashCode',
    'runtimeType',
    'toString',
  };

  String _claim(String name, CFunction f) {
    if (_reserved.contains(name) || !_memberNames.add(name)) {
      throw FormatException(
        '$dartClass has two members called $name (${f.name}); rename one '
        'in the spec',
      );
    }
    return name;
  }

  String _memberName(CFunction f, String fallback) =>
      category.names[f.name] ?? fallback;

  bool _isBool(CFunction f, CParam? p) {
    if (category.bools.contains(f.name)) return true;
    if (p != null && p.type == 'int' && p.name == 'on') return true;
    // An int query documented as "Whether ..." is a flag.
    if (p == null &&
        f.returnType == 'int' &&
        (f.doc ?? '').startsWith('Whether')) {
      return true;
    }
    return false;
  }

  String _dartType(String cType, {bool asBool = false}) {
    if (asBool) return 'bool';
    if (_isEnum(cType)) return dspEnums[cType]!;
    return switch (cType) {
      'float' || 'double' => 'double',
      'unsigned int' || 'int' => 'int',
      _ => throw FormatException('no Dart type for $cType'),
    };
  }

  /// The expression passing Dart [name] of C [p] to the bindings.
  String _toNative(CParam p, String name, {bool asBool = false}) {
    if (asBool) return '$name ? 1 : 0';
    if (_isEnum(p.type)) return '$name.native';
    if (p.type == 'unsigned int') return "checkUnsigned($name, '$name')";
    return name;
  }

  /// The expression turning a C [type] result [call] into Dart.
  String _fromNative(String type, String call, {bool asBool = false}) {
    if (asBool) return '$call != 0';
    if (_isEnum(type)) return '${dspEnums[type]}.fromNative($call)';
    return call;
  }

  // ─── docs ──────────────────────────────────────────────────────────────

  String _doc(List<CFunction> sources, {String? lead}) {
    String? text;
    for (final f in sources) {
      final override = category.docs[f.name];
      if (override != null) {
        text = override;
        break;
      }
    }
    if (text == null) {
      final parts = <String>[];
      for (final f in sources) {
        final clean = _cleanDoc(f.doc);
        if (clean != null && !parts.contains(clean)) parts.add(clean);
      }
      text = parts.isEmpty
          ? dspCommonDocs[_suffix(sources.first)]
          : parts.join(' ');
      if (text != null &&
          RegExp(
            r'NULL|yse_|YSE_|list getter|this header|\b[A-Z][A-Z_]{3,}\b',
          ).hasMatch(text)) {
        problems.add(
          '${sources.first.name}: the header doc reads as C ("$text"); '
          'add a docs entry to the spec',
        );
      }
    }
    final full = [?lead, ?text].join(' ').trim();
    if (full.isEmpty) {
      problems.add(
        '${sources.map((f) => f.name).join(' / ')} has no header doc; add a '
        'docs entry to the spec',
      );
    }
    return wrapDoc(full, indent: '  ');
  }

  // ─── member shapes ─────────────────────────────────────────────────────

  String _base(String suffix) => camelCase(
    suffix.startsWith('get_') || suffix.startsWith('set_')
        ? suffix.substring(4)
        : suffix,
  );

  void _pair(CFunction getter, CFunction setter) {
    final value = setter.params.last;
    final asBool =
        _isBool(getter, null) ||
        _isBool(setter, value) ||
        _isBool(setter, null);
    final type = _dartType(getter.returnType, asBool: asBool);
    final keys = getter.params.sublist(1);
    final call = 'bindings.${getter.bindingName}';
    final setCall = 'bindings.${setter.bindingName}';
    if (keys.isEmpty) {
      final name = _claim(_memberName(getter, _base(_suffix(getter))), getter);
      body
        ..write(_doc([setter, getter]))
        ..writeln(
          '  $type get $name => '
          '${_fromNative(getter.returnType, '$call(handle)', asBool: asBool)};',
        )
        ..writeln(
          '  set $name($type value) => $setCall(handle, '
          '${_toNative(value, 'value', asBool: asBool)});',
        )
        ..writeln();
      return;
    }
    final name = _claim(_memberName(getter, _base(_suffix(getter))), getter);
    final setName = _claim(
      _memberName(setter, 'set${pascalCase(name)}'),
      setter,
    );
    final keyParams = [
      for (final k in keys) '${_dartType(k.type)} ${camelCase(k.name)}',
    ].join(', ');
    final keyArgs = [
      for (final k in keys) _toNative(k, camelCase(k.name)),
    ].join(', ');
    final valueName = camelCase(value.name);
    body
      ..write(_doc([setter, getter]))
      ..writeln(
        '  $type $name($keyParams) => '
        '${_fromNative(getter.returnType, '$call(handle, $keyArgs)', asBool: asBool)};',
      )
      ..writeln()
      ..write(
        wrapDoc(
          'Sets what [$name] reads for '
          '${keys.map((k) => '`${camelCase(k.name)}`').join(', ')} to '
          '`$valueName`.',
          indent: '  ',
        ),
      )
      ..writeln(
        '  void $setName($keyParams, $type $valueName) => '
        '$setCall(handle, $keyArgs, '
        '${_toNative(value, valueName, asBool: asBool)});',
      )
      ..writeln();
  }

  void _reader(CFunction f) {
    final asBool = _isBool(f, null);
    final type = _dartType(f.returnType, asBool: asBool);
    final keys = f.params.sublist(1);
    final name = _claim(_memberName(f, _base(_suffix(f))), f);
    final call = 'bindings.${f.bindingName}';
    if (keys.isEmpty) {
      body
        ..write(_doc([f]))
        ..writeln(
          '  $type get $name => '
          '${_fromNative(f.returnType, '$call(handle)', asBool: asBool)};',
        )
        ..writeln();
      return;
    }
    final (params, args) = _scalarParams(f, keys);
    body
      ..write(_doc([f]))
      ..writeln(
        '  $type $name($params) => '
        '${_fromNative(f.returnType, '$call(handle, $args)', asBool: asBool)};',
      )
      ..writeln();
  }

  void _action(CFunction f) {
    final params = f.params.sublist(1);
    final name = _claim(_memberName(f, camelCase(_suffix(f))), f);
    final (decl, args) = _scalarParams(f, params);
    body
      ..write(_doc([f]))
      ..writeln(
        '  void $name($decl) => '
        'bindings.${f.bindingName}(handle${args.isEmpty ? '' : ', $args'});',
      )
      ..writeln();
  }

  /// The Dart parameter list and native argument list of scalar [params]:
  /// positional for up to two (after any leading index), named otherwise.
  (String, String) _scalarParams(CFunction f, List<CParam> params) {
    const indexNames = {'band', 'index', 'section', 'filter'};
    var lead = 0;
    while (lead < params.length &&
        params[lead].type == 'unsigned int' &&
        indexNames.contains(params[lead].name)) {
      lead++;
    }
    final named = params.length - lead > 2;
    final positional = <String>[];
    final namedDecl = <String>[];
    final args = <String>[];
    for (var i = 0; i < params.length; i++) {
      final p = params[i];
      final asBool = _isBool(f, p);
      final dartName = camelCase(p.name);
      final decl = '${_dartType(p.type, asBool: asBool)} $dartName';
      if (named && i >= lead) {
        namedDecl.add('required $decl');
      } else {
        positional.add(decl);
      }
      args.add(_toNative(p, dartName, asBool: asBool));
    }
    final decl = [
      ...positional,
      if (namedDecl.isNotEmpty) '{${namedDecl.join(', ')}}',
    ].join(', ');
    return (decl, args.join(', '));
  }

  void _processSample(CFunction f) {
    final name = _claim(_memberName(f, 'processSample'), f);
    body
      ..write(
        _doc(
          [f],
          lead:
              'Runs one sample, [input], through the processor and returns the output.',
        ),
      )
      ..writeln(
        '  double $name(double input) => '
        'bindings.${f.bindingName}(handle, input);',
      )
      ..writeln();
  }

  bool _isBlockProcess(CFunction f) {
    if (f.returnType != 'unsigned int') return false;
    final rest = f.params.sublist(1);
    if (rest.isEmpty ||
        rest.last.type != 'unsigned int' ||
        rest.last.name != 'length') {
      return false;
    }
    final arrays = rest.sublist(0, rest.length - 1);
    if (arrays.isEmpty) return false;
    // Inputs (const float*) first, then outputs (float*).
    var seenOutput = false;
    for (final a in arrays) {
      if (a.type == 'const float*') {
        if (seenOutput) return false;
      } else if (a.type == 'float*') {
        seenOutput = true;
      } else {
        return false;
      }
    }
    return seenOutput;
  }

  void _processBlock(CFunction f) {
    final arrays = f.params.sublist(1, f.params.length - 1);
    final optional = category.optionalOutputs[f.name] ?? const <String>{};
    final inputs = arrays.where((a) => a.type == 'const float*').toList();
    final outputs = arrays.where((a) => a.type == 'float*').toList();
    for (final o in optional) {
      if (!outputs.any((a) => a.name == o)) {
        throw FormatException('${f.name} has no output $o');
      }
    }
    String dartName(CParam a) => switch (a.name) {
      'in' => 'input',
      'out' => 'output',
      _ => camelCase(a.name),
    };
    final positional = <CParam>[
      ...inputs.where((a) => a.name == 'in'),
      if (outputs.length == 1 && outputs.single.name == 'out') outputs.single,
    ];
    final named = [
      for (final a in arrays)
        if (!positional.contains(a)) a,
    ];
    final required = [
      for (final a in arrays)
        if (!optional.contains(a.name)) a,
    ];
    final first = required.isEmpty ? null : required.first;
    final name = _claim(_memberName(f, camelCase(_suffix(f))), f);

    final decl = [
      for (final a in positional) 'DspBlock ${dartName(a)}',
      '{${[for (final a in named) optional.contains(a.name) ? 'DspBlock? ${dartName(a)}' : 'required DspBlock ${dartName(a)}', first == null ? 'required int length' : 'int? length'].join(', ')}}',
    ].join(', ');

    final lines = <String>[];
    if (first == null) {
      lines.add("    final n = checkUnsigned(length, 'length');");
    } else {
      lines.add('    final n = DspBlock.span(length, ${dartName(first)});');
    }
    for (final a in required) {
      if (a == first) continue;
      lines.add("    DspBlock.check(n, ${dartName(a)}, '${dartName(a)}');");
    }
    final args = [
      for (final a in arrays)
        optional.contains(a.name)
            ? "DspBlock.optional(n, ${dartName(a)}, '${dartName(a)}')"
            : '${dartName(a)}.pointer',
    ].join(', ');
    final nullable = [
      for (final a in arrays)
        if (optional.contains(a.name)) dartName(a),
    ];
    if (nullable.isEmpty) {
      lines.add('    return bindings.${f.bindingName}(handle, $args, n);');
    } else {
      // A nullable block is not kept alive by the Finalizable rule (its
      // static type is not a subtype of Finalizable): fence it.
      lines
        ..add(
          '    final written = bindings.${f.bindingName}(handle, $args, n);',
        )
        ..addAll([for (final b in nullable) '    keepAlive($b);'])
        ..add('    return written;');
    }

    final signals = inputs.where((a) => a.name != 'in').map(dartName).toList();
    final outs = outputs.map(dartName).toList();
    final hasIn = inputs.any((a) => a.name == 'in');
    final lead = StringBuffer();
    if (hasIn) {
      lead.write(
        'Runs [length] samples of [input] (by default all of it) through the '
        'processor',
      );
    } else {
      lead.write('Produces [length] samples');
    }
    if (signals.isNotEmpty) {
      lead.write(
        ', reading ${_list(signals)} per sample (one value per sample, '
        'which also updates the matching ${signals.length == 1 ? 'setting' : 'settings'})',
      );
    }
    if (outs.length == 1) {
      lead.write(', into [${outs.single}]');
    } else {
      lead.write(', into ${_list(outs)}');
    }
    lead.write('.');
    if (optional.isNotEmpty) {
      lead.write(
        ' ${optional.length == outs.length ? 'Every output' : _list([for (final o in outputs)
                if (optional.contains(o.name)) dartName(o)])} '
        'is optional: pass only the ones you read.',
      );
    }
    lead.write(
      ' Every block must hold at least [length] samples, and an output may '
      'be an input block (in place). Returns the number of samples written.',
    );
    body
      ..write(_doc([f], lead: lead.toString()))
      ..writeln('  int $name($decl) {')
      ..writeln(lines.join('\n'))
      ..writeln('  }')
      ..writeln();
  }

  bool _isListGetter(CFunction f) {
    if (f.returnType != 'unsigned int') return false;
    final rest = f.params.sublist(1);
    if (rest.length < 2) return false;
    final out = rest[rest.length - 2];
    final cap = rest.last;
    return (out.type == 'float*' || out.type == 'double*') &&
        cap.type == 'unsigned int' &&
        cap.name == 'capacity' &&
        rest.sublist(0, rest.length - 2).every((p) => _isScalar(p.type));
  }

  void _listGetter(CFunction f) {
    final rest = f.params.sublist(1);
    final out = rest[rest.length - 2];
    final keys = rest.sublist(0, rest.length - 2);
    final isDouble = out.type == 'double*';
    final name = _claim(_memberName(f, _base(_suffix(f))), f);
    final (decl, args) = _scalarParams(f, keys);
    final reader = isDouble ? 'readDoubleList' : 'readFloatList';
    final type = isDouble ? 'Float64List' : 'Float32List';
    body
      ..write(_doc([f]))
      ..writeln(
        '  $type $name($decl) => $reader((out, capacity) => '
        'bindings.${f.bindingName}(handle, ${args.isEmpty ? '' : '$args, '}out, capacity));',
      )
      ..writeln();
  }
}

String _list(List<String> names) {
  final refs = [for (final n in names) '[$n]'];
  if (refs.length == 1) return refs.single;
  return '${refs.sublist(0, refs.length - 1).join(', ')} and ${refs.last}';
}

/// [doc] with the sentences that only make sense in C dropped: the ones
/// about a NULL handle or array, which the typed Dart API never passes.
String? _cleanDoc(String? doc) {
  if (doc == null) return null;
  // A sentence ends at a full stop that is not part of a `..` range.
  final sentences = doc
      .split(RegExp(r'(?<=(?<!\.)\.)\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .where((s) => !s.contains('NULL'))
      .toList();
  if (sentences.isEmpty) return null;
  return sentences.join(' ');
}

/// `snake_case` → `camelCase`.
String camelCase(String snake) {
  final parts = snake.split('_').where((p) => p.isNotEmpty).toList();
  return [
    parts.first,
    for (final p in parts.skip(1)) p[0].toUpperCase() + p.substring(1),
  ].join();
}

/// `camelCase` or `snake_case` → `PascalCase`.
String pascalCase(String name) {
  final c = name.contains('_') ? camelCase(name) : name;
  return c[0].toUpperCase() + c.substring(1);
}

/// [text] as `///` lines of at most 80 columns after [indent].
String wrapDoc(String text, {String indent = ''}) {
  final width = 80 - indent.length - 4;
  final out = StringBuffer();
  for (final paragraph in text.split('\n\n')) {
    if (out.isNotEmpty) out.writeln('$indent///');
    var line = '';
    for (final word in paragraph.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      if (line.isEmpty) {
        line = word;
      } else if (line.length + 1 + word.length <= width) {
        line = '$line $word';
      } else {
        out.writeln('$indent/// $line');
        line = word;
      }
    }
    if (line.isNotEmpty) out.writeln('$indent/// $line');
  }
  return out.toString();
}
