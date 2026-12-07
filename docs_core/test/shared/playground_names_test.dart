import 'dart:io';

import 'package:docs_core/shared/playground_spec.dart';
import 'package:test/test.dart';

import '../../../tool/doc_fences.dart';

/// The code box of a playground is built by a Dart function of the page
/// (`code` and `webCode` of [DocsPlaygroundSpec]). It is a string, so nothing
/// compiles it, and it can keep naming a class or an enum after a rename.
///
/// This runs every playground through its own functions and reads the names
/// with the scan the documentation fences go through
/// (`tool/doc_fences.dart`): a capitalised name has to be a kit name of that
/// platform in the public API snapshots, an allowed name, or a name the
/// snippet declares.
///
/// The suite runs from `docs_core/`, so the repository root is one level up.
const String _kRoot = '..';

/// Names that stand for the reader's own code on one page. They are not in
/// the allowed names, which hold what any fence may use.
const Map<String, Map<String, String>> _kReaderNames = {
  'form': {'RequiredFrom': 'the validator the snippet tells the reader to copy from the page'},
  'mockup-foldable': {'AppScreen': 'the screen the reader puts inside the device'},
};

/// One snippet a playground shows.
typedef _Snippet = ({DocsCodePlatform platform, Map<String, String> props, String code});

/// The properties a reader reaches with one change: the initial ones, each
/// option of each choice, and each flag on and off.
///
/// One change at a time is enough for names. A control adds or changes one
/// argument, so a name shows up without the other controls moving.
Iterable<Map<String, String>> _variations(DocsPlaygroundSpec spec) sync* {
  yield spec.initial;
  for (final control in spec.controls) {
    switch (control) {
      case DocsPlaygroundChoice(:final prop, :final options):
        for (final option in options) {
          yield {...spec.initial, prop: option};
        }
      case DocsPlaygroundFlag():
        yield control.apply(spec.initial, value: true);
        yield control.apply(spec.initial, value: false);
    }
  }
}

/// The distinct snippets of [spec], with the properties that first produce
/// each.
List<_Snippet> _snippetsOf(DocsPlaygroundSpec spec) {
  final seen = <(DocsCodePlatform, String)>{};

  return [
    for (final props in _variations(spec))
      for (final platform in DocsCodePlatform.values)
        if (spec.codeFor(platform, props, spec.label) case final code when seen.add((platform, code)))
          (platform: platform, props: props, code: code),
  ];
}

FenceSide _sideOf(DocsCodePlatform platform) => switch (platform) {
  DocsCodePlatform.flutter => FenceSide.flutter,
  DocsCodePlatform.web => FenceSide.web,
};

/// What is wrong with the names of the snippets of [spec], one message each,
/// and the reader names that were needed.
({List<String> problems, Set<String> usedReaderNames, int names}) _check(
  String page,
  DocsPlaygroundSpec spec, {
  required KitNames kit,
  required AllowedNames allowed,
  Map<String, String> readerNames = const {},
}) {
  final problems = <String>[];
  final usedReaderNames = <String>{};
  var names = 0;
  for (final snippet in _snippetsOf(spec)) {
    final side = _sideOf(snippet.platform);
    final where = '$page, ${snippet.platform.label}, with ${snippet.props}';
    final scan = namesOf(DartFence(path: page, line: 0, side: side, code: snippet.code));
    for (final unclosed in scan.unclosed) {
      problems.add('$where: ${unclosed.what} never closes on line ${unclosed.line}, so the rest was not read.');
    }
    final own = kit.of(side);
    for (final use in scan.uses) {
      names++;
      if (scan.declared.contains(use.name) || own.contains(use.name)) continue;
      if (allowed.groupsFor(use.name, side).isNotEmpty) continue;
      if (readerNames.containsKey(use.name)) {
        usedReaderNames.add(use.name);
        continue;
      }
      final elsewhere = kit.othersWith(use.name, side).map((other) => other.label).join(' and ');
      final nearest = nearestNames(use.name, own).join(', ');
      problems.add(
        '$where: line ${use.line} names ${use.name}, which the ${side.label} side of the kit does not export'
        '${elsewhere.isEmpty ? '' : ' ($elsewhere does)'}. Closest: $nearest.',
      );
    }
  }

  return (problems: problems, usedReaderNames: usedReaderNames, names: names);
}

const String _kAdvice =
    'The code box of the playground names something the public API snapshots do not have. Correct the code function '
    'of the page (docs_core/lib/pages/<component>/<component>_page.dart). A name that stands for the reader\'s own '
    'code on that page goes into _kReaderNames of this test.';

