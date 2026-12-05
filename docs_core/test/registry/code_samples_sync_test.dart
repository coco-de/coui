@TestOn('vm')
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:docs_core/previews/code_registry.dart';
import 'package:docs_core/previews/flutter_code_registry.dart';
import 'package:test/test.dart';

import '../../tool/code_samples_generator.dart';

/// 프리뷰 옆에 보이는 코드가 그 프리뷰가 실행하는 예제에서 왔는지 게이트한다.
///
/// 왜 테스트인가: `*_code.dart` 는 손으로 고치지 않는다. 예제를 고치고 생성기를
/// 다시 돌리는 것을 잊으면 문서는 실행되지 않는 코드를 계속 보여 준다 — 손으로
/// 옮겨 적던 때에는 `status` 의 세 변형이 기본 예제의 코드를, `card/elevated`
/// 가 없어진 인자를 보여 주고 있었다. 이 테스트가 그 어긋남을 깨뜨린다.
///
/// 생성기가 읽지 못하는 모양은 추측하지 않고 실패해야 한다 — 읽지 못한 변형은
/// 샘플이 조용히 빠진다. 뒤쪽 그룹이 그 실패를 하나씩 고정한다.
void main() {
  group('커밋된 코드 샘플 ≡ 생성 결과', () {
    late final CodeSamplesDrift drift = checkCodeSamples();

    test('내용이 예제와 같다', () {
      expect(
        drift.changed,
        isEmpty,
        reason: '예제와 다른 코드 파일이 있다 — `$kCodeSamplesCommand` 로 다시 굽는다',
      );
    });

    test('빠진 파일이 없다', () {
      expect(
        drift.missing,
        isEmpty,
        reason: '아직 만들지 않은 코드 파일이 있다 — `$kCodeSamplesCommand` 로 굽는다',
      );
    });

    test('만들 것이 없는 `*_code.dart` 가 남아 있지 않다', () {
      expect(
        drift.stale,
        isEmpty,
        reason: '예제 디렉터리의 `*_code.dart` 는 모두 생성 파일이다 — 손으로 둔 파일은 지운다',
      );
    });

    test('두 플랫폼의 컴포넌트를 모두 굽는다 (게이트 공회전 방지)', () {
      for (final platform in kSamplePlatforms) {
        expect(
          drift.generated.keys.where((path) => path.startsWith('${platform.examples}/')),
          hasLength(greaterThan(100)),
          reason: platform.name,
        );
      }
    });
  });

  group('레지스트리가 돌려주는 글 ≡ 예제에서 자른 글', () {
    for (final (platform, registry) in [
      (kSamplePlatforms[0], kFlutterCodeSnippetRegistry),
      (kSamplePlatforms[1], kCodeSnippetRegistry),
    ]) {
      test(platform.name, () {
        final plans = planCodeSamples(platform);
        expect(registry.keys.toSet(), {for (final plan in plans) plan.component});

        var compared = 0;
        for (final plan in plans) {
          final builder = registry[plan.component]!;
          for (final arm in plan.arms) {
            for (final variant in arm.variants) {
              final shown = builder(variant);
              if (arm.text case final text?) {
                expect(
                  shown,
                  text,
                  reason:
                      "${platform.name} '${plan.component}' 의 '${variant ?? '_'}' 가 "
                      '${platform.examples}/${arm.source} 와 다른 글을 보여 준다',
                );
                compared += 1;
              } else {
                expect(shown, isNotEmpty, reason: "${plan.component} 의 '$variant'");
              }
            }
          }
          expect(
            builder('__no_such_variant__'),
            builder(null),
            reason: '${plan.component}: 모르는 변형은 기본 샘플을 보여 준다',
          );
        }
        expect(compared, greaterThan(500));
      });
    }
  });

  group('예제에서 보여 줄 부분', () {
    String cut(String source) => cutSample(source, path: 'example.dart');

    test('지시문과 그 앞의 머리 주석을 뺀다', () {
      expect(
        cut('''
// preview-only note.
library;

import 'package:a/a.dart';
import 'b.dart' as b;

class A {}
'''),
        'class A {}',
      );
    });

    test('첫 선언의 문서 주석을 빼고, 뒤따르는 선언의 문서 주석은 남긴다', () {
      expect(
        cut('''
import 'a.dart';

/// For whoever edits the example.
///
/// Second paragraph.
class A {
  /// A member.
  final int x = 0;
}

/// A helper.
class _B {}
'''),
        '''
class A {
  /// A member.
  final int x = 0;
}

/// A helper.
class _B {}''',
      );
    });

    test('`//` 주석은 첫 선언 위에 있어도 남긴다', () {
      expect(
        cut('''
import 'a.dart';

// Shown to the reader.
class A {}
'''),
        '''
// Shown to the reader.
class A {}''',
      );
    });

    test('첫 선언이 클래스가 아니어도 같은 규칙이다', () {
      expect(
        cut('''
import 'a.dart';

/// Not shown.
const double kWidth = 320;

/// Shown.
class A {}
'''),
        '''
const double kWidth = 320;

/// Shown.
class A {}''',
      );
    });

    test('문서 주석과 선언 사이의 어노테이션은 남긴다', () {
      expect(
        cut('''
/// Not shown.
@immutable
class A {}
'''),
        '''
@immutable
class A {}''',
      );
    });

    test('지시문이 없으면 처음부터다', () {
      expect(cut('class A {}\n\n\n'), 'class A {}');
    });

    test('문자열 안의 `///` 와 import 는 글이다', () {
      const source = '''
import 'a.dart';

const sample = \'\'\'
/// not a comment
import 'x.dart';
\'\'\';
''';
      expect(cut(source), source.substring(source.indexOf('const sample')).trimRight());
    });

    test('선언이 없으면 실패한다', () {
      expect(() => cut("import 'a.dart';\n"), _fails('보여 줄 선언이 없다'));
    });

    test('구문 오류는 줄 번호와 함께 실패한다', () {
      expect(() => cut('class A {\n  void f( {}\n'), _fails('example.dart:'));
    });
  });

  group('프리뷰 레지스트리 읽기', () {
    Map<String, List<PreviewArm>> read(String body, {String map = "final _builders = {'alpha': _alphaPreview};"}) =>
        readPreviewRegistry('$map\n$body', mapName: '_builders', path: 'registry.dart');

    test('switch 의 팔을 순서대로 읽는다', () {
      final arms = read('''
Widget _alphaPreview(String? variant) {
  return switch (variant) {
    'chain' => const AlphaChainExample(),
    'error' || 'destructive' => AlphaErrorExample(),
    _ => const AlphaDefaultExample(),
  };
}
''')['alpha']!;
      // 레코드는 리스트 필드를 동일성으로 견준다 — 리스트로 펴서 견준다.
      expect(
        [
          for (final arm in arms) [arm.variants, arm.example],
        ],
        [
          [
            ['chain'],
            'AlphaChainExample',
          ],
          [
            ['error', 'destructive'],
            'AlphaErrorExample',
          ],
          [
            [null],
            'AlphaDefaultExample',
          ],
        ],
      );
      expect(arms.last.isDefault, isTrue);
      expect(arms.first.isDefault, isFalse);
    });

    test('예제 하나만 돌려주는 함수는 `_` 팔 하나다', () {
      for (final body in [
        'Widget _alphaPreview(String? variant) => const AlphaDefaultExample();',
        'Widget _alphaPreview(String? variant) { return const AlphaDefaultExample(); }',
        'Component _alphaPreview(BuildContext context, String? variant) => switch (variant) { _ => AlphaDefaultExample() };',
      ]) {
        final arms = read(body)['alpha']!;
        expect(arms, hasLength(1), reason: body);
        expect(arms.single.variants, [null], reason: body);
        expect(arms.single.example, 'AlphaDefaultExample', reason: body);
      }
    });

    test('생성자에 넘긴 인자를 소스 그대로 읽는다', () {
      final arms = read('''
Widget _alphaPreview(String? variant) => switch (variant) {
  'glass' => const AlphaDefaultExample(controlRail: false, 3),
  _ => const AlphaDefaultExample(),
};
''')['alpha']!;
      expect(arms.first.arguments, 'controlRail: false, 3');
      expect(arms.last.arguments, isEmpty);
    });

    test('추측해야 하는 모양은 실패한다', () {
      const cases = {
        // 변형마다 무엇을 보여 줄지 정적으로 알 수 없는 모양.
        "Widget _alphaPreview(String? variant) => switch (variant) { 'a' when flag => const A(), _ => const B() };":
            'when 절',
        'Widget _alphaPreview(String? variant) => switch (variant) { 1 => const A(), _ => const B() };': '중 하나여야 한다',
        'Widget _alphaPreview(String? variant) => switch (variant) { final v => const B() };': '중 하나여야 한다',
        r"Widget _alphaPreview(String? variant) => switch (variant) { 'a$b' => const A(), _ => const B() };":
            '중 하나여야 한다',
        "Widget _alphaPreview(String? variant) => switch (other) { 'a' => const A(), _ => const B() };":
            '`variant` 를 봐야 한다',
        "Widget _alphaPreview(String? variant) => switch (variant) { 'a' => const A() };": '`_` 팔이 하나',
        "Widget _alphaPreview(String? variant) => switch (variant) { 'a' => const A(), 'a' => const C(), _ => const B() };":
            "'a' 를 두 번",
        'Widget _alphaPreview(String? variant) { final x = 1; return const B(); }': '값 하나를 돌려주는 모양',
        'Widget _alphaPreview(String? variant) => variant == null ? const A() : const B();': '예제 하나를 만들어야 한다',
        // 예제 파일의 글과 다른 것을 실행하는 모양.
        'Widget _alphaPreview(String? variant) => const A.compact();': '이름 없는 생성자',
        'Widget _alphaPreview(String? variant) => wrap(const A());': '이름 없는 생성자',
        'Widget _alphaPreview(String? variant) => const examples.A();': '이름 없는 생성자',
      };
      for (final MapEntry(key: body, value: message) in cases.entries) {
        expect(() => read(body), _fails(message), reason: body);
      }
    });

    test('맵이 기대한 모양이 아니면 실패한다', () {
      const body = 'Widget _alphaPreview(String? variant) => const A();';
      expect(() => read(body, map: 'final _other = {};'), _fails('맵 _builders 을 찾지 못했다'));
      expect(() => read(body, map: 'final _builders = build();'), _fails('맵 리터럴이어야 한다'));
      expect(() => read(body, map: "final _builders = {'alpha': (v) => const A()};"), _fails("`'이름': 함수` 모양"));
      expect(() => read(body, map: "final _builders = {...base, 'alpha': _alphaPreview};"), _fails("`'이름': 함수` 모양"));
      expect(
        () => read(body, map: "final _builders = {'alpha': _alphaPreview, 'alpha': _alphaPreview};"),
        _fails("'alpha' 가 두 번"),
      );
      expect(
        () => read(body, map: "final _builders = {'alpha': _missingPreview};"),
        _fails('_missingPreview 이 이 파일에 없다'),
      );
    });

    test('코드 레지스트리는 이름과 함수의 맵이다', () {
      expect(
        readCodeRegistry(
          "final codes = <String, Object>{'alpha': alphaCode, 'alpha-beta': alphaBetaFlutterCode};",
          mapName: 'codes',
          path: 'codes.dart',
        ),
        {'alpha': 'alphaCode', 'alpha-beta': 'alphaBetaFlutterCode'},
      );
    });
  });

  group('문자열 리터럴', () {
    // analyzer 가 리터럴을 다시 읽은 값이 원문과 같아야 한다 — 생성 파일이
    // 컴파일되는 것과 샘플 그대로 읽히는 것은 다른 일이다.
    String valueOf(String literal) {
      final unit = parseString(content: 'const x = $literal;').unit;
      final variable = (unit.declarations.single as TopLevelVariableDeclaration).variables.variables.single;
      return (variable.initializer! as SimpleStringLiteral).value;
    }

    const samples = {
      'plain': 'class A {}\n\nclass B {}',
      'interpolation': r"final a = 'w-${x.y} $z';",
      'backslash': r"final a = '\n\${x}';",
      'ends with backslash': r'final a = 1; // \',
      'single quotes at the end': "final a = 'x'",
      'triple single': "const s = '''\nx\n''';",
      'triple double': 'const s = """\nx\n""";',
      'both triples': "const a = '''x''';\nconst b = \"\"\"y\"\"\";",
      r'both triples with $': "const a = '''\$x''';\nconst b = \"\"\"\\n\"\"\";",
      'starts with a blank-looking line': '  indented first line\nsecond',
    };

    for (final MapEntry(key: name, value: text) in samples.entries) {
      test(name, () {
        expect(valueOf(dartStringLiteral(text)), text);
      });
    }

    test(r'`$` 나 `\` 가 있을 때만 raw 로 쓴다', () {
      expect(dartStringLiteral('class A {}'), "'''\nclass A {}'''");
      expect(dartStringLiteral(r'a $b'), "r'''\n${r'a $b'}'''");
      expect(dartStringLiteral("it's '''"), '"""\nit\'s \'\'\'"""');
    });
  });

  group('생성 — 작은 트리에서', () {
    const platform = SamplePlatform(
      name: 'p',
      title: 'P',
      previewRegistry: 'lib/previews/p_registry.dart',
      previewMap: '_builders',
      codeRegistry: 'lib/previews/p_code_registry.dart',
      codeMap: 'codes',
    );

    const base = {
      'lib/previews/p_registry.dart': '''
final _builders = {'alpha': _alphaPreview, 'beta': _betaPreview};

Object _alphaPreview(String? variant) {
  return switch (variant) {
    'chain' => const AlphaChainExample(),
    'wide' || 'full' => const AlphaWideExample(),
    _ => const AlphaDefaultExample(),
  };
}

Object _betaPreview(String? variant) => const BetaDefaultExample();
''',
      'lib/previews/p_code_registry.dart': "final codes = {'alpha': alphaCode, 'beta': betaCode};\n",
      'lib/previews/examples/p/code_examples.dart':
          "export 'alpha/alpha_code.dart';\nexport 'beta/beta_code.dart' show betaCode;\n",
      'lib/previews/examples/p/alpha/alpha_default_example.dart': '''
import 'package:kit/kit.dart';

/// Not shown.
class AlphaDefaultExample {
  const AlphaDefaultExample();
}
''',
      'lib/previews/examples/p/alpha/alpha_chain_example.dart': r'''
import 'package:kit/kit.dart';

class AlphaChainExample {
  const AlphaChainExample();

  String get classes => 'w-${1 + 1}';
}
''',
      'lib/previews/examples/p/alpha/alpha_wide_example.dart': '''
class AlphaWideExample {
  const AlphaWideExample();
}

class _Helper {}
''',
      'lib/previews/examples/p/beta/beta_default_example.dart': '''
class BetaDefaultExample {
  const BetaDefaultExample();
}
''',
    };

    String tree(Map<String, String?> overrides) {
      final root = Directory.systemTemp.createTempSync('code_samples_');
      addTearDown(() => root.deleteSync(recursive: true));
      for (final MapEntry(key: path, value: content) in {...base, ...overrides}.entries) {
        if (content == null) continue;
        File('${root.path}/$path')
          ..createSync(recursive: true)
          ..writeAsStringSync(content);
      }
      return root.path;
    }

    Map<String, String> render(Map<String, String?> overrides, {List<SampleException> exceptions = const []}) =>
        renderCodeSamples(root: tree(overrides), platforms: const [platform], exceptions: exceptions);

    test('파일의 모양 — 머리말, 함수, 예제마다 상수 하나', () {
      final files = render(const {});
      expect(files.keys, [
        'lib/previews/examples/p/alpha/alpha_code.dart',
        'lib/previews/examples/p/beta/beta_code.dart',
      ]);
      expect(files['lib/previews/examples/p/alpha/alpha_code.dart'], r"""
// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the P previews of `alpha`, by variant.
String alphaCode(String? variant) {
  return switch (variant) {
    'chain' => _alphaChainExample,
    'wide' || 'full' => _alphaWideExample,
    _ => _alphaDefaultExample,
  };
}

// alpha/alpha_chain_example.dart
const _alphaChainExample = r'''
class AlphaChainExample {
  const AlphaChainExample();

  String get classes => 'w-${1 + 1}';
}''';

// alpha/alpha_wide_example.dart
const _alphaWideExample = '''
class AlphaWideExample {
  const AlphaWideExample();
}

class _Helper {}''';

// alpha/alpha_default_example.dart
const _alphaDefaultExample = '''
class AlphaDefaultExample {
  const AlphaDefaultExample();
}''';
""");
      expect(
        files['lib/previews/examples/p/beta/beta_code.dart'],
        contains('''
/// The code shown beside the P previews of `beta`, by variant.
String betaCode(String? variant) => _betaDefaultExample;
'''),
      );
    });

    // 샘플은 지시문을 뺀 글이다. 그 글이 무엇을 import 해야 컴파일되는지는
    // 예제 파일에만 있고, 에이전트 스킬이 그것을 읽어 예제 위에 되돌려 놓는다.
    test('샘플마다 예제 파일의 import 를 쓰인 순서대로 남긴다', () {
      final root = tree({
        'lib/previews/examples/p/alpha/alpha_chain_example.dart': '''
// 머리 주석.
import 'dart:typed_data';

import 'package:kit/kit.dart';
import "package:other/dom.dart" as dom show Gap;

class AlphaChainExample {
  const AlphaChainExample();
}
''',
      });
      final alpha = planCodeSamples(
        platform,
        root: root,
        exceptions: const [],
      ).singleWhere((plan) => plan.component == 'alpha');

      expect(
        [
          for (final arm in alpha.arms) [for (final import in arm.imports) import.uri],
        ],
        [
          ['dart:typed_data', 'package:kit/kit.dart', 'package:other/dom.dart'],
          <String>[],
          ['package:kit/kit.dart'],
        ],
      );
      expect(
        [for (final import in alpha.arms.first.imports) import.directive],
        [
          "import 'dart:typed_data';",
          "import 'package:kit/kit.dart';",
          'import "package:other/dom.dart" as dom show Gap;',
        ],
      );

      const computed = SampleException.computed(
        component: 'alpha',
        variant: 'chain',
        expression: 'compute()',
        import: 'compute.dart',
        reason: '계산되는 샘플',
      );
      final arm = planCodeSamples(
        platform,
        root: root,
        exceptions: const [computed],
      ).singleWhere((plan) => plan.component == 'alpha').arms.first;

      expect(arm.text, isNull);
      expect(arm.imports, isEmpty);
    });

    test('프리뷰에 변형을 더하면 샘플이 생긴다', () {
      final files = render({
        'lib/previews/p_registry.dart': base['lib/previews/p_registry.dart']!.replaceFirst(
          'Object _betaPreview(String? variant) => const BetaDefaultExample();',
          "Object _betaPreview(String? variant) => switch (variant) { 'wide' => const AlphaWideExample(), _ => const BetaDefaultExample() };",
        ),
      });
      expect(
        files['lib/previews/examples/p/beta/beta_code.dart'],
        allOf(contains("'wide' => _alphaWideExample,"), contains('// alpha/alpha_wide_example.dart')),
      );
    });

    test('같은 디렉터리의 컴포넌트는 한 파일에 놓인다', () {
      final files = render({
        'lib/previews/p_registry.dart':
            "${base['lib/previews/p_registry.dart']!.replaceFirst("'beta': _betaPreview", "'beta': _betaPreview, 'alpha-wide': _alphaWidePreview")}\n"
            'Object _alphaWidePreview(String? variant) => const AlphaWideExample();\n',
        'lib/previews/p_code_registry.dart':
            "final codes = {'alpha': alphaCode, 'beta': betaCode, 'alpha-wide': alphaWideCode};\n",
      });
      final alpha = files['lib/previews/examples/p/alpha/alpha_code.dart']!;
      expect(files, hasLength(2));
      expect(alpha, contains('String alphaWideCode(String? variant) => _alphaWideExample;'));
      expect('const _alphaWideExample ='.allMatches(alpha), hasLength(1));
    });

    test('줄 끝이 CRLF 여도 같은 글이다', () {
      final lf = render(const {});
      final crlf = render({
        for (final MapEntry(key: path, value: content) in base.entries) path: content.replaceAll('\n', '\r\n'),
      });
      expect(crlf, lf);
    });

    test('예제 클래스를 찾지 못하면 실패한다', () {
      expect(
        () => render({'lib/previews/examples/p/alpha/alpha_wide_example.dart': null}),
        _fails("'alpha' 의 예제 AlphaWideExample 을"),
      );
    });

    test('같은 이름의 공개 클래스가 두 파일에 있으면 실패한다', () {
      expect(
        () => render({'lib/previews/examples/p/beta/copy.dart': 'class AlphaWideExample {}\n'}),
        _fails('클래스 AlphaWideExample 이'),
      );
    });

    test('프리뷰와 코드 레지스트리의 컴포넌트가 다르면 실패한다', () {
      expect(
        () => render({'lib/previews/p_code_registry.dart': "final codes = {'alpha': alphaCode};\n"}),
        _fails('프리뷰는 있는데 codes 에 없다 — beta'),
      );
      expect(
        () => render({
          'lib/previews/p_code_registry.dart':
              "final codes = {'alpha': alphaCode, 'beta': betaCode, 'gamma': gammaCode};\n",
        }),
        _fails('코드 함수는 있는데 _builders 에 없다 — gamma'),
      );
    });

    test('배럴이 생성 파일과 다르면 실패한다', () {
      expect(
        () => render({'lib/previews/examples/p/code_examples.dart': "export 'alpha/alpha_code.dart';\n"}),
        _fails("`export 'beta/beta_code.dart';` 를 더하라"),
      );
      expect(
        () => render({
          'lib/previews/examples/p/code_examples.dart':
              "export 'alpha/alpha_code.dart';\nexport 'beta/beta_code.dart';\nexport 'gamma/gamma_code.dart';\n",
        }),
        _fails('만들 것이 없는 코드 파일을 내보낸다 — gamma/gamma_code.dart'),
      );
    });

    test('배럴이 이름을 정한 코드 파일에 쓴다', () {
      final files = render({
        'lib/previews/examples/p/code_examples.dart':
            "export 'alpha/alpha_section_code.dart';\nexport 'beta/beta_code.dart';\n",
      });
      expect(files.keys, contains('lib/previews/examples/p/alpha/alpha_section_code.dart'));
    });

    group('예외', () {
      final withArguments = {
        'lib/previews/p_registry.dart': base['lib/previews/p_registry.dart']!.replaceFirst(
          "'chain' => const AlphaChainExample(),",
          "'chain' => const AlphaChainExample(compact: true),",
        ),
      };
      const arguments = SampleException.arguments(component: 'alpha', variant: 'chain', reason: 'test');
      const computed = SampleException.computed(
        component: 'alpha',
        variant: 'chain',
        expression: 'Inspection().code',
        import: 'inspection.dart',
        reason: 'test',
      );

      test('인자를 넘기는 팔은 목록에 사유가 있어야 한다', () {
        expect(() => render(withArguments), _fails('AlphaChainExample(compact: true) 로 인자를 넘긴다'));
        expect(
          render(withArguments, exceptions: const [arguments])['lib/previews/examples/p/alpha/alpha_code.dart'],
          contains("'chain' => _alphaChainExample,"),
        );
      });

      test('인자를 넘기지 않게 된 팔의 예외는 지워야 한다', () {
        expect(() => render(const {}, exceptions: const [arguments]), _fails('인자를 넘기지 않는다'));
      });

      test('계산되는 샘플은 식과 import 로 쓴다', () {
        final alpha = render(const {}, exceptions: const [computed])['lib/previews/examples/p/alpha/alpha_code.dart']!;
        expect(alpha, contains("// dart format off\n\nimport '../../inspection.dart';\n\n/// The code"));
        expect(alpha, contains("'chain' => Inspection().code,"));
        expect(alpha, isNot(contains('_alphaChainExample')));
      });

      test('쓰이지 않는 예외가 있으면 실패한다', () {
        const gone = SampleException.arguments(component: 'alpha', variant: 'gone', reason: 'test');
        expect(() => render(const {}, exceptions: const [gone]), _fails("쓰이지 않는 항목이 있다 — 'alpha' 의 'gone'"));
      });

      test('예외인 변형은 팔을 혼자 써야 한다', () {
        const wide = SampleException.computed(
          component: 'alpha',
          variant: 'wide',
          expression: 'x',
          import: 'x.dart',
          reason: 'test',
        );
        expect(() => render(const {}, exceptions: const [wide]), _fails('팔 하나를 혼자 써야 한다'));
      });

      test('지금 목록의 예외마다 사유가 있다', () {
        for (final exception in kSampleExceptions) {
          expect(exception.reason.trim(), isNotEmpty, reason: '$exception');
        }
      });
    });

    test('디스크와 견줘 다른 파일 · 없는 파일 · 남은 파일을 가른다', () {
      final root = tree(const {});
      final generated = renderCodeSamples(root: root, platforms: const [platform], exceptions: const []);
      const alpha = 'lib/previews/examples/p/alpha/alpha_code.dart';
      const beta = 'lib/previews/examples/p/beta/beta_code.dart';
      const stale = 'lib/previews/examples/p/beta/old_code.dart';

      CodeSamplesDrift check() => checkCodeSamples(root: root, platforms: const [platform], exceptions: const []);

      expect(check().missing, [alpha, beta]);
      for (final MapEntry(key: path, value: content) in generated.entries) {
        File('$root/$path').writeAsStringSync(content);
      }
      expect(check().isEmpty, isTrue);

      File('$root/$alpha').writeAsStringSync('${generated[alpha]}\n// edited by hand\n');
      File('$root/$stale').writeAsStringSync('String oldCode(String? variant) => "";\n');
      final drift = check();
      expect(drift.changed, [alpha]);
      expect(drift.missing, isEmpty);
      expect(drift.stale, [stale]);
      expect(drift.isEmpty, isFalse);
    });
  });

  test('예제를 읽는 언어 버전 ≡ pubspec 의 SDK 하한', () {
    final floor = RegExp(
      r'^  sdk: \^(\d+)\.(\d+)\.\d+$',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(floor, isNotNull, reason: 'pubspec.yaml 의 `sdk: ^x.y.z` 를 읽지 못했다');
    expect(
      (kExampleLanguageVersion.major, kExampleLanguageVersion.minor),
      (int.parse(floor!.group(1)!), int.parse(floor.group(2)!)),
      reason: 'SDK 하한을 올렸으면 tool/code_samples_generator.dart 의 kExampleLanguageVersion 도 올린다',
    );
  });
}

Matcher _fails(String message) =>
    throwsA(isA<FormatException>().having((error) => error.message, 'message', contains(message)));
