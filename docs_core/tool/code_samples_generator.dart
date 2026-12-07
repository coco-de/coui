/// 표시 코드 샘플(`lib/previews/examples/{flutter,web}/**/*_code.dart`)을
/// 계산·직렬화하는 순수 로직.
///
/// 문서 사이트와 앱은 프리뷰 옆에 그 프리뷰의 코드를 보여 준다. 프리뷰는
/// `lib/previews/{flutter,web}_registry.dart` 가 변형마다 고른 예제 클래스를
/// 실행하고, 코드는 `xxxCode(variant)` 가 돌려주는 문자열이다. 이 파일은 그
/// 문자열을 **프리뷰가 실행하는 바로 그 예제 파일**에서 잘라 낸다 — 손으로
/// 옮겨 적은 사본은 예제가 바뀔 때 따라오지 않는다.
///
/// 변형과 예제 클래스의 대응은 여기에 다시 적지 않고 프리뷰 레지스트리의
/// `switch` 에서 읽는다. 프리뷰에 변형을 더하면 샘플도 생긴다.
///
/// `dart:io` 와 `analyzer` 를 쓰므로 `lib/` 가 아니라 `tool/` 에 산다
/// (`deprecation_status_generator.dart` 와 같은 이유).
/// `test/registry/code_samples_sync_test.dart` 가 같은 함수를 다시 불러
/// 커밋된 파일과 대조한다.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:pub_semver/pub_semver.dart';

/// 재생성 명령 — 생성 파일의 머리말과 어긋남 메시지가 같은 문자열을 쓴다.
const String kCodeSamplesCommand = 'cd docs_core && dart run tool/gen_code_samples.dart';

/// 예제 소스가 쓰인 언어 버전 — `pubspec.yaml` 의 SDK 제약 하한.
///
/// `parseString` 은 따로 말하지 않으면 analyzer 가 아는 **최신** 언어로
/// 읽는다. 소스는 툴체인이 바뀐다고 바뀌지 않으므로 쓰인 언어 그대로 읽는다
/// (`packages/coui_core/bin/figma_reader/parse_source.dart` 와 같은 이유).
final Version kExampleLanguageVersion = Version(3, 11, 0);

/// 한 플랫폼의 입력 — 경로는 모두 docs_core 패키지 루트 기준이다.
final class SamplePlatform {
  const SamplePlatform({
    required this.name,
    required this.title,
    required this.previewRegistry,
    required this.previewMap,
    required this.codeRegistry,
    required this.codeMap,
  });

  /// 예제 디렉터리 이름 — `flutter` · `web`.
  final String name;

  /// 생성 파일의 주석에 쓰는 이름 — `Flutter` · `Web`.
  final String title;

  /// 변형마다 예제 클래스를 고르는 프리뷰 레지스트리 파일.
  final String previewRegistry;

  /// 그 파일에서 `'이름': _xxxPreview` 를 담은 맵 변수.
  final String previewMap;

  /// `'이름': xxxCode` 를 담은 코드 레지스트리 파일.
  final String codeRegistry;

  /// 그 파일의 맵 변수.
  final String codeMap;

  /// 예제 소스와 생성 파일이 사는 디렉터리.
  String get examples => 'lib/previews/examples/$name';

  /// 생성 파일을 다시 내보내는 배럴.
  String get barrel => '$examples/code_examples.dart';
}

/// 문서가 다루는 두 플랫폼.
const List<SamplePlatform> kSamplePlatforms = [
  SamplePlatform(
    name: 'flutter',
    title: 'Flutter',
    previewRegistry: 'lib/previews/flutter_registry.dart',
    previewMap: '_kFlutterComponentBuilders',
    codeRegistry: 'lib/previews/flutter_code_registry.dart',
    codeMap: 'kFlutterCodeSnippetRegistry',
  ),
  SamplePlatform(
    name: 'web',
    title: 'Web',
    previewRegistry: 'lib/previews/web_registry.dart',
    previewMap: '_kRawWebPreviewRegistry',
    codeRegistry: 'lib/previews/code_registry.dart',
    codeMap: 'kCodeSnippetRegistry',
  ),
];