void main() {
  final kit = KitNames.read(root: _kRoot);
  final allowed = AllowedNames.parse(File('$_kRoot/$kAllowedNamesPath').readAsStringSync());
  final pages = kDocsPlaygrounds.keys.toList()..sort();

  group('the check', () {
    const spec = DocsPlaygroundSpec(
      initial: {'variant': 'primary'},
      controls: [
        DocsPlaygroundChoice(label: 'variant', prop: 'variant', options: ['primary', 'renamed']),
        DocsPlaygroundFlag(label: 'icon', on: {'icon': 'plus'}),
      ],
      code: _sampleCode,
      webCode: _sampleWebCode,
    );

    test('reads the initial properties, every option and every flag, on both platforms', () {
      expect(_variations(spec), [
        {'variant': 'primary'},
        {'variant': 'primary'},
        {'variant': 'renamed'},
        {'variant': 'primary', 'icon': 'plus'},
        {'variant': 'primary'},
      ]);
      // Three distinct snippets on each platform.
      expect(_snippetsOf(spec), hasLength(6));
    });

    test('names the page, the platform, the properties and the unknown name', () {
      final result = _check('sample', spec, kit: kit, allowed: allowed);

      expect(result.problems, [
        allOf(
          startsWith('sample, Flutter, with {variant: renamed}: line 1 names CoreButtonVariantOld, '),
          contains('Closest: '),
        ),
        startsWith('sample, Jaspr Web, with {variant: renamed}: line 2 names CoreButtonVariantOld, '),
        allOf(
          startsWith('sample, Jaspr Web, with {variant: primary, icon: plus}: line 3 names CoUIApp, '),
          contains('(Flutter does)'),
        ),
      ]);
    });

    test('passes a kit name, an allowed name and a name the snippet declares', () {
      const clean = DocsPlaygroundSpec(
        initial: {},
        controls: [],
        code: _cleanCode,
      );

      final result = _check('sample', clean, kit: kit, allowed: allowed);

      expect(result.problems, isEmpty);
      expect(result.names, greaterThanOrEqualTo(4));
    });

    test('passes a reader name only on the page that lists it', () {
      const reader = DocsPlaygroundSpec(initial: {}, controls: [], code: _readerCode);

      final listed = _check('sample', reader, kit: kit, allowed: allowed, readerNames: {'ZzzReaderScreen': 'a screen'});
      expect(listed.problems, isEmpty);
      expect(listed.usedReaderNames, {'ZzzReaderScreen'});

      final unlisted = _check('sample', reader, kit: kit, allowed: allowed);
      expect(unlisted.problems, hasLength(2));
    });

    test('reports a snippet that cannot be read to its end', () {
      const open = DocsPlaygroundSpec(initial: {}, controls: [], code: _unclosedCode);

      final result = _check('sample', open, kit: kit, allowed: allowed);

      expect(result.problems, hasLength(2));
      expect(result.problems.first, contains('never closes'));
    });
  });

  group('the playgrounds', () {
    test('are the ones of the registry', () {
      expect(pages, containsAll(['button', 'gap', ..._kReaderNames.keys]));
    });

    for (final page in pages) {
      test('$page names only what its platform has', () {
        final result = _check(
          page,
          kDocsPlaygrounds[page]!,
          kit: kit,
          allowed: allowed,
          readerNames: _kReaderNames[page] ?? const {},
        );

        expect(result.problems, isEmpty, reason: _kAdvice);
        expect(result.names, greaterThan(0), reason: 'the code box of $page names nothing');
      });
    }

    test('a reader name is not a kit name, not an allowed name, and still used', () {
      for (final MapEntry(key: page, value: readerNames) in _kReaderNames.entries) {
        final result = _check(page, kDocsPlaygrounds[page]!, kit: kit, allowed: allowed, readerNames: readerNames);
        expect(result.usedReaderNames, readerNames.keys.toSet(), reason: page);
        for (final name in readerNames.keys) {
          expect(kit.of(FenceSide.either), isNot(contains(name)), reason: name);
          expect(allowed.groupsFor(name, FenceSide.either), isEmpty, reason: name);
        }
      }
    });
  });
}

String _sampleCode(Map<String, String> props, String? label) => [
  props['variant'] == 'renamed'
      ? 'Button(variant: CoreButtonVariantOld.renamed,'
      : 'Button(variant: CoreButtonVariant.primary,',
  // A name only the Flutter side of the kit exports.
  if (props['icon'] != null) '  child: CoUIApp(),',
  ')',
].join('\n');

String _sampleWebCode(Map<String, String> props, String? label) => [
  'div([',
  '  ${_sampleCode(props, label).replaceAll('\n', '\n  ')}',
  '])',
].join('\n');

String _cleanCode(Map<String, String> props, String? label) => '''
class Total {
  const Total(this.elapsed);

  final Duration elapsed;
}

final total = Total(Duration.zero);
final button = Button(child: Gap(8));
''';

String _readerCode(Map<String, String> props, String? label) => 'Button(child: ZzzReaderScreen())';

String _unclosedCode(Map<String, String> props, String? label) => "Button(child: Gap('''open))";
