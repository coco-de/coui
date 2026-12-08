// The tools that answer with code write none of it. Every `code` they return
// is an example of the documentation, read from a file under
// `data/components/examples/<platform>/`. Those files are generated, and the
// fence check of the repository (`tool/doc_fences.dart`) compares the names
// in them with the public API of the kit. So what is pinned here is the link
// between the two: a tool returns the text of a fence of such a file, as it
// is, for every component, platform and example. A template written by hand
// would fail the tests that compare the code with the file.
//
// Runs in the package directory, on the bundled data.
import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/src/tools/example_tools.dart';
import 'package:coui_mcp/src/tools/platform_target.dart';
import 'package:test/test.dart';

const String _dataPath = 'data';

/// The reply of a tool: whether it is an error, and its JSON.
({bool isError, Map<String, dynamic> body}) _reply(
  Map<String, dynamic> result,
) {
  final content = result['content'] as List<dynamic>;
  final text = (content.single as Map<String, dynamic>)['text'] as String;

  return (
    isError: result['isError'] == true,
    body: json.decode(text) as Map<String, dynamic>,
  );
}

/// Whether [code] is the whole text of a `dart` fence of [markdown].
bool _isFenceOf(String markdown, String code) =>
    markdown.contains('\n```dart\n$code\n```\n');