/// 샘플이 "프리뷰가 실행하는 예제 파일의 글" 과 달라지는 변형.
///
/// 예외는 이 형의 목록 한 곳([kSampleExceptions])에만, 사유와 함께 둔다.
/// 어느 플랫폼에서도 쓰이지 않는 항목이 있으면 생성이 실패한다 — 사라진
/// 변형의 예외가 남지 않는다.
final class SampleException {
  /// 샘플이 예제 파일이 아니라 [expression] 이 내는 문자열인 변형.
  const SampleException.computed({
    required this.component,
    required this.variant,
    required String this.expression,
    required String this.import,
    required this.reason,
  });

  /// 프리뷰가 예제 생성자에 인자를 넘기는 변형. 샘플은 예제 파일 그대로라
  /// 그 인자가 보이지 않는다.
  const SampleException.arguments({
    required this.component,
    required this.variant,
    required this.reason,
  }) : expression = null,
       import = null;

  /// 레지스트리의 컴포넌트 이름.
  final String component;

  /// 그 컴포넌트의 변형 이름 — `null` 은 `_` 팔이다.
  final String? variant;

  /// 샘플 문자열을 내는 Dart 식. 예제 파일을 보여 주는 예외면 `null`.
  final String? expression;

  /// [expression] 이 쓰는 파일 — `lib/previews/examples/` 기준 경로.
  final String? import;

  /// 왜 예외인지.
  final String reason;

  @override
  String toString() => "'$component' 의 '${variant ?? '_'}'";
}

/// 지금 있는 예외.
const List<SampleException> kSampleExceptions = [
  SampleException.computed(
    component: 'mockup',
    variant: 'inspector',
    expression: 'MockupInspection().code',
    import: 'mockup_inspection.dart',
    reason:
        '인스펙터는 조작부에서 고른 기기를 그리는 코드를 보여 준다. 그 코드는 두 플랫폼이 '
        '함께 쓰는 MockupInspection 이 계산하고, 예제 파일은 조작부 자체다.',
  ),
  SampleException.arguments(
    component: 'app-bar',
    variant: 'glass',
    reason:
        '폴더블 예제를 `controlRail: false` 로 다시 쓴다. 그 값을 받는 생성자가 '
        '샘플에 그대로 보인다.',
  ),
];

/// 프리뷰 레지스트리의 `switch` 팔 하나 — `'chain' => const ButtonChainExample()`.
final class PreviewArm {
  const PreviewArm({
    required this.variants,
    required this.example,
    required this.arguments,
  });

  /// 이 팔이 받는 변형 이름. `null` 은 그 밖의 모든 값(`_`)이다.
  final List<String?> variants;

  /// 이 팔이 만드는 예제 클래스의 이름.
  final String example;

  /// 예제 생성자에 넘기는 인자의 소스 — 없으면 빈 문자열.
  final String arguments;

  /// `_` 를 받는 팔인지.
  bool get isDefault => variants.contains(null);
}

/// 한 팔이 보여 주는 것.
final class SampleArm {
  const SampleArm({
    required this.variants,
    required this.value,
    this.source,
    this.text,
    this.imports = const [],
  });

  /// 이 팔이 받는 변형 이름 — `null` 은 그 밖의 모든 값이다.
  final List<String?> variants;

  /// 생성 파일에서 이 팔이 돌려주는 식 — 상수 이름이거나 예외의 식.
  final String value;

  /// 글을 잘라 온 예제 파일(플랫폼의 예제 디렉터리 기준). 계산되는 샘플이면
  /// `null`.
  final String? source;

  /// 보여 줄 글. 계산되는 샘플이면 `null`.
  final String? text;

  /// 예제 파일의 `import` 지시문 — 파일에 쓰인 순서대로. [text] 는 지시문을
  /// 뺀 글이라, 그 글이 무엇을 import 해야 컴파일되는지는 여기에만 남는다.
  /// 계산되는 샘플이면 비어 있다.
  final List<SampleImport> imports;
}

