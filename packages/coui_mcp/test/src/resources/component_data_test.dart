import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/src/resources/category_resources.dart';
import 'package:coui_mcp/src/resources/component_names.dart';
import 'package:coui_mcp/src/resources/component_resources.dart';
import 'package:test/test.dart';

/// The bundled component data is generated from the documentation catalog
/// (`cd docs_core && dart run tool/gen_mcp_data.dart`). The test that it
/// equals the generator's output lives in `docs_core`. These tests assert
/// what the server relies on, through the classes that read the data.
void main() {
  const dataPath = 'data';
  const platforms = ['flutter', 'jaspr'];

  late List<Map<String, dynamic>> components;
  late ComponentResources componentResources;
  late CategoryResources categoryResources;

  Map<String, dynamic> platformOf(Map<String, dynamic> component, String key) =>
      (component['platforms'] as Map<String, dynamic>)[key]
          as Map<String, dynamic>;

  Future<String> textOf(Future<Map<String, dynamic>> resource) async {
    final contents = (await resource)['contents'] as List<dynamic>;
    expect(contents, hasLength(1));

    return (contents.single as Map<String, dynamic>)['text'] as String;
  }

  Future<Map<String, dynamic>> jsonOf(
    Future<Map<String, dynamic>> resource,
  ) async => json.decode(await textOf(resource)) as Map<String, dynamic>;

  setUpAll(() {
    final file = File('$dataPath/components/component_metadata.json');
    components = (json.decode(file.readAsStringSync()) as List<dynamic>)
        .cast<Map<String, dynamic>>();
  });

  setUp(() {
    componentResources = ComponentResources(
      dataPath: dataPath,
      docsPath: '$dataPath/docs',
    );
    categoryResources = CategoryResources(
      dataPath: dataPath,
      docsPath: '$dataPath/docs',
    );
  });

  group('component metadata', () {
    test('has the fields the server reads, for every component', () {
      expect(components, isNotEmpty);
      for (final component in components) {
        final name = component['name'];
        expect(name, isA<String>());
        expect(
          name,
          matches(RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$')),
          reason: 'a name is written in snake case',
        );
        for (final key in ['displayName', 'description', 'category']) {
          expect(component[key], isA<String>(), reason: '$name: $key');
          expect(component[key], isNotEmpty, reason: '$name: $key');
        }
        expect(
          component['documentation'],
          startsWith('https://'),
          reason: '$name: documentation',
        );
        expect(
          (component['platforms'] as Map<String, dynamic>).keys,
          platforms,
          reason: '$name: platforms',
        );
      }
    });

    test('names every component once', () {
      final keys = [
        for (final component in components)
          componentKey(component['name'] as String),
      ];
      expect(keys.toSet(), hasLength(keys.length));
    });

    test('states a class and examples exactly for a supported platform', () {
      for (final component in components) {
        var supported = 0;
        for (final key in platforms) {
          final platform = platformOf(component, key);
          final reason = '${component['name']} ($key)';
          expect(platform['package'], startsWith('package:'), reason: reason);
          if (platform['supported'] == true) {
            supported++;
            expect(
              platform['className'],
              matches(RegExp(r'^[A-Z][A-Za-z0-9]*$')),
              reason: reason,
            );
            expect(platform['exampleCount'], greaterThan(0), reason: reason);
          } else {
            expect(platform['supported'], isFalse, reason: reason);
            expect(platform['className'], isNull, reason: reason);
            expect(platform['exampleCount'], 0, reason: reason);
          }
        }
        expect(
          supported,
          greaterThan(0),
          reason: '${component['name']} supports no platform',
        );
      }
    });
  });

  group('example files', () {
    test('are exactly the files the metadata calls for', () {
      final expected = {
        for (final component in components)
          for (final key in platforms)
            if (platformOf(component, key)['supported'] == true)
              'examples/$key/${component['name']}.md',
      };
      final root = Directory('$dataPath/components');
      final found = {
        for (final entity in root.listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.md'))
            entity.path.substring(root.path.length + 1).replaceAll(r'\', '/'),
      };
      expect(found.difference(expected), isEmpty, reason: 'not in the data');
      expect(expected.difference(found), isEmpty, reason: 'missing files');
    });

    test('hold as many examples as the metadata counts', () {
      for (final component in components) {
        for (final key in platforms) {
          final platform = platformOf(component, key);
          if (platform['supported'] != true) continue;
          final file = File(
            '$dataPath/components/examples/$key/${component['name']}.md',
          );
          final lines = file.readAsLinesSync();
          final headings = lines.where((line) => line.startsWith('## '));
          final reason = '${component['name']} ($key)';
          expect(headings, hasLength(platform['exampleCount']), reason: reason);
          // The default example comes first. Its heading also names the
          // variants that show the same example.
          expect(headings.first, startsWith('## Default'), reason: reason);
          expect(
            lines,
            contains("import '${platform['package']}';"),
            reason: reason,
          );
        }
      }
    });
  });

  group('component resources', () {
    test('the overview shows the fields of the metadata', () async {
      final overview = await jsonOf(
        componentResources.getResource('coui://component/accordion/overview'),
      );
      final accordion = findComponent(components, 'accordion')!;
      expect(overview.keys, [
        'name',
        'displayName',
        'description',
        'category',
        'documentation',
        'platforms',
      ]);
      for (final key in overview.keys) {
        expect(overview[key], accordion[key], reason: key);
      }
    });

    test('the overview is the default section', () async {
      expect(
        await textOf(
          componentResources.getResource('coui://component/accordion'),
        ),
        await textOf(
          componentResources.getResource('coui://component/accordion/overview'),
        ),
      );
    });

    test('examples are code for every supported platform', () async {
      for (final component in components) {
        final name = component['name'] as String;
        final text = await textOf(
          componentResources.getResource('coui://component/$name/examples'),
        );
        for (final key in platforms) {
          final platform = platformOf(component, key);
          final import = "import '${platform['package']}';";
          if (platform['supported'] == true) {
            expect(text, contains(import), reason: '$name ($key)');
          } else {
            expect(text, isNot(contains(import)), reason: '$name ($key)');
          }
        }
        expect(text, contains('```dart\n'), reason: name);
        expect(text, endsWith('```\n'), reason: name);
      }
    });

    test('examples of one platform are that file alone', () async {
      for (final key in platforms) {
        final text = await textOf(
          componentResources.getResource(
            'coui://component/date_picker/examples/$key',
          ),
        );
        expect(
          text,
          File(
            '$dataPath/components/examples/$key/date_picker.md',
          ).readAsStringSync(),
        );
      }
      final both = await textOf(
        componentResources.getResource('coui://component/date_picker/examples'),
      );
      for (final key in platforms) {
        final file = File('$dataPath/components/examples/$key/date_picker.md');
        expect(both, contains(file.readAsStringSync().trimRight()));
      }
    });

    test('a platform is named as the tools name it', () async {
      Future<String> examplesFor(String target) => textOf(
        componentResources.getResource(
          'coui://component/button/examples/$target',
        ),
      );

      expect(await examplesFor('web'), await examplesFor('jaspr'));
      expect(await examplesFor('coui_web'), await examplesFor('jaspr'));
      expect(await examplesFor('Flutter'), await examplesFor('flutter'));
      expect(await examplesFor('flutter'), isNot(await examplesFor('jaspr')));
      await expectLater(
        examplesFor('swift'),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            allOf(contains('Unknown platform: swift'), contains('jaspr')),
          ),
        ),
      );
    });

    test('a URI with more segments than its section takes fails', () async {
      for (final uri in [
        'coui://component/button/overview/flutter',
        'coui://component/button/examples/flutter/more',
      ]) {
        await expectLater(
          componentResources.getResource(uri),
          throwsA(
            isA<Exception>().having(
              (error) => error.toString(),
              'message',
              contains('Invalid component URI format'),
            ),
          ),
          reason: uri,
        );
      }
    });

    test('a name is found however it is written', () async {
      final expected = await textOf(
        componentResources.getResource('coui://component/date_picker/overview'),
      );
      for (final name in [
        'date-picker',
        'Date_Picker',
        'DATE-PICKER',
        'DatePicker',
        'datepicker',
      ]) {
        expect(
          await textOf(
            componentResources.getResource('coui://component/$name/overview'),
          ),
          expected,
          reason: name,
        );
      }
      expect(
        findComponent(components, ' date-picker ')?['name'],
        'date_picker',
      );
      expect(findComponent(components, 'Date Picker')?['name'], 'date_picker');
    });

    test('a name the kit does not have is not found', () async {
      // `multiselect` was in the hand-written data and never in the kit.
      expect(findComponent(components, 'multiselect'), isNull);
      await expectLater(
        componentResources.getResource(
          'coui://component/multiselect/overview',
        ),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Component not found: multiselect'),
          ),
        ),
      );
    });
  });

  group('component names', () {
    Map<String, dynamic> component(
      String name, {
      String? displayName,
      String? flutter,
      String? jaspr,
      String description = 'A component',
    }) => {
      'name': name,
      'displayName': displayName ?? name,
      'description': description,
      'platforms': {
        'flutter': {'supported': flutter != null, 'className': flutter},
        'jaspr': {'supported': jaspr != null, 'className': jaspr},
      },
    };

    Iterable<String> classNamesOf(Map<String, dynamic> component) sync* {
      for (final key in platforms) {
        final className = platformOf(component, key)['className'];
        if (className is String) yield className;
      }
    }

    test('the key ignores letter case, hyphens, underscores and spaces', () {
      for (final name in [
        'date_picker',
        'date-picker',
        'DatePicker',
        'Date Picker',
        ' DATE__PICKER ',
      ]) {
        expect(componentKey(name), 'datepicker', reason: name);
      }
      expect(componentKey('button'), 'button');
      expect(componentKey('-_ '), isEmpty);
    });

    test('every display name and class name finds its component', () {
      var differing = 0;
      for (final component in components) {
        final name = component['name'] as String;
        for (final other in [
          component['displayName'] as String,
          ...classNamesOf(component),
        ]) {
          expect(
            findComponent(components, other)?['name'],
            name,
            reason: other,
          );
          if (componentKey(other) != componentKey(name)) differing++;
        }
      }
      // Some class names are not the name of their component. Without them
      // this test would only repeat the lookup by name.
      expect(differing, greaterThan(0));
      expect(findComponent(components, 'DragScope')?['name'], 'drag');
    });

    test('the name of a component wins over the class name of another', () {
      final list = [
        component('scope', flutter: 'Scope'),
        component('drag', flutter: 'Scope'),
      ];

      expect(findComponent(list, 'Scope')?['name'], 'scope');
      expect(findComponent(list.reversed, 'Scope')?['name'], 'scope');
    });

    test('a class name that two components share finds neither', () {
      final list = [
        component('drag', flutter: 'Scope'),
        component('drop', jaspr: 'Scope'),
        component('other', displayName: 'Other', flutter: 'Another'),
      ];

      expect(findComponent(list, 'Scope'), isNull);
      expect(findComponent(list, 'drag')?['name'], 'drag');
      expect(findComponent(list, 'Another')?['name'], 'other');
      expect(findComponent(list, ''), isNull);
    });

    test('a component is among the results for each of its names', () {
      for (final component in components) {
        final name = component['name'] as String;
        for (final query in {
          name,
          name.replaceAll('_', '-'),
          name.replaceAll('_', ' '),
          component['displayName'] as String,
          ...classNamesOf(component),
        }) {
          expect(
            searchComponents(components, query).map((found) => found['name']),
            contains(name),
            // More than the limit matched before it. Results need an order
            // that puts a component first for its own name.
            reason: 'a search for `$query` does not show $name',
          );
        }
      }
    });

    test('a search returns the first matches, up to the limit', () {
      const query = 'e';
      final matching = [
        for (final component in components)
          if (componentMatches(component, query)) component,
      ];

      expect(matching.length, greaterThan(kSearchLimit));
      expect(
        searchComponents(components, query),
        matching.take(kSearchLimit).toList(),
      );
      expect(searchComponents(components, ''), components.take(kSearchLimit));
      expect(searchComponents(components, 'no such component'), isEmpty);
    });

    test('a search reads the description as it is written', () {
      final list = [
        component('alpha', description: 'Shows a two-word label'),
        component('beta', description: 'Shows a twoword label'),
        component('gamma', flutter: 'TwoWord'),
      ];
      List<Object?> found(String query) => [
        for (final component in searchComponents(list, query))
          component['name'],
      ];

      // Words of a description match with their separators.
      expect(found('two-word'), ['alpha', 'gamma']);
      expect(found('TWOWORD'), ['beta', 'gamma']);
      expect(found(' label '), ['alpha', 'beta']);
      // A name matches without them.
      expect(found('two word'), ['gamma']);
      expect(found('two_w'), ['gamma']);
    });

    test('a query of separators only is looked for as written', () {
      final list = [
        component('date_picker'),
        component('button', description: 'Press - or hold'),
        component('card'),
      ];

      expect(searchComponents(list, '_').map((found) => found['name']), [
        'date_picker',
      ]);
      expect(searchComponents(list, '-').map((found) => found['name']), [
        'button',
      ]);
    });

    test('a component without a description is found by its names', () {
      final list = [
        {'name': 'date_picker'},
        {'name': 'card', 'platforms': 'none'},
      ];

      expect(searchComponents(list, 'DatePicker'), [list.first]);
      expect(findComponent(list, 'date-picker'), list.first);
      expect(findComponent(list, 'DatePickers'), isNull);
    });
  });

  // The bundled data has no component that lacks a platform, an example file
  // or a category. A data directory made for the test shows what the readers
  // do with one (`--data-path` takes such a directory).
  group('a data directory of its own', () {
    late Directory data;

    Map<String, dynamic> platform({required bool supported}) => {
      'supported': supported,
      'package': 'package:kit/kit.dart',
      'className': supported ? 'Thing' : null,
      'exampleCount': supported ? 1 : 0,
    };

    void write(
      List<Map<String, dynamic>> metadata, {
      Map<String, String> examples = const {},
    }) {
      File('${data.path}/components/component_metadata.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(json.encode(metadata));
      for (final MapEntry(key: file, value: text) in examples.entries) {
        File('${data.path}/components/examples/$file')
          ..createSync(recursive: true)
          ..writeAsStringSync(text);
      }
    }

    Future<String> read(String uri) => textOf(
      ComponentResources(
        dataPath: data.path,
        docsPath: '${data.path}/docs',
      ).getResource(uri),
    );

    Matcher failsWith(String message) => throwsA(
      isA<Exception>().having(
        (error) => error.toString(),
        'message',
        'Exception: $message',
      ),
    );

    setUp(() {
      data = Directory.systemTemp.createTempSync('coui_mcp_data_');
      addTearDown(() => data.deleteSync(recursive: true));
    });

    test(
      'examples leave out a platform the component does not support',
      () async {
        write(
          [
            {
              'name': 'only_flutter',
              'displayName': 'OnlyFlutter',
              'description': 'For one platform',
              'platforms': {
                'flutter': platform(supported: true),
                'jaspr': platform(supported: false),
              },
            },
          ],
          examples: {
            'flutter/only_flutter.md': '# Flutter\n',
            // Not read: the metadata says the platform is not supported.
            'jaspr/only_flutter.md': '# Jaspr\n',
          },
        );

        expect(
          await read('coui://component/only_flutter/examples'),
          '# Flutter\n',
        );
        expect(
          await read('coui://component/only-flutter/examples/flutter'),
          '# Flutter\n',
        );
        await expectLater(
          read('coui://component/only_flutter/examples/jaspr'),
          failsWith('Component only_flutter is not available for jaspr'),
        );
        await expectLater(
          read('coui://component/only_flutter/examples/web'),
          failsWith('Component only_flutter is not available for jaspr'),
        );
      },
    );

    test('a platform the metadata does not name is unknown', () async {
      write(
        [
          {
            'name': 'thing',
            'platforms': {'flutter': platform(supported: true)},
          },
        ],
        examples: {'flutter/thing.md': '# Flutter\n'},
      );

      expect(await read('coui://component/thing/examples'), '# Flutter\n');
      await expectLater(
        read('coui://component/thing/examples/jaspr'),
        failsWith('Unknown platform: jaspr. Known: flutter'),
      );
    });

    test('a component that supports no platform has no examples', () async {
      write([
        {
          'name': 'nowhere',
          'platforms': {
            'flutter': platform(supported: false),
            'jaspr': platform(supported: false),
          },
        },
        {'name': 'bare'},
      ]);

      for (final name in ['nowhere', 'bare']) {
        await expectLater(
          read('coui://component/$name/examples'),
          failsWith('Component $name has no examples'),
          reason: name,
        );
      }
      await expectLater(
        read('coui://component/bare/examples/flutter'),
        failsWith('Unknown platform: flutter. Known: '),
      );
    });

    test('an example file that is missing is an error that names it', () async {
      write(
        [
          {
            'name': 'thing',
            'platforms': {
              'flutter': platform(supported: true),
              'jaspr': platform(supported: true),
            },
          },
        ],
        examples: {'flutter/thing.md': '# Flutter\n'},
      );
      final missing = '${data.path}/components/examples/jaspr/thing.md';

      expect(
        await read('coui://component/thing/examples/flutter'),
        '# Flutter\n',
      );
      for (final uri in [
        'coui://component/thing/examples',
        'coui://component/thing/examples/jaspr',
      ]) {
        await expectLater(
          read(uri),
          failsWith('Examples file not found: $missing'),
          reason: uri,
        );
      }
    });

    test('the documents of two platforms are one blank line apart', () async {
      write(
        [
          {
            'name': 'thing',
            'platforms': {
              'flutter': platform(supported: true),
              'jaspr': platform(supported: true),
            },
          },
        ],
        examples: {
          'flutter/thing.md': '# Flutter\n\ncode\n\n\n',
          'jaspr/thing.md': '# Jaspr\n',
        },
      );

      expect(
        await read('coui://component/thing/examples'),
        '# Flutter\n\ncode\n\n# Jaspr\n',
      );
    });

    test('categories keep the order of the metadata', () async {
      write([
        {'name': 'b_first', 'description': '', 'category': 'second'},
        {'name': 'no_category', 'description': ''},
        {'name': 'a_last', 'description': '', 'category': 'first'},
        {'name': 'b_second', 'description': '', 'category': 'second'},
      ]);
      Future<Map<String, dynamic>> category(String id) => jsonOf(
        CategoryResources(
          dataPath: data.path,
          docsPath: '${data.path}/docs',
        ).getResource('coui://category/$id'),
      );

      final all = await category('all');
      expect(all.keys, ['second', CategoryResources.uncategorized, 'first']);
      expect((all['second'] as Map<String, dynamic>)['components'], [
        'b_first',
        'b_second',
      ]);
      // A component that states no category is listed, not dropped.
      expect(
        (await category(CategoryResources.uncategorized))['components'],
        [
          {'name': 'no_category', 'description': ''},
        ],
      );
      expect(CategoryResources.uncategorized, 'other');
    });
  });

  group('category resources', () {
    test('list each component under the category of its overview', () async {
      final all = await jsonOf(
        categoryResources.getResource('coui://category/all'),
      );
      final listed = <String>[];
      for (final MapEntry(key: category, value: group) in all.entries) {
        final names = ((group as Map<String, dynamic>)['components'] as List)
            .cast<String>();
        expect(group['count'], names.length, reason: category);
        expect(names, isNotEmpty, reason: category);
        for (final name in names) {
          final overview = await jsonOf(
            componentResources.getResource(
              'coui://component/$name/overview',
            ),
          );
          expect(overview['category'], category, reason: name);
        }
        listed.addAll(names);
      }
      expect(listed.toSet(), {
        for (final component in components) component['name'],
      });
      expect(listed, hasLength(components.length));
    });

    test('one category holds the entries of the metadata', () async {
      final all = await jsonOf(
        categoryResources.getResource('coui://category/all'),
      );
      for (final category in all.keys) {
        final one = await jsonOf(
          categoryResources.getResource('coui://category/$category'),
        );
        final expected = [
          for (final component in components)
            if (component['category'] == category) component,
        ];
        expect(one['category'], category);
        expect(one['count'], expected.length);
        expect(one['components'], expected);
      }
    });

    test('an unknown category fails and names the known ones', () async {
      final all = await jsonOf(
        categoryResources.getResource('coui://category/all'),
      );
      await expectLater(
        categoryResources.getResource('coui://category/no-such-category'),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            allOf(
              contains('Unknown category: no-such-category'),
              contains('${all.keys.join(', ')}, all'),
            ),
          ),
        ),
      );
    });
  });
}