void main() {
  final tools = ExampleTools(dataPath: _dataPath);
  final components =
      (json.decode(
                File(
                  '$_dataPath/components/component_metadata.json',
                ).readAsStringSync(),
              )
              as List)
          .cast<Map<String, dynamic>>();
  final patterns =
      (json.decode(File('$_dataPath/docs/$kPatternsFile').readAsStringSync())
              as List)
          .cast<Map<String, dynamic>>();

  Map<String, dynamic> platformOf(
    Map<String, dynamic> component,
    PlatformTarget target,
  ) =>
      (component['platforms'] as Map<String, dynamic>)[target.name]
          as Map<String, dynamic>;

  String examplesFile(String name, PlatformTarget target) => File(
    '$_dataPath/components/examples/${target.name}/$name.md',
  ).readAsStringSync();

  group('generate_component', () {
    test('returns a fence of the examples file, for every component and '
        'platform', () {
      var answered = 0;
      for (final component in components) {
        final name = component['name'] as String;
        for (final target in PlatformTarget.values) {
          final platform = platformOf(component, target);
          final reply = _reply(
            tools.generateComponent({
              'component_name': name,
              'target': target.name,
            }),
          );
          if (platform['supported'] != true) {
            expect(reply.isError, isTrue, reason: '$name ${target.name}');
            continue;
          }

          expect(reply.isError, isFalse, reason: '$name ${target.name}');
          final code = reply.body['code'] as String;
          expect(
            _isFenceOf(examplesFile(name, target), code),
            isTrue,
            reason: '$name ${target.name}: the code is not in the file',
          );
          expect(reply.body['class'], platform['className']);
          expect(reply.body['target'], target.name);
          expect(reply.body['component'], name);
          answered += 1;
        }
      }

      expect(answered, greaterThan(components.length));
    });

    test('returns every example by one of its names', () {
      var named = 0;
      for (final component in components) {
        final name = component['name'] as String;
        for (final target in PlatformTarget.values) {
          final platform = platformOf(component, target);
          if (platform['supported'] != true) continue;

          final markdown = examplesFile(name, target);
          final examples = parseExamples(markdown, path: name);
          expect(
            examples,
            hasLength(platform['exampleCount'] as int),
            reason: '$name ${target.name}',
          );
          final seen = <String>{};
          for (final example in examples) {
            for (final variant in example.variants) {
              // A name two examples share finds the first of them.
              if (!seen.add(variant)) continue;
              final reply = _reply(
                tools.generateComponent({
                  'component_name': name,
                  'target': target.name,
                  'variant': variant,
                }),
              );
              expect(reply.isError, isFalse, reason: '$name $variant');
              expect(reply.body['code'], example.code, reason: variant);
              expect(reply.body['example'], example.label, reason: variant);
              expect(_isFenceOf(markdown, example.code), isTrue);
              named += 1;
            }
          }
        }
      }

      expect(named, greaterThan(components.length));
    });

    test('names the example it returns and the others to ask for', () {
      final reply = _reply(
        tools.generateComponent({'component_name': 'Button'}),
      );
      final examples = parseExamples(
        examplesFile('button', PlatformTarget.flutter),
        path: 'button',
      );
      final first = examples.first;
      // Every name of every example, once, in the order of the file.
      final names = <String>{
        for (final example in examples) ...example.variants,
      }.toList();
      expect(names.length, greaterThan(first.variants.length));

      expect(reply.isError, isFalse);
      expect(reply.body, {
        'target': 'flutter',
        'component': 'button',
        'class': 'Button',
        'example': first.label,
        'code': first.code,
        'imports': "import 'package:coui_flutter/coui_flutter.dart';",
        'variants': names,
        'documentation': 'https://coui.cocode.im/components/button',
        'resource': 'coui://component/button/examples/flutter',
      });
      expect(first.isDefault, isTrue);
    });

    test('takes its imports from the code it returns', () {
      for (final target in PlatformTarget.values) {
        // The default Web example of navigation_menu has two imports.
        for (final name in ['button', 'date_picker', 'navigation_menu']) {
          final body = _reply(
            tools.generateComponent({
              'component_name': name,
              'target': target.name,
            }),
          ).body;
          final inCode = [
            for (final line in (body['code'] as String).split('\n'))
              if (line.startsWith('import ')) line,
          ];

          expect(inCode, isNotEmpty, reason: '$name ${target.name}');
          expect(
            (body['imports'] as String).split('\n'),
            inCode,
            reason: '$name ${target.name}',
          );
        }
      }
      expect(
        _reply(
          tools.generateComponent({
            'component_name': 'navigation_menu',
            'target': 'jaspr',
          }),
        ).body['imports'],
        contains('\n'),
      );
    });

    test('keeps an import that runs over several lines whole', () {
      const example = ComponentExample(
        isDefault: true,
        variants: [],
        code:
            "import 'package:a/a.dart'\n"
            '    show A, B;\n'
            "import 'package:b/b.dart';\n"
            '\n'
            'final value = A();\n',
      );

      expect(
        example.imports,
        "import 'package:a/a.dart'\n"
        '    show A, B;\n'
        "import 'package:b/b.dart';",
      );
    });

    test('finds a component and a variant by a name written another way', () {
      for (final name in ['date_picker', 'date-picker', 'DatePicker']) {
        expect(
          _reply(tools.generateComponent({'component_name': name})).body,
          containsPair('component', 'date_picker'),
          reason: name,
        );
      }

      final byDefault = _reply(
        tools.generateComponent({
          'component_name': 'button',
          'variant': 'default',
        }),
      ).body;
      final unnamed = _reply(
        tools.generateComponent({'component_name': 'button'}),
      ).body;
      expect(byDefault, unnamed);
    });

    test('reads every name of a platform, and Flutter where none is given', () {
      for (final MapEntry(key: asked, value: target) in {
        'web': 'jaspr',
        'coui_web': 'jaspr',
        ' Jaspr ': 'jaspr',
        'coui_flutter': 'flutter',
        '': 'flutter',
        '  ': 'flutter',
      }.entries) {
        expect(
          _reply(
            tools.generateComponent({
              'component_name': 'button',
              'target': asked,
            }),
          ).body,
          containsPair('target', target),
          reason: asked,
        );
      }
    });

    test('answers with an error where it has no example to return', () {
      ({bool isError, Map<String, dynamic> body}) ask(
        Map<String, dynamic> arguments,
      ) => _reply(tools.generateComponent(arguments));
      void refuses(Map<String, dynamic> arguments, Map<String, dynamic> body) {
        final reply = ask(arguments);
        expect(reply.isError, isTrue, reason: '$arguments');
        expect(reply.body, body, reason: '$arguments');
      }

      refuses({}, {'error': 'component_name is required.'});
      refuses(
        {'component_name': 'multiselect'},
        {
          'error': 'Component not found: multiselect',
          'hint': 'Find the name with search_components.',
        },
      );
      // A platform it does not know is not read as Flutter.
      refuses(
        {'component_name': 'button', 'target': 'swift'},
        {'error': 'Unknown target: swift. Known: flutter, jaspr'},
      );
      refuses(
        {'component_name': 'button', 'target': 3},
        {'error': 'Unknown target: 3. Known: flutter, jaspr'},
      );
      refuses(
        {'component_name': 'button', 'variant': 5},
        {'error': 'variant must be a string.'},
      );

      final unnamed = ask({'component_name': 'button', 'variant': 'huge'});
      expect(unnamed.isError, isTrue);
      expect(
        unnamed.body['error'],
        'Component button has no example named "huge" for flutter.',
      );
      expect(unnamed.body['variants'], contains('secondary'));
    });

    test('says which argument it did not apply', () {
      final body = _reply(
        tools.generateComponent({
          'component_name': 'button',
          'properties': {'text': 'Submit'},
        }),
      ).body;

      expect(body['ignored'], ['properties']);
      expect(body['code'], isNot(contains('Submit')));
      expect(
        _reply(
          tools.generateComponent({
            'component_name': 'button',
            'properties': 'text: Submit',
          }),
        ).body['ignored'],
        ['properties'],
      );
      expect(
        _reply(
          tools.generateComponent({
            'component_name': 'button',
            'properties': <String, dynamic>{},
          }),
        ).body,
        isNot(contains('ignored')),
      );
    });
  });

  group('the patterns', () {
    test('list_patterns returns the generated table', () {
      final reply = _reply(tools.listPatterns());

      expect(reply.isError, isFalse);
      expect(reply.body['count'], patterns.length);
      expect(reply.body['patterns'], [
        for (final pattern in patterns)
          {
            'name': pattern['name'],
            'title': pattern['title'],
            'description': pattern['summary'],
            'components': pattern['components'],
          },
      ]);
      expect(patterns, hasLength(greaterThan(5)));
    });

    test('generate_pattern returns the default example of each component, '
        'for every pattern and platform', () {
      for (final pattern in patterns) {
        final names = (pattern['components'] as List<dynamic>).cast<String>();
        for (final target in PlatformTarget.values) {
          final reply = _reply(
            tools.generatePattern({
              'pattern_name': pattern['name'],
              'target': target.name,
            }),
          );
          final reason = '${pattern['name']} ${target.name}';
          expect(reply.isError, isFalse, reason: reason);
          expect(reply.body['pattern'], pattern['name']);
          expect(reply.body['description'], pattern['summary']);
          expect(reply.body['note'], kPatternNote);

          final shown = (reply.body['components'] as List<dynamic>)
              .cast<Map<String, dynamic>>();
          final unavailable = reply.body['unavailable'] as List<dynamic>?;
          expect(
            [
              for (final component in shown) component['component'],
              ...?unavailable,
            ],
            unorderedEquals(names),
            reason: reason,
          );
          for (final component in shown) {
            final name = component['component'] as String;
            final examples = parseExamples(
              examplesFile(name, target),
              path: name,
            );
            expect(component['code'], examples.first.code, reason: name);
            expect(
              _isFenceOf(
                examplesFile(name, target),
                component['code'] as String,
              ),
              isTrue,
              reason: '$reason $name: the code is not in the file',
            );
          }
        }
      }
    });

    test('names a component of the pattern that the metadata has', () {
      final known = {for (final component in components) component['name']};
      for (final pattern in patterns) {
        expect(
          known,
          containsAll(pattern['components'] as List<dynamic>),
          reason: '${pattern['name']}',
        );
      }
    });

    test('finds a pattern by its name or its title', () {
      for (final asked in [
        'app-shell',
        'App shell',
        'app_shell',
        'APP SHELL',
      ]) {
        expect(
          _reply(tools.generatePattern({'pattern_name': asked})).body,
          containsPair('pattern', 'app-shell'),
          reason: asked,
        );
      }
    });

    test('answers with an error and the names for a pattern it lacks', () {
      final reply = _reply(tools.generatePattern({'pattern_name': 'login'}));

      expect(reply.isError, isTrue);
      expect(reply.body, {
        'error': 'Pattern not found: login',
        'patterns': [for (final pattern in patterns) pattern['name']],
      });

      final unnamed = _reply(tools.generatePattern({}));
      expect(unnamed.isError, isTrue);
      expect(unnamed.body, {'error': 'pattern_name is required.'});
    });

    test('says that it did not apply a customization', () {
      expect(
        _reply(
          tools.generatePattern({
            'pattern_name': 'dashboard',
            'customization': {'title': 'Sales'},
          }),
        ).body['ignored'],
        ['customization'],
      );
    });
  });

  group('parseExamples', () {
    test('reads the heading and the code of each example', () {
      final examples = parseExamples(
        '# Title\n\n- Class: `Button`\n\n'
        '## Default (`primary`)\n\n```dart\nfinal a = 1;\n```\n\n'
        '## `foldable`, `glass`\n\n````dart\n```\n## not a heading\n````\n',
        path: 'x.md',
      );

      expect(
        [
          for (final example in examples)
            [example.isDefault, example.variants, example.label, example.code],
        ],
        [
          [
            true,
            ['primary'],
            'Default (primary)',
            'final a = 1;',
          ],
          [
            false,
            ['foldable', 'glass'],
            'foldable, glass',
            '```\n## not a heading',
          ],
        ],
      );
    });

    test('refuses a file that is not in the format', () {
      void fails(String markdown, String message) => expect(
        () => parseExamples(markdown, path: 'x.md'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            message,
          ),
        ),
        reason: message,
      );

      fails('# Title\n', 'x.md: no example.');
      fails('```dart\na\n```\n', 'x.md:1: a fence under no heading.');
      fails('## Default\n\n```dart\na\n', 'x.md:3: a fence that never closes.');
      fails('## Default\n\n## `a`\n', 'x.md: no code under "## Default".');
      fails('## Default\n', 'x.md: no code under "## Default".');
      fails(
        '## chain\n\n```dart\na\n```\n',
        'x.md: cannot read the heading "## chain".',
      );
      fails(
        '## `a`\n\n```dart\na\n```\n',
        'x.md: the first example, and only the first, is the default.',
      );
      fails(
        '## Default\n\n```dart\na\n```\n\n## Default\n\n```dart\nb\n```\n',
        'x.md: the first example, and only the first, is the default.',
      );
    });
  });

  // The bundled data has no component that lacks a platform and no file of
  // another shape, so these run on a data directory written here.
  group('on data of another shape', () {
    late Directory data;

    void write(String path, String text) => File('${data.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);

    String example(String code) =>
        '# Sample\n\n## Default\n\n```dart\n$code\n```\n';

    Map<String, dynamic> component(String name, {required bool onWeb}) => {
      'name': name,
      'documentation': 'https://example.test/$name',
      'platforms': {
        'flutter': {'supported': true, 'className': 'Flutter$name'},
        'jaspr': {'supported': onWeb, 'className': onWeb ? 'Web$name' : null},
      },
    };

    setUp(() {
      data = Directory.systemTemp.createTempSync('coui_mcp_example_tools');
      write(
        'components/component_metadata.json',
        json.encode([
          component('both', onWeb: true),
          component('mobile', onWeb: false),
        ]),
      );
      for (final name in ['both', 'mobile']) {
        write(
          'components/examples/flutter/$name.md',
          example("import 'package:f/f.dart';\n\nfinal a = '$name';"),
        );
      }
      write(
        'components/examples/jaspr/both.md',
        example("import 'package:w/w.dart';\n\nfinal a = 'web';"),
      );
      write(
        'docs/$kPatternsFile',
        json.encode([
          {
            'name': 'pair',
            'title': 'Pair',
            'summary': 'Two components.',
            'components': ['both', 'mobile'],
          },
        ]),
      );
    });

    tearDown(() => data.deleteSync(recursive: true));

    test('a component that lacks the platform is an error', () {
      final reply = _reply(
        ExampleTools(
          dataPath: data.path,
        ).generateComponent({'component_name': 'mobile', 'target': 'jaspr'}),
      );

      expect(reply.isError, isTrue);
      expect(reply.body, {
        'error': 'Component mobile is not available for jaspr.',
        'targets': ['flutter'],
      });
    });

    test('a pattern names the components that lack the platform', () {
      final tools = ExampleTools(dataPath: data.path);
      final onWeb = _reply(
        tools.generatePattern({'pattern_name': 'pair', 'target': 'jaspr'}),
      );
      final onFlutter = _reply(tools.generatePattern({'pattern_name': 'Pair'}));

      expect(onWeb.isError, isFalse);
      expect(onWeb.body['unavailable'], ['mobile']);
      expect(
        [
          for (final shown in onWeb.body['components'] as List<dynamic>)
            (shown as Map<String, dynamic>)['component'],
        ],
        ['both'],
      );
      expect(onFlutter.body, isNot(contains('unavailable')));
      expect(onFlutter.body['components'], hasLength(2));
    });

    test('an examples file of another shape is an error, not a guess', () {
      write(
        'components/examples/flutter/both.md',
        '# Sample\n\n### Default\n\n```dart\nfinal a = 1;\n```\n',
      );
      final tools = ExampleTools(dataPath: data.path);
      final component = _reply(
        tools.generateComponent({'component_name': 'both'}),
      );
      final pattern = _reply(tools.generatePattern({'pattern_name': 'pair'}));

      for (final reply in [component, pattern]) {
        expect(reply.isError, isTrue);
        expect(reply.body.keys, ['error']);
        expect(reply.body['error'], contains('both.md'));
        expect(reply.body['error'], contains('a fence under no heading'));
      }
    });

    test('a table of another shape is an error, not a crash', () {
      void refuses(String path, String text, String message) {
        write(path, text);
        final tools = ExampleTools(dataPath: data.path);
        for (final reply in [
          _reply(tools.listPatterns()),
          _reply(tools.generatePattern({'pattern_name': 'pair'})),
        ]) {
          expect(reply.isError, isTrue, reason: text);
          expect(reply.body['error'], contains(message), reason: text);
        }
      }

      const table = 'docs/$kPatternsFile';
      refuses(table, '{"patterns": []}', 'expected a list of objects');
      refuses(table, '["pair"]', 'expected a list of objects');
      refuses(
        table,
        '[{"name": "pair", "title": "Pair", "summary": 1, "components": []}]',
        '"summary" of an entry is not a string',
      );
      refuses(
        table,
        '[{"name": "pair", "title": "Pair", "summary": "", "components": [1]}]',
        '"components" of an entry is not a list of strings',
      );

      write('components/component_metadata.json', '[{"name": 1}]');
      final reply = _reply(
        ExampleTools(
          dataPath: data.path,
        ).generateComponent({'component_name': 'both'}),
      );
      expect(reply.isError, isTrue);
      expect(reply.body['error'], contains('"name" of an entry'));
    });
  });

  test('a missing data directory is an error, not a crash', () {
    final reply = _reply(
      ExampleTools(
        dataPath: 'no/such/data',
      ).generateComponent({'component_name': 'button'}),
    );

    expect(reply.isError, isTrue);
    expect(reply.body['error'], contains('component_metadata.json'));
  });
}