/// 예제 파일의 `import` 지시문 하나.
final class SampleImport {
  const SampleImport({required this.uri, required this.directive});

  /// 가리키는 곳 — `package:coui_flutter/coui_flutter.dart`.
  final String uri;

  /// 파일에 쓰인 그대로 — `import '…' as prefix show Name;`.
  final String directive;
}

/// 한 컴포넌트의 코드 함수가 돌려줄 것.
final class ComponentSamples {
  const ComponentSamples({
    required this.component,
    required this.function,
    required this.file,
    required this.arms,
    required this.imports,
  });

  /// 레지스트리의 컴포넌트 이름.
  final String component;

  /// 코드 레지스트리가 부르는 함수 이름.
  final String function;

  /// 함수가 놓이는 생성 파일 — 패키지 루트 기준 경로.
  final String file;

  /// 프리뷰 레지스트리와 같은 순서의 팔.
  final List<SampleArm> arms;

  /// 계산되는 샘플이 쓰는 import — 생성 파일 기준 경로.
  final Set<String> imports;
}

/// 줄 끝을 `\n` 으로 맞춰 읽는다 — 체크아웃이 줄 끝을 바꿔도 같은 글이다.
String readSampleFile(File file) => file.readAsStringSync().replaceAll('\r\n', '\n');

/// [source] 를 예제가 쓰인 언어로 읽는다. 구문 오류는 [FormatException] 이다.
CompilationUnit _parse(String source, String path) {
  final result = parseString(
    content: source,
    path: path,
    throwIfDiagnostics: false,
    featureSet: FeatureSet.fromEnableFlags2(
      sdkLanguageVersion: kExampleLanguageVersion,
      flags: const [],
    ),
  );
  if (result.errors.isNotEmpty) {
    final first = result.errors.first;
    final line = result.lineInfo.getLocation(first.offset).lineNumber;
    throw FormatException('$path:$line: ${first.message}');
  }
  return result.unit;
}

Never _fail(String path, AstNode node, CompilationUnit unit, String message) {
  final line = unit.lineInfo.getLocation(node.offset).lineNumber;
  throw FormatException('$path:$line: $message');
}

/// [unit] 의 최상위 맵 [mapName] 에서 `'이름': 식별자` 항목을 읽는다.
Map<String, String> _readNameMap(CompilationUnit unit, {required String mapName, required String path}) {
  for (final declaration in unit.declarations.whereType<TopLevelVariableDeclaration>()) {
    for (final variable in declaration.variables.variables) {
      if (variable.name.lexeme != mapName) continue;
      final literal = variable.initializer;
      if (literal is! SetOrMapLiteral) {
        _fail(path, variable, unit, '$mapName 은 맵 리터럴이어야 한다');
      }
      final entries = <String, String>{};
      for (final element in literal.elements) {
        if (element is! MapLiteralEntry) {
          _fail(path, element, unit, "$mapName 의 항목은 `'이름': 함수` 모양이어야 한다");
        }
        final key = element.key;
        final value = element.value;
        if (key is! SimpleStringLiteral || value is! SimpleIdentifier) {
          _fail(path, element, unit, "$mapName 의 항목은 `'이름': 함수` 모양이어야 한다");
        }
        if (entries.containsKey(key.value)) {
          _fail(path, element, unit, "$mapName 에 '${key.value}' 가 두 번 있다");
        }
        entries[key.value] = value.name;
      }
      return entries;
    }
  }
  throw FormatException('$path: 맵 $mapName 을 찾지 못했다');
}

/// 코드 레지스트리 [source] 의 컴포넌트 이름 → 코드 함수 이름.
Map<String, String> readCodeRegistry(String source, {required String mapName, required String path}) =>
    _readNameMap(_parse(source, path), mapName: mapName, path: path);

/// 프리뷰 레지스트리 [source] 의 컴포넌트 이름 → 변형별 예제.
///
/// 프리뷰 함수는 `switch (variant) { '이름' => const 예제(), _ => const 예제() }`
/// 를 돌려주거나 예제 하나를 돌려주는 모양이어야 한다. 그 밖의 모양은 추측하지
/// 않고 [FormatException] 으로 실패한다 — 읽지 못한 변형은 샘플이 조용히
/// 빠지기 때문이다.
Map<String, List<PreviewArm>> readPreviewRegistry(String source, {required String mapName, required String path}) {
  final unit = _parse(source, path);
  final functions = {
    for (final declaration in unit.declarations.whereType<FunctionDeclaration>()) declaration.name.lexeme: declaration,
  };
  final previews = <String, List<PreviewArm>>{};
  for (final MapEntry(key: component, value: name) in _readNameMap(unit, mapName: mapName, path: path).entries) {
    final function = functions[name];
    if (function == null) {
      throw FormatException("$path: '$component' 의 프리뷰 함수 $name 이 이 파일에 없다");
    }
    previews[component] = _readArms(function, unit, path);
  }
  return previews;
}

List<PreviewArm> _readArms(FunctionDeclaration function, CompilationUnit unit, String path) {
  final name = function.name.lexeme;
  final body = function.functionExpression.body;
  final Expression? returned;
  if (body is ExpressionFunctionBody) {
    returned = body.expression;
  } else if (body is BlockFunctionBody && body.block.statements.length == 1) {
    final statement = body.block.statements.single;
    returned = statement is ReturnStatement ? statement.expression : null;
  } else {
    returned = null;
  }
  if (returned == null) {
    _fail(path, function, unit, '$name 은 값 하나를 돌려주는 모양이어야 한다 — `return switch (variant) {…};`');
  }
  if (returned is! SwitchExpression) {
    return [
      _readArm(const [null], returned, unit, path, name),
    ];
  }

  final subject = returned.expression;
  if (subject is! SimpleIdentifier || subject.name != 'variant') {
    _fail(path, returned, unit, '$name 의 switch 는 `variant` 를 봐야 한다');
  }
  final arms = <PreviewArm>[];
  final seen = <String?>{};
  for (final switchCase in returned.cases) {
    if (switchCase.guardedPattern.whenClause != null) {
      _fail(path, switchCase, unit, '$name 의 switch 팔에 when 절이 있다');
    }
    final variants = _readVariants(switchCase.guardedPattern.pattern, unit, path, name);
    for (final variant in variants) {
      if (!seen.add(variant)) {
        _fail(path, switchCase, unit, "$name 이 '${variant ?? '_'}' 를 두 번 받는다");
      }
    }
    arms.add(_readArm(variants, switchCase.expression, unit, path, name));
  }
  if (arms.where((arm) => arm.isDefault).length != 1) {
    _fail(path, returned, unit, '$name 의 switch 에는 `_` 팔이 하나 있어야 한다');
  }
  return arms;
}

final RegExp _variantName = RegExp(r'^[A-Za-z0-9._-]+$');

List<String?> _readVariants(DartPattern pattern, CompilationUnit unit, String path, String name) {
  if (pattern is WildcardPattern && pattern.type == null) return const [null];
  if (pattern is LogicalOrPattern) {
    return [
      ..._readVariants(pattern.leftOperand, unit, path, name),
      ..._readVariants(pattern.rightOperand, unit, path, name),
    ];
  }
  if (pattern is ConstantPattern) {
    final expression = pattern.expression;
    if (expression is SimpleStringLiteral && _variantName.hasMatch(expression.value)) {
      return [expression.value];
    }
  }
  _fail(path, pattern, unit, "$name 의 switch 팔은 `'이름'` · `'이름' || '이름'` · `_` 중 하나여야 한다");
}

final RegExp _className = RegExp(r'^[A-Z]\w*$');

PreviewArm _readArm(List<String?> variants, Expression expression, CompilationUnit unit, String path, String name) {
  final String example;
  final ArgumentList arguments;
  // 해석 없이 읽으면 `const Foo()` 는 생성자 호출, `Foo()` 는 함수 호출로 보인다.
  if (expression is InstanceCreationExpression) {
    example = expression.constructorName.toSource();
    arguments = expression.argumentList;
  } else if (expression is MethodInvocation && expression.target == null) {
    example = expression.methodName.name;
    arguments = expression.argumentList;
  } else {
    _fail(path, expression, unit, '$name 의 팔은 예제 하나를 만들어야 한다 — `const 예제()`');
  }
  if (!_className.hasMatch(example)) {
    _fail(path, expression, unit, '$name 의 팔은 예제 클래스의 이름 없는 생성자를 불러야 한다 — $example');
  }
  return PreviewArm(
    variants: variants,
    example: example,
    arguments: arguments.arguments.map((argument) => argument.toSource()).join(', '),
  );
}

/// 예제 파일 [source] 에서 보여 줄 부분.
///
/// 빼는 것은 두 가지뿐이고, 어느 파일에나 똑같이 적용한다.
///
/// - 마지막 지시문(`import` · `export` · `part` · `library`)까지 — 그 앞의
///   파일 머리 주석도 함께.
/// - 첫 선언의 문서 주석(`///`) — 예제를 고치는 사람에게 하는 말이다.
///
/// 나머지는 글자 그대로다. `//` 주석과 뒤따르는 선언의 문서 주석도 남는다.
/// 앞뒤의 빈 줄만 걷어 낸다.
String cutSample(String source, {required String path}) => _cut(source, _parse(source, path), path);

String _cut(String source, CompilationUnit unit, String path) {
  if (unit.declarations.isEmpty) {
    throw FormatException('$path: 보여 줄 선언이 없다');
  }
  final from = unit.directives.isEmpty ? 0 : unit.directives.last.end;
  final comment = unit.declarations.first.documentationComment;
  if (comment == null) return _trimBlankLines(source.substring(from));

  // 주석이 차지한 줄을 통째로 뺀다 — 앞의 들여쓰기부터 줄 끝까지.
  var start = comment.offset;
  while (start > from && (source[start - 1] == ' ' || source[start - 1] == '\t')) {
    start -= 1;
  }
  var end = comment.end;
  while (end < source.length && (source[end] == ' ' || source[end] == '\t')) {
    end += 1;
  }
  if (end < source.length && source[end] == '\n') end += 1;
  return _trimBlankLines(source.substring(from, start) + source.substring(end));
}

/// 예제 파일의 `import` 지시문 — 쓰인 순서대로.
List<SampleImport> _importsOf(String source, CompilationUnit unit, String path) => [
  for (final directive in unit.directives.whereType<ImportDirective>())
    SampleImport(
      uri: directive.uri.stringValue ?? _fail(path, directive, unit, 'import 의 주소를 읽을 수 없다'),
      directive: source.substring(directive.importKeyword.offset, directive.end),
    ),
];

String _trimBlankLines(String text) => text.replaceFirst(RegExp(r'^(?:[ \t]*\n)+'), '').trimRight();

/// 예제 디렉터리 [directory] 의 공개 클래스 이름 → 그 클래스를 선언한 파일.
Map<String, ({String path, String source, CompilationUnit unit})> _indexExampleClasses(Directory directory) {
  final files = [
    for (final entity in directory.listSync(recursive: true, followLinks: false))
      if (entity is File && entity.path.endsWith('.dart') && !entity.path.endsWith('_code.dart')) entity,
  ]..sort((a, b) => a.path.compareTo(b.path));

  final classes = <String, ({String path, String source, CompilationUnit unit})>{};
  for (final file in files) {
    final relative = file.path.substring(directory.path.length + 1).replaceAll(r'\', '/');
    final source = readSampleFile(file);
    final unit = _parse(source, file.path);
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      final name = declaration.namePart.typeName.lexeme;
      if (name.startsWith('_')) continue;
      final other = classes[name];
      if (other != null) {
        throw FormatException('${file.path}: 클래스 $name 이 ${other.path} 에도 있다 — 프리뷰가 어느 쪽을 쓰는지 정할 수 없다');
      }
      classes[name] = (path: relative, source: source, unit: unit);
    }
  }
  return classes;
}

/// 배럴 [source] 가 내보내는 `*_code.dart` — 디렉터리 → 파일 경로.
Map<String, String> _readBarrel(String source, {required String path}) {
  final unit = _parse(source, path);
  final files = <String, String>{};
  for (final directive in unit.directives.whereType<ExportDirective>()) {
    final uri = directive.uri.stringValue;
    if (uri == null || !uri.endsWith('_code.dart') || !uri.contains('/')) {
      _fail(path, directive, unit, '배럴은 `<디렉터리>/<이름>_code.dart` 만 내보낸다');
    }
    final directory = uri.substring(0, uri.lastIndexOf('/'));
    if (files.containsKey(directory)) {
      _fail(path, directive, unit, '배럴이 $directory/ 에서 코드 파일을 둘 내보낸다');
    }
    files[directory] = uri;
  }
  return files;
}

String _lowerFirst(String name) => name[0].toLowerCase() + name.substring(1);

String _sorted(Iterable<String> names) => (names.toList()..sort()).join(', ');

/// 한 플랫폼의 컴포넌트마다 코드 함수가 돌려줄 것 — 코드 레지스트리 순서.
///
/// 쓰인 예외는 [used] 에 더한다. 읽을 수 없는 입력은 [FormatException] 이다.
List<ComponentSamples> planCodeSamples(
  SamplePlatform platform, {
  String root = '.',
  List<SampleException> exceptions = kSampleExceptions,
  Set<SampleException>? used,
}) {
  final previewPath = '$root/${platform.previewRegistry}';
  final codePath = '$root/${platform.codeRegistry}';
  final barrelPath = '$root/${platform.barrel}';
  final previews = readPreviewRegistry(
    readSampleFile(File(previewPath)),
    mapName: platform.previewMap,
    path: previewPath,
  );
  final functions = readCodeRegistry(readSampleFile(File(codePath)), mapName: platform.codeMap, path: codePath);

  final withoutCode = previews.keys.toSet().difference(functions.keys.toSet());
  if (withoutCode.isNotEmpty) {
    throw FormatException('$codePath: 프리뷰는 있는데 ${platform.codeMap} 에 없다 — ${_sorted(withoutCode)}');
  }
  final withoutPreview = functions.keys.toSet().difference(previews.keys.toSet());
  if (withoutPreview.isNotEmpty) {
    throw FormatException('$previewPath: 코드 함수는 있는데 ${platform.previewMap} 에 없다 — ${_sorted(withoutPreview)}');
  }

  final examples = Directory('$root/${platform.examples}');
  final classes = _indexExampleClasses(examples);
  final barrel = _readBarrel(readSampleFile(File(barrelPath)), path: barrelPath);

  final plans = <ComponentSamples>[];
  for (final MapEntry(key: component, value: function) in functions.entries) {
    final previewArms = previews[component]!;
    ({String path, String source, CompilationUnit unit}) exampleOf(PreviewArm arm) =>
        classes[arm.example] ??
        (throw FormatException("$previewPath: '$component' 의 예제 ${arm.example} 을 ${examples.path} 에서 찾지 못했다"));

    // 코드 파일은 `_` 팔의 예제 옆에 산다.
    final home = exampleOf(previewArms.singleWhere((arm) => arm.isDefault)).path;
    if (!home.contains('/')) {
      throw FormatException('${examples.path}/$home: 예제는 컴포넌트 디렉터리 안에 있어야 한다');
    }
    final directory = home.substring(0, home.lastIndexOf('/'));
    final file = barrel[directory] ?? '$directory/${directory.split('/').last}_code.dart';

    final imports = <String>{};
    final arms = <SampleArm>[];
    for (final arm in previewArms) {
      final matching = [
        for (final exception in exceptions)
          if (exception.component == component && arm.variants.contains(exception.variant)) exception,
      ];
      if (matching.length > 1 || (matching.isNotEmpty && arm.variants.length != 1)) {
        throw FormatException('$previewPath: 예외인 ${matching.first} 는 팔 하나를 혼자 써야 한다');
      }
      final exception = matching.firstOrNull;
      if (exception != null) used?.add(exception);

      if (arm.arguments.isNotEmpty && exception == null) {
        throw FormatException(
          "$previewPath: '$component' 의 '${arm.variants.first ?? '_'}' 가 ${arm.example}(${arm.arguments}) 로 "
          '인자를 넘긴다 — 샘플은 예제 파일만 보여 준다. 인자 없는 예제로 나누거나 kSampleExceptions 에 사유를 적어라',
        );
      }
      if (exception != null && exception.expression == null && arm.arguments.isEmpty) {
        throw FormatException('$previewPath: $exception 는 인자를 넘기지 않는다 — kSampleExceptions 에서 지워라');
      }

      if (exception?.expression case final expression?) {
        // 생성 파일에서 `lib/previews/examples/` 까지 — 플랫폼 디렉터리 하나를 더 올라간다.
        imports.add('${'../' * (directory.split('/').length + 1)}${exception!.import}');
        arms.add(SampleArm(variants: arm.variants, value: expression));
      } else {
        final example = exampleOf(arm);
        arms.add(
          SampleArm(
            variants: arm.variants,
            value: '_${_lowerFirst(arm.example)}',
            source: example.path,
            text: _cut(example.source, example.unit, '${examples.path}/${example.path}'),
            imports: _importsOf(example.source, example.unit, '${examples.path}/${example.path}'),
          ),
        );
      }
    }
    plans.add(
      ComponentSamples(
        component: component,
        function: function,
        file: '${platform.examples}/$file',
        arms: arms,
        imports: imports,
      ),
    );
  }

  final planned = {for (final plan in plans) plan.file.substring(platform.examples.length + 1)};
  final unexported = planned.difference(barrel.values.toSet());
  if (unexported.isNotEmpty) {
    throw FormatException("$barrelPath: 내보내지 않는 코드 파일이 있다 — `export '${(unexported.toList()..sort()).first}';` 를 더하라");
  }
  final leftover = barrel.values.toSet().difference(planned);
  if (leftover.isNotEmpty) {
    throw FormatException('$barrelPath: 만들 것이 없는 코드 파일을 내보낸다 — ${_sorted(leftover)}');
  }
  return plans;
}

/// [text] 를 값으로 갖는 Dart 문자열 리터럴.
///
/// 될 수 있으면 여러 줄 raw 문자열로 쓴다 — 샘플의 `$` 와 `\` 가 생성 파일에서도
/// 샘플 그대로 읽힌다. 둘 다 없으면 `r` 을 붙이지 않는다.
String dartStringLiteral(String text) {
  final raw = text.contains(r'$') || text.contains(r'\') ? 'r' : '';
  for (final quote in const ["'''", '"""']) {
    if (!text.contains(quote) && !text.endsWith(quote[0])) {
      return '$raw$quote\n$text$quote';
    }
  }
  final escaped = text.replaceAll(r'\', r'\\').replaceAll(r'$', r'\$').replaceAll("'", r"\'");
  return "'''\n$escaped'''";
}

/// 생성 파일 하나의 내용 — [components] 는 같은 파일에 놓이는 컴포넌트들이다.
String renderCodeFile(SamplePlatform platform, List<ComponentSamples> components) {
  final buffer = StringBuffer()
    ..writeln('// GENERATED — $kCodeSamplesCommand')
    ..writeln('// Do not hand-edit: each string is cut from the example its preview runs.')
    ..writeln('// Edit the example, then regenerate.')
    ..writeln('// dart format off');

  final imports = {for (final component in components) ...component.imports}.toList()..sort();
  if (imports.isNotEmpty) {
    buffer.writeln();
    for (final uri in imports) {
      buffer.writeln("import '$uri';");
    }
  }

  final constants = <String, SampleArm>{};
  for (final component in components) {
    buffer
      ..writeln()
      ..writeln('/// The code shown beside the ${platform.title} previews of `${component.component}`, by variant.');
    if (component.arms.length == 1) {
      buffer.writeln('String ${component.function}(String? variant) => ${component.arms.single.value};');
    } else {
      buffer
        ..writeln('String ${component.function}(String? variant) {')
        ..writeln('  return switch (variant) {');
      for (final arm in component.arms) {
        final pattern = arm.variants.map((variant) => variant == null ? '_' : "'$variant'").join(' || ');
        buffer.writeln('    $pattern => ${arm.value},');
      }
      buffer
        ..writeln('  };')
        ..writeln('}');
    }
    for (final arm in component.arms) {
      if (arm.text != null) constants.putIfAbsent(arm.value, () => arm);
    }
  }

  for (final MapEntry(key: name, value: arm) in constants.entries) {
    buffer
      ..writeln()
      ..writeln('// ${arm.source}')
      ..writeln('const $name = ${dartStringLiteral(arm.text!)};');
  }
  return buffer.toString();
}

/// 두 플랫폼의 생성 파일 — 경로([root] 기준) → 내용.
Map<String, String> renderCodeSamples({
  String root = '.',
  List<SamplePlatform> platforms = kSamplePlatforms,
  List<SampleException> exceptions = kSampleExceptions,
}) {
  final used = <SampleException>{};
  final files = <String, String>{};
  for (final platform in platforms) {
    final byFile = <String, List<ComponentSamples>>{};
    for (final plan in planCodeSamples(platform, root: root, exceptions: exceptions, used: used)) {
      byFile.putIfAbsent(plan.file, () => []).add(plan);
    }
    for (final MapEntry(key: file, value: components) in byFile.entries) {
      files[file] = renderCodeFile(platform, components);
    }
  }
  final unused = exceptions.where((exception) => !used.contains(exception)).toList();
  if (unused.isNotEmpty) {
    throw FormatException('kSampleExceptions 에 쓰이지 않는 항목이 있다 — ${unused.join(', ')}. 변형이 사라졌으면 지워라');
  }
  return files;
}

/// 커밋된 파일과 생성 결과의 차이.
final class CodeSamplesDrift {
  const CodeSamplesDrift({
    required this.generated,
    required this.changed,
    required this.missing,
    required this.stale,
  });

  /// 생성 결과 — 경로(루트 기준) → 내용.
  final Map<String, String> generated;

  /// 디스크의 내용이 생성 결과와 다른 파일.
  final List<String> changed;

  /// 아직 디스크에 없는 파일.
  final List<String> missing;

  /// 디스크에는 있는데 만들 것이 없는 `*_code.dart`.
  final List<String> stale;

  /// 어긋난 것이 없는지.
  bool get isEmpty => changed.isEmpty && missing.isEmpty && stale.isEmpty;
}

/// 디스크의 `*_code.dart` 를 생성 결과와 견준다. 아무것도 쓰지 않는다.
CodeSamplesDrift checkCodeSamples({
  String root = '.',
  List<SamplePlatform> platforms = kSamplePlatforms,
  List<SampleException> exceptions = kSampleExceptions,
}) {
  final generated = renderCodeSamples(root: root, platforms: platforms, exceptions: exceptions);
  final changed = <String>[];
  final missing = <String>[];
  for (final MapEntry(key: path, value: content) in generated.entries) {
    final file = File('$root/$path');
    if (!file.existsSync()) {
      missing.add(path);
    } else if (readSampleFile(file) != content) {
      changed.add(path);
    }
  }
  final stale = <String>[
    for (final platform in platforms)
      for (final entity in Directory('$root/${platform.examples}').listSync(recursive: true, followLinks: false))
        if (entity is File && entity.path.endsWith('_code.dart'))
          if (!generated.containsKey(entity.path.substring(root.length + 1).replaceAll(r'\', '/')))
            entity.path.substring(root.length + 1).replaceAll(r'\', '/'),
  ]..sort();
  return CodeSamplesDrift(
    generated: generated,
    changed: changed..sort(),
    missing: missing..sort(),
    stale: stale,
  );
}
