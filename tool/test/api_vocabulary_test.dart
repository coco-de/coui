// The API vocabulary (`docs/contributing/api-vocabulary.md`) names one
// spelling for each concept the components share, and
// `tool/api_vocabulary.dart` keeps new public parameters to it. The last
// group runs the check on the tree; the groups before it pin the reader and
// the rules the check rests on, because a parameter the reader does not see
// is a deviation nobody is told about.
//
// Runs from the repo root (`melos run test:tool`), like the tool itself.
@TestOn('vm')
library;

import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';

import '../api_vocabulary.dart';

/// What [readComponents] makes of [source] as the only file of a package.
({List<ApiComponent> components, List<String> unclassified}) _readAll(
  String source, {
  Set<String> exported = const {'Demo'},
  String package = 'coui_flutter',
  Map<String, String> more = const {},
  Version? languageVersion,
}) => readComponents(
  package: package,
  sources: {'packages/$package/lib/demo.dart': source, ...more},
  exported: exported,
  languageVersion: languageVersion,
);

List<ApiComponent> _read(
  String source, {
  Set<String> exported = const {'Demo'},
  String package = 'coui_flutter',
  Map<String, String> more = const {},
  Version? languageVersion,
}) => _readAll(
  source,
  exported: exported,
  package: package,
  more: more,
  languageVersion: languageVersion,
).components;

/// The parameters of [component] as `constructor.name: type`.
Map<String, String?> _parameters(ApiComponent component) => {
  for (final parameter in component.parameters)
    (parameter.constructor.isEmpty
            ? parameter.name
            : '${parameter.constructor}.${parameter.name}'):
        parameter.type,
};

/// The uses of the vocabulary in [source], as `label: concept status`.
List<String> _uses(String source, {Set<String> exported = const {'Demo'}}) => [
  for (final use in buildInventory(_read(source, exported: exported)).uses)
    '${use.label}: ${use.concept.id} ${use.status.name}',
];

Set<String> _deviations(
  String source, {
  Set<String> exported = const {'Demo'},
}) => buildInventory(_read(source, exported: exported)).deviations;

const _disabled =
    'final bool disabled;\n  const Demo({this.disabled = false});';

/// A throwaway repository with one component for each package, a baseline
/// and a guide whose counts are those of the tree.
final class _Fixture {
  _Fixture({
    String flutter =
        'final bool enabled;\n  const Demo({this.enabled = true});',
    String baseline = '',
  }) : root = Directory.systemTemp.createTempSync('api_vocabulary_test_') {
    addTearDown(() => root.deleteSync(recursive: true));
    component('coui_flutter', flutter);
    component('coui_web', 'const Demo();', base: 'StatelessComponent');
    for (final package in kVocabularyPackages.keys) {
      write('tool/test/public_api/$package/$package.txt', '# Names\nDemo\n');
      write(
        'packages/$package/pubspec.yaml',
        'name: $package\nenvironment:\n  sdk: ">=3.11.0 <4.0.0"\n',
      );
    }
    write(kVocabularyBaselinePath, baseline);
    syncGuide();
  }

  final Directory root;

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  void delete(String path) => File('${root.path}/$path').deleteSync();

  /// Writes the class `Demo` of [package] with [members] as its body.
  void component(
    String package,
    String members, {
    String base = 'StatelessWidget',
  }) => write(
    'packages/$package/lib/src/demo.dart',
    'class Demo extends $base {\n  $members\n}\n',
  );

  /// Writes a guide that shows the counts of the tree as it is now.
  void syncGuide() => write(
    kVocabularyGuidePath,
    _guideWith(renderCounts(readVocabularyInventory(root: root.path))),
  );

  ({int code, String out, String err}) run([List<String> args = const []]) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = runApiVocabulary(args, out: out, err: err, root: root.path);

    return (code: code, out: out.toString(), err: err.toString());
  }
}

String _guideWith(String counts) =>
    '# Vocabulary\n\n$kCountsStart\n$counts$kCountsEnd\n\n'
    'The table ends at `$kCountsEnd`.\n';

void main() {
  group('readComponents', () {
    test('reads the parameters of an exported widget, with their types', () {
      final component = _read('''
class Demo extends StatelessWidget {
  const Demo({super.key, required this.value, this.onChanged, String? label});
  final int value;
  final ValueChanged<int>? onChanged;
}
''').single;

      expect(component.name, 'Demo');
      expect(component.package, 'coui_flutter');
      expect(_parameters(component), {
        'value': 'int',
        'onChanged': 'ValueChanged<int>?',
        'label': 'String?',
      });
    });

    test('leaves out `key`, on a widget and passed up alike', () {
      final component = _read('''
class Demo extends StatelessWidget {
  const Demo({Key? key, this.enabled = true}) : super(key: key);
  final bool enabled;
}
''').single;

      expect(_parameters(component), {'enabled': 'bool'});
    });

    test('a class the snapshot does not hold is not a component', () {
      const source = '''
class Demo extends StatelessWidget {
  const Demo({this.enabled = true});
  final bool enabled;
}
class Hidden extends StatelessWidget {
  const Hidden({this.disabled = false});
  final bool disabled;
}
''';

      expect([for (final component in _read(source)) component.name], ['Demo']);
    });

    test('a class that is not a widget is not a component', () {
      const source = '''
class Demo { const Demo({this.disabled = false}); final bool disabled; }
class Loud extends ChangeNotifier {
  Loud({this.disabled = false});
  bool disabled;
}
class Quiet extends Loud { Quiet({super.disabled}); }
''';
      final read = _readAll(source, exported: {'Demo', 'Loud', 'Quiet'});

      expect(read.components, isEmpty);
      expect(read.unclassified, isEmpty);
    });

    test('follows the classes of the kit to a class of the framework', () {
      const source = '''
abstract class Base extends Middle { const Base(); }
abstract class Middle extends StatefulComponent { const Middle(); }
class Demo extends Base {
  const Demo({this.enabled = true});
  final bool enabled;
}
class Themed extends InheritedTheme {
  const Themed({this.enabled = true});
  final bool enabled;
}
class Loop extends Loop { const Loop(); }
class Typed<T> extends w.StatelessWidget<T> { const Typed({this.value}); final T? value; }
class Over extends Typed<int> { const Over({super.value}); }
''';
      final read = _readAll(
        source,
        exported: {'Demo', 'Themed', 'Loop', 'Typed', 'Over'},
      );

      expect(
        [for (final component in read.components) component.name],
        ['Demo', 'Themed', 'Typed', 'Over'],
      );
      expect(_parameters(read.components.last), {'value': 'T?'});
      expect(read.unclassified, isEmpty);
    });

    test('a base it cannot tell from a widget is reported', () {
      const source = '''
class Demo extends Flex { const Demo({this.disabled = false}); final bool disabled; }
class Under extends Demo { const Under({super.disabled}); }
class Hidden extends Wrap { const Hidden(); }
''';
      final read = _readAll(source, exported: {'Demo', 'Under'});

      expect(read.components, isEmpty);
      expect(read.unclassified, [
        'coui_flutter::Demo extends Flex',
        'coui_flutter::Under extends Flex',
      ]);
      for (final base in kOtherBases) {
        expect(
          RegExp(r'(Widget|Component)$').hasMatch(base) ||
              kWidgetBases.contains(base),
          isFalse,
          reason: '$base is in both lists',
        );
      }
    });

    test('a `super.` parameter gets its type from the class it reaches', () {
      final components = _read(
        '''
class Base extends StatelessWidget {
  const Base({this.disabled = false, this.onTap});
  final bool disabled;
  final VoidCallback? onTap;
}
class Demo extends Base {
  const Demo({super.disabled, void Function()? super.onTap, this.size});
  final double? size;
}
''',
      );
      final parameters = components.single.parameters;

      // A type the subclass writes is the type a caller sees.
      expect(_parameters(components.single), {
        'disabled': 'bool',
        'onTap': 'void Function()?',
        'size': 'double?',
      });
      expect(
        [for (final parameter in parameters) parameter.declaredBy],
        ['Base', 'Base', 'Demo'],
      );
    });

    test('through more than one class, and to a named constructor', () {
      final component = _read('''
class Root extends StatelessWidget {
  const Root({this.a}) : b = null;
  const Root.other({this.b}) : a = null;
  final int? a;
  final bool? b;
}
class Middle extends Root { const Middle({super.b}) : super.other(); }
class Demo extends Middle { const Demo.named({super.b}); }
''').single;

      expect(_parameters(component), {'named.b': 'bool?'});
      expect(component.parameters.single.declaredBy, 'Root');
    });

    test('a positional `super.` parameter takes its place', () {
      final component = _read('''
class Base extends StatelessWidget {
  const Base(@Deprecated('Gone') this.old, this.first, this.second, {this.named});
  final Object? old;
  final String first;
  final bool second;
  final int? named;
}
class Demo extends Base {
  const Demo(super.old, super.label, super.flag, {super.named});
}
''').single;

      expect(_parameters(component), {
        'old': 'Object?',
        'label': 'String',
        'flag': 'bool',
        'named': 'int?',
      });
    });

    test('a `super.` parameter that leaves the package keeps its name', () {
      final component = _read('''
class Demo extends ExternalWidget {
  const Demo({required super.child, super.disabled, bool? super.checked});
}
''').single;

      expect(_parameters(component), {
        'child': null,
        'disabled': null,
        'checked': 'bool?',
      });
      expect(component.parameters.first.declaredBy, 'Demo');
    });

    test('a named parameter of a private field has the public name', () {
      final component = _read('''
class Demo extends StatelessWidget {
  const Demo(this._first, {this._disabled = false, required this._onToggle});
  final int _first;
  final bool _disabled;
  final ValueChanged<bool> _onToggle;
}
''').single;

      expect(_parameters(component), {
        'first': 'int',
        'disabled': 'bool',
        'onToggle': 'ValueChanged<bool>',
      });
    });

    test('reads named and factory constructors, and only public ones', () {
      final component = _read('''
class Demo extends StatelessWidget {
  const Demo({this.value});
  const Demo.filled({this.value, this.checked});
  const Demo._({this.value, this.secret});
  @visibleForTesting
  const Demo.test({this.value, this.probe});
  factory Demo.of(bool isChecked) => Demo(value: isChecked);
  final bool? value;
  final bool? checked;
  final bool? secret;
  final bool? probe;
}
''').single;

      expect(_parameters(component), {
        'value': 'bool?',
        'filled.checked': 'bool?',
        'of.isChecked': 'bool',
      });
    });

    test(
      'a parameter two constructors take is one, unless its type differs',
      () {
        final component = _read('''
class Demo extends StatelessWidget {
  const Demo({this.value, this.onChanged}) : text = null;
  const Demo.text({String? value, this.onChanged}) : value = null, text = value;
  final int? value;
  final String? text;
  final VoidCallback? onChanged;
}
''').single;

        expect(
          [
            for (final parameter in component.parameters)
              '${parameter.constructor}.${parameter.name}: ${parameter.type}',
          ],
          ['.value: int?', '.onChanged: VoidCallback?', 'text.value: String?'],
        );
      },
    );

    test('leaves out what is deprecated', () {
      const source = '''
class Demo extends StatelessWidget {
  const Demo({this.enabled = true, @Deprecated('Use enabled') this.disabled});
  @Deprecated('Use Demo')
  const Demo.old({this.checked});
  @deprecated
  const Demo.older({this.toggled});
  final bool enabled;
  final bool? disabled;
  final bool? checked;
  final bool? toggled;
}
@Deprecated('Use Demo')
class Old extends StatelessWidget {
  const Old({this.disabled});
  final bool? disabled;
}
class New extends Old {
  const New({super.disabled, this.selectedValue});
  final int? selectedValue;
}
''';

      final components = _read(source, exported: {'Demo', 'Old', 'New'});

      expect(
        [for (final component in components) component.name],
        [
          'Demo',
          'New',
        ],
      );
      expect(_parameters(components.first), {'enabled': 'bool'});
      // `New` is not deprecated, and neither is what it takes.
      expect(_parameters(components.last), {
        'disabled': 'bool?',
        'selectedValue': 'int?',
      });
    });

    test('reads a function type written the old way', () {
      final component = _read('''
class Demo extends StatelessWidget {
  const Demo({void onToggle(bool open)?, int compare(String a, String b)});
}
''').single;

      expect(_parameters(component), {
        'onToggle': 'void Function(bool open)?',
        'compare': 'int Function(String a, String b)',
      });
    });

    test('reads a class that two files declare from both', () {
      final component = _read(
        'class Demo extends StatelessComponent {\n'
        '  const Demo({this.b});\n  final bool? b;\n}\n',
        package: 'coui_web',
        more: {
          'packages/coui_web/lib/a_stub.dart':
              'class Demo extends StatelessComponent {\n'
              '  const Demo({this.a});\n  final bool? a;\n}\n',
          'packages/coui_web/lib/b_other.dart': 'class Demo {}',
        },
      ).single;

      expect(_parameters(component), {'a': 'bool?', 'b': 'bool?'});
    });

    test('a mixin application and an alias have the constructors of '
        'their class', () {
      const source = '''
class Base extends StatelessWidget {
  const Base({this.disabled = false});
  const Base.on({this.checked = true});
  const Base._({this.secret});
  final bool disabled;
  final bool checked;
  final bool? secret;
}
class Mixed = Base with Shiny;
typedef Alias = Mixed;
typedef Callback = ValueChanged<int>;
class Under extends Mixed { const Under({super.disabled}); }
''';
      final read = _readAll(
        source,
        exported: {'Mixed', 'Alias', 'Callback', 'Under'},
      );
      final components = read.components;

      // `Callback` names no class of the package, so it is no class at all.
      expect(read.unclassified, isEmpty);

      expect(
        {
          for (final component in components)
            component.name: _parameters(component),
        },
        {
          'Mixed': {'disabled': 'bool', 'on.checked': 'bool'},
          'Alias': {'disabled': 'bool', 'on.checked': 'bool'},
          'Under': {'disabled': 'bool'},
        },
      );
      expect(
        components
            .firstWhere((component) => component.name == 'Under')
            .parameters
            .single
            .declaredBy,
        'Base',
      );
    });

    test('reads a constructor in the header of a class', () {
      final component = _read(
        '''
class Demo({super.key, required final bool disabled, this.onToggle})
    extends StatelessWidget {
  final ValueChanged<bool>? onToggle;
}
''',
        languageVersion: Version(3, 13, 0),
      ).single;

      expect(_parameters(component), {
        'disabled': 'bool',
        'onToggle': 'ValueChanged<bool>?',
      });
    });

    test('a file that does not parse is an error that names it', () {
      expect(
        () => _read('class Demo extends StatelessWidget { const Demo({ }'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            startsWith('packages/coui_flutter/lib/demo.dart: does not parse'),
          ),
        ),
      );
      // What a later language version allows is an error in an earlier one.
      expect(
        () =>
            _read('class Demo(final bool disabled) extends StatelessWidget {}'),
        throwsFormatException,
      );
    });

    test('exportedNames reads names and no comment or library', () {
      expect(
        exportedNames(
          '# Names\r\nDemo\r\n  Other  \nWeb [dart.library.js_interop]\n\n'
          '# Libraries\npackage:a/a.dart show B\ndart:core\n',
        ),
        {'Demo', 'Other', 'Web'},
      );
    });

    test('languageVersionOf reads the floor of the SDK constraint', () {
      Version read(String sdk) => languageVersionOf(
        'name: demo\nenvironment:\n  sdk: $sdk\n',
        path: 'pubspec.yaml',
      );

      expect(read('">=3.12.4 <4.0.0"'), Version(3, 12, 0));
      expect(read('^3.11.0'), Version(3, 11, 0));
      for (final pubspec in [
        'name: demo\n',
        'name: demo\nenvironment:\n  sdk: "<4.0.0"\n',
        'name: demo\nenvironment:\n  sdk: flutter\n',
        'name: [demo\n',
      ]) {
        expect(
          () => languageVersionOf(pubspec, path: 'a/pubspec.yaml'),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              startsWith('a/pubspec.yaml: '),
            ),
          ),
          reason: pubspec,
        );
      }
    });
  });

  group('the vocabulary', () {
    test('a parameter that follows a rule', () {
      expect(
        _uses('''
class Demo extends StatelessWidget {
  const Demo({
    this.enabled = true,
    this.value,
    this.initialValue,
    this.selected = false,
    this.onChanged,
    this.onOpenChanged,
    this.onDone,
  });
  final bool enabled;
  final String? value;
  final String? initialValue;
  final bool selected;
  final ValueChanged<String>? onChanged;
  final void Function(bool)? onOpenChanged;
  final OnDone? onDone;
}
'''),
        [
          'Demo.enabled: enabled follows',
          'Demo.value: value follows',
          'Demo.initialValue: initial-value follows',
          'Demo.selected: selected follows',
          'Demo.onChanged: change follows',
          'Demo.onOpenChanged: change follows',
        ],
      );
    });

    test('a parameter that deviates from a rule', () {
      expect(
        _uses('''
class Demo extends StatelessWidget {
  const Demo({
    this.disabled = false,
    this.isEnabled,
    this.checked,
    this.selectedValue,
    this.defaultValue,
    this.isSelected = false,
    this.active,
    this.onChange,
    this.onPressedChange,
    this.onValueChanged,
    this.onToggle,
    this.onToggled,
    this.onFlagChange,
  });
  final bool disabled;
  final bool? isEnabled;
  final bool? checked;
  final String? selectedValue;
  final String? defaultValue;
  final bool isSelected;
  final bool? active;
  final ValueChanged<String>? onChange;
  final CoreValueChanged<bool>? onPressedChange;
  final void Function(String)? onValueChanged;
  final ValueChanged<bool>? onToggle;
  final void Function(bool)? onToggled;
  final KitFlagHandler? onFlagChange;
}
'''),
        [
          'Demo.disabled: enabled deviates',
          'Demo.isEnabled: enabled deviates',
          'Demo.checked: value deviates',
          'Demo.selectedValue: value deviates',
          'Demo.defaultValue: initial-value deviates',
          'Demo.isSelected: selected deviates',
          'Demo.active: selected deviates',
          'Demo.onChange: change deviates',
          'Demo.onPressedChange: change deviates',
          'Demo.onValueChanged: change deviates',
          'Demo.onToggle: change deviates',
          'Demo.onToggled: change deviates',
          'Demo.onFlagChange: change deviates',
        ],
      );
    });

    test('a name of a family with another kind of type is not in it', () {
      expect(
        _uses('''
class Demo extends StatelessWidget {
  const Demo({
    this.disabled,
    this.selected,
    this.active,
    this.onChange,
    this.onClose,
    this.onToggle,
    this.onToggled,
    this.onNodeToggle,
    this.onChangeEnd,
    this.enabledBorder,
    this.index,
    this.open,
  });
  final Set<String>? disabled;
  final Set<int>? selected;
  final Color? active;
  final UiInputEventHandler? onChange;
  final UiMouseEventHandler onClose;
  final ValueChanged<TreeNode>? onToggle;
  final VoidCallback? onToggled;
  final ValueChanged<TreeNode>? onNodeToggle;
  final ValueChanged<double>? onChangeEnd;
  final bool? enabledBorder;
  final String? index;
  final Widget? open;
}
'''),
        isEmpty,
      );
    });

    test('a concept without a rule has no deviation', () {
      expect(
        _uses('''
class Demo extends StatelessWidget {
  const Demo({
    this.open = false,
    this.isExpanded,
    this.onClose,
    this.onDismissed,
    this.selectedIndex,
    this.page = 0,
    this.onSelect,
    this.onFilesSelected,
    this.multiple = false,
    this.allowEmpty = false,
  });
  final bool open;
  final bool? isExpanded;
  final VoidCallback? onClose;
  final void Function()? onDismissed;
  final int? selectedIndex;
  final int page;
  final ValueChanged<String>? onSelect;
  final void Function(List<String>)? onFilesSelected;
  final bool multiple;
  final bool allowEmpty;
}
'''),
        [
          'Demo.open: open-state open',
          'Demo.isExpanded: open-state open',
          'Demo.onClose: close-request open',
          'Demo.onDismissed: close-request open',
          'Demo.selectedIndex: selected-index open',
          'Demo.page: selected-index open',
          'Demo.onSelect: select-callback open',
          'Demo.onFilesSelected: select-callback open',
          'Demo.multiple: multiple-selection open',
          'Demo.allowEmpty: empty-selection open',
        ],
      );
    });

    test('a parameter without a written type is read by its name', () {
      // Nothing writes the type of a `super.` parameter that reaches a
      // class outside the package, or of a field declared `final x = ...`.
      expect(
        _uses('''
class Demo extends ExternalWidget {
  const Demo({this.disabled, super.onToggle, super.checked});
  final disabled;
}
'''),
        [
          'Demo.disabled: enabled deviates',
          'Demo.onToggle: change deviates',
          'Demo.checked: value deviates',
        ],
      );
    });

    test('a private field and a constructor in the header deviate alike', () {
      expect(
        _deviations('''
class Demo extends StatelessWidget {
  const Demo({this._disabled = false, this._onToggle});
  final bool _disabled;
  final ValueChanged<bool>? _onToggle;
}
'''),
        {'coui_flutter::Demo::disabled', 'coui_flutter::Demo::onToggle'},
      );
    });

    test('reads the shape of a callback from its type', () {
      const shapes = {
        'ValueChanged<bool>?': (1, true),
        'CoreValueChanged<({String start, String end})?>?': (1, true),
        'ValueSetter<Map<String, int>>': (1, false),
        'VoidCallback?': (0, true),
        'VoidCallback': (0, false),
        'void Function()': (0, false),
        'void Function(T)?': (1, true),
        'void Function(Map<String, int> value)': (1, false),
        'void Function((int, int) pair)?': (1, true),
        'void Function(void Function(int, int) next)?': (1, true),
        'void Function(double x, double y)?': (2, true),
        'void Function(double, double,)?': (2, true),
        'void Function(int itemId, {required bool selected})?': (2, true),
        'void Function(int id, {bool a, bool b,})': (3, false),
        'void Function(int, [int])?': (2, true),
        'bool Function(T)? ': (1, true),
        'OnChanged<T>?': (null, true),
        'Object': (null, false),
        '(int, int)': (null, false),
      };
      for (final MapEntry(key: type, value: (arguments, nullable))
          in shapes.entries) {
        expect(
          callbackShapeOf(type),
          (arguments: arguments, nullable: nullable),
          reason: type,
        );
      }
    });

    test('counts the shape of a callback once for a component', () {
      final inventory = buildInventory(
        _read('''
class Demo extends StatelessWidget {
  const Demo({this.onChanged, this.onOpenChanged, this.onMoved});
  const Demo.other({this.onChanged, required this.onSizeChanged});
  const Demo.typed({void Function(int)? onChanged})
    : this(onChanged: onChanged);
  final ValueChanged<int>? onChanged;
  final void Function(bool)? onOpenChanged;
  final void Function(double, double) onSizeChanged;
  final VoidCallback? onMoved;
}
'''),
      );
      final titles = [for (final (title, _) in kShapeRows) title];

      expect(
        Map.fromIterables(titles, shapeCounts(inventory, 'coui_flutter')),
        {
          'one argument': 2,
          'another number of arguments': 1,
          'not read from the type': 0,
          'nullable': 2,
          'required': 1,
        },
      );
      expect(shapeCounts(inventory, 'coui_web'), everyElement(0));
    });

    test('lists the components by package and name', () {
      ApiComponent component(String package, String name) =>
          ApiComponent(package: package, name: name, parameters: const []);
      final inventory = buildInventory(
        [
          component('coui_web', 'Alert'),
          component('coui_flutter', 'Tabs'),
          component('coui_flutter', 'Alert'),
        ],
        unclassified: ['b::B extends Y', 'a::A extends X'],
      );

      expect(
        [
          for (final component in inventory.components)
            '${component.package} ${component.name}',
        ],
        ['coui_flutter Alert', 'coui_flutter Tabs', 'coui_web Alert'],
      );
      expect(inventory.unclassified, ['a::A extends X', 'b::B extends Y']);
    });

    test('ids of the concepts are unique and every rule is a sentence', () {
      final ids = [for (final concept in kVocabularyConcepts) concept.id];

      expect(ids.toSet(), hasLength(ids.length));
      for (final concept in kVocabularyConcepts) {
        expect(concept.rule, endsWith('.'), reason: concept.id);
        expect(
          concept.rule.startsWith('Open: '),
          !concept.isDecided,
          reason: concept.id,
        );
      }
    });
  });

  group('checkVocabulary', () {
    VocabularyInventory inventory(String members) => buildInventory(
      _read('class Demo extends StatelessWidget {\n$members\n}\n'),
    );

    test('a parameter that follows the rule needs no entry', () {
      final check = checkVocabulary(
        inventory('const Demo({this.enabled = true}); final bool enabled;'),
        {},
      );

      expect(check.isClean, isTrue);
      expect(check.deviations, isEmpty);
    });

    test('a deviation the baseline holds passes', () {
      final check = checkVocabulary(
        inventory('const Demo({this.disabled = false}); final bool disabled;'),
        {'coui_flutter::Demo::disabled'},
      );

      expect(check.isClean, isTrue);
      expect(check.deviations, {'coui_flutter::Demo::disabled'});
    });

    test('a deviation the baseline does not hold is reported', () {
      final check = checkVocabulary(
        inventory(
          'const Demo({this.disabled = false, this.checked}); '
          'final bool disabled; final bool? checked;',
        ),
        {'coui_flutter::Demo::disabled'},
      );

      expect(check.isClean, isFalse);
      expect(check.added, ['coui_flutter::Demo::checked']);
      expect(check.stale, isEmpty);
    });

    test('a baseline entry that is no longer a deviation is reported', () {
      final check = checkVocabulary(
        inventory('const Demo({this.enabled = true}); final bool enabled;'),
        {'coui_flutter::Demo::disabled', 'coui_web::Gone::checked'},
      );

      expect(check.isClean, isFalse);
      expect(check.added, isEmpty);
      expect(check.stale, [
        'coui_flutter::Demo::disabled',
        'coui_web::Gone::checked',
      ]);
    });

    test('a component that forwards a baseline deviation is a new one', () {
      const base = '''
class Demo extends StatelessWidget {
  const Demo({this.disabled = false});
  final bool disabled;
}
''';
      const baseline = {'coui_flutter::Demo::disabled'};
      Set<String> added(String more) => checkVocabulary(
        buildInventory(_read('$base$more', exported: {'Demo', 'Other'})),
        baseline,
      ).added.toSet();

      expect(
        added('class Other extends Demo { const Other({super.disabled}); }'),
        {'coui_flutter::Other::disabled'},
      );
      expect(
        added(
          'class Other extends Demo {\n'
          '  const Other({bool disabled = false})\n'
          '    : super(disabled: disabled);\n'
          '}',
        ),
        {'coui_flutter::Other::disabled'},
      );
      expect(added('class Other = Demo with Shiny;'), {
        'coui_flutter::Other::disabled',
      });
    });

    test('where a deviation is declared does not change its entry', () {
      const baseline = {'coui_flutter::Demo::disabled'};
      for (final source in [
        // Another constructor takes it too.
        '''
class Demo extends StatelessWidget {
  const Demo({this.disabled = false});
  const Demo.other({this.disabled = true});
  final bool disabled;
}
''',
        // The field moved into a private base class.
        '''
class _Base extends StatelessWidget {
  const _Base({this.disabled = false});
  final bool disabled;
}
class Demo extends _Base { const Demo({super.disabled}); }
''',
      ]) {
        final check = checkVocabulary(buildInventory(_read(source)), baseline);

        expect(check.isClean, isTrue, reason: source);
      }
    });

    test('the baseline file is read and written the same way', () {
      const ids = {'coui_web::B::checked', 'coui_flutter::A::disabled'};
      final text = renderBaseline(ids);

      expect(parseBaseline(text), ids);
      expect(text, startsWith('# '));
      expect(
        text.trimRight().split('\n').where((line) => !line.startsWith('#')),
        ['coui_flutter::A::disabled', 'coui_web::B::checked'],
      );
      expect(parseBaseline('\n# note\r\n  a::B::c  \r\n'), {'a::B::c'});
    });
  });

  group('the command', () {
    test('passes when every deviation is in the baseline', () {
      final fixture = _Fixture(
        flutter: _disabled,
        baseline: 'coui_flutter::Demo::disabled\n',
      );

      for (final args in [
        <String>[],
        ['--ci'],
      ]) {
        final run = fixture.run(args);

        expect(run.code, 0, reason: '$args\n${run.err}');
        expect(run.err, isEmpty);
        expect(run.out, contains('1 deviations, all in the baseline'));
      }
    });

    test('fails on a new deviation and says where the rule is', () {
      final fixture = _Fixture(flutter: _disabled);

      final run = fixture.run(['--ci']);

      expect(run.code, 1);
      expect(
        run.err,
        contains('❌ coui_flutter::Demo::disabled: Whether the component'),
      );
      expect(run.err, contains('Name it `enabled`.'));
      expect(run.err, contains(kVocabularyGuidePath));
      expect(run.out, isNot(contains('✅')));
      expect(fixture.read(kVocabularyBaselinePath), isEmpty);
    });

    test('fails on a baseline entry that is no longer a deviation', () {
      final fixture = _Fixture(baseline: 'coui_flutter::Demo::disabled\n');

      final run = fixture.run(['--ci']);

      expect(run.code, 1);
      expect(
        run.err,
        contains('❌ coui_flutter::Demo::disabled: in the baseline'),
      );
      expect(run.err, contains(kVocabularyUpdateCommand));
    });

    test('fails on a class it cannot tell from a component', () {
      final fixture = _Fixture()
        ..component('coui_web', 'const Demo();', base: 'Flex')
        ..syncGuide();

      for (final args in [
        ['--ci'],
        ['--update'],
      ]) {
        final run = fixture.run(args);

        expect(run.code, 1, reason: '$args');
        expect(run.err, contains('❌ coui_web::Demo extends Flex'));
        expect(run.err, contains('kOtherBases'));
      }
    });

    test('`--update` removes an entry and never adds one', () {
      final fixture = _Fixture(
        flutter:
            'final bool disabled;\n  final bool? checked;\n'
            '  const Demo({this.disabled = false, this.checked});',
        baseline: 'coui_flutter::Demo::disabled\ncoui_web::Gone::checked\n',
      );

      final run = fixture.run(['--update']);

      expect(run.code, 1, reason: 'a deviation is left that it did not add');
      expect(run.err, contains('❌ coui_flutter::Demo::checked'));
      expect(parseBaseline(fixture.read(kVocabularyBaselinePath)), {
        'coui_flutter::Demo::disabled',
      });
      expect(run.out, contains('1 deviations'));
      expect(run.out, contains('1 removed'));
    });

    test('`--update` adds nothing to an empty baseline', () {
      final fixture = _Fixture(flutter: _disabled);

      final run = fixture.run(['--update']);

      expect(run.code, 1);
      expect(run.err, contains('❌ coui_flutter::Demo::disabled'));
      expect(fixture.read(kVocabularyBaselinePath), isEmpty);
    });

    test('`--update` leaves a baseline alone that needs no change', () {
      const baseline = '# Kept as written.\ncoui_flutter::Demo::disabled\n';
      final fixture = _Fixture(flutter: _disabled, baseline: baseline);

      final run = fixture.run(['--update']);

      expect(run.code, 0, reason: run.err);
      expect(run.out, contains('0 removed'));
      expect(fixture.read(kVocabularyBaselinePath), baseline);
    });

    test('the counts of the guide are checked and rewritten', () {
      final fixture = _Fixture()
        ..write(kVocabularyGuidePath, _guideWith('stale\n'));

      final stale = fixture.run(['--ci']);
      expect(stale.code, 1);
      expect(stale.err, contains('$kVocabularyGuidePath: the counts differ'));
      expect(stale.err, contains(kVocabularyUpdateCommand));

      expect(fixture.run(['--update']).code, 0);
      final table = fixture.run(['--table']);
      expect(table.code, 0);
      expect(table.out, contains('| enabled | `enabled` | 1 | 0 | follows |'));
      expect(fixture.read(kVocabularyGuidePath), _guideWith(table.out));
      expect(fixture.run(['--ci']).code, 0);
    });

    test('a file the check needs and does not find ends with 2', () {
      for (final path in [kVocabularyBaselinePath, kVocabularyGuidePath]) {
        for (final args in [
          <String>[],
          ['--ci'],
          ['--update'],
        ]) {
          final fixture = _Fixture(flutter: _disabled)..delete(path);

          final run = fixture.run(args);

          expect(run.code, 2, reason: '$path $args');
          expect(run.err, contains('❌ $path: the file is missing.'));
          expect(File('${fixture.root.path}/$path').existsSync(), isFalse);
        }
      }
    });

    test('a guide without the two marker lines ends with 2', () {
      for (final guide in [
        '# Vocabulary\n',
        '$kCountsEnd\n$kCountsStart\n',
      ]) {
        final fixture = _Fixture()..write(kVocabularyGuidePath, guide);

        for (final args in [
          ['--ci'],
          ['--update'],
        ]) {
          final run = fixture.run(args);

          expect(run.code, 2, reason: '$args');
          expect(run.err, contains(kCountsStart));
        }
        expect(fixture.read(kVocabularyGuidePath), guide);
      }
    });

    test('lists each component with its parameters', () {
      final fixture =
          _Fixture(
              flutter:
                  'const Demo({super.disabled, super.open, this.value});\n'
                  '  final bool? value;',
              baseline: 'coui_flutter::Demo::disabled\n',
            )
            ..write(
              'packages/coui_flutter/lib/src/base.dart',
              'class Base extends StatelessWidget {\n'
                  '  const Base({this.disabled = false, this.open = false});\n'
                  '  final bool disabled;\n  final bool open;\n}\n',
            )
            ..component(
              'coui_flutter',
              'const Demo({super.disabled, super.open, this.value});\n'
                  '  final bool? value;',
              base: 'Base',
            )
            ..syncGuide();

      final run = fixture.run();

      expect(run.code, 0, reason: run.err);
      expect(
        run.out,
        contains(
          'coui_flutter Demo\n'
          '  Demo.disabled: enabled, deviates (baseline) (from Base)\n'
          '  Demo.open: open-state, open question (from Base)\n'
          '  Demo.value: value, follows\n',
        ),
      );
      expect(run.out, isNot(contains('coui_web Demo')));
      expect(fixture.run(['--ci']).out, isNot(contains('Demo.open')));
    });

    test('a new deviation is listed in capitals', () {
      final run = _Fixture(flutter: _disabled).run();

      expect(run.code, 1);
      expect(run.out, contains('  Demo.disabled: enabled, DEVIATES\n'));
    });

    test('an input that cannot be read ends with 2', () {
      final unparsed = _Fixture()
        ..write('packages/coui_web/lib/broken.dart', 'class {');
      final broken = unparsed.run(['--ci']);
      expect(broken.code, 2);
      expect(
        broken.err,
        contains('packages/coui_web/lib/broken.dart: does not parse'),
      );

      final binary = _Fixture();
      File(
        '${binary.root.path}/packages/coui_web/lib/binary.dart',
      ).writeAsBytesSync([0xff, 0xfe, 0xfd]);
      final unread = binary.run(['--ci']);
      expect(unread.code, 2);
      expect(unread.err, contains('binary.dart: cannot be read as text.'));

      for (final path in [
        'tool/test/public_api/coui_web/coui_web.txt',
        'packages/coui_web/pubspec.yaml',
      ]) {
        final run = (_Fixture()..delete(path)).run(['--ci']);

        expect(run.code, 2, reason: path);
        expect(run.err, contains('is missing'), reason: path);
      }
    });

    test('reads each package in the language version of its pubspec', () {
      const header =
          'class Demo({super.key, this.disabled = false}) '
          'extends StatelessWidget {\n  final bool disabled;\n}\n';
      final fixture = _Fixture()
        ..write('packages/coui_flutter/lib/src/demo.dart', header);

      final early = fixture.run(['--ci']);
      expect(early.code, 2);
      expect(early.err, contains('demo.dart: does not parse'));

      fixture.write(
        'packages/coui_flutter/pubspec.yaml',
        'name: coui_flutter\nenvironment:\n  sdk: ^3.13.0\n',
      );
      final late = fixture.run(['--ci']);
      expect(late.code, 1);
      expect(late.err, contains('❌ coui_flutter::Demo::disabled'));
    });

    test('a wrong call ends with 64 and changes nothing', () {
      final fixture = _Fixture(baseline: 'coui_flutter::Demo::gone\n');

      for (final args in [
        ['--fix'],
        ['--ci', '--update'],
        ['--update', 'extra'],
        ['--help', '--update'],
      ]) {
        final run = fixture.run(args);

        expect(run.code, 64, reason: '$args');
        expect(run.err, contains('Usage:'));
      }
      expect(
        fixture.read(kVocabularyBaselinePath),
        'coui_flutter::Demo::gone\n',
      );
      for (final flag in ['--help', '-h']) {
        final help = fixture.run([flag]);

        expect(help.code, 0);
        expect(help.out, contains('Usage:'));
        expect(help.err, isEmpty);
      }
    });
  });

  group('this repository', () {
    late final inventory = readVocabularyInventory();
    late final guide = File(kVocabularyGuidePath).readAsStringSync();
    late final baseline = parseBaseline(
      File(kVocabularyBaselinePath).readAsStringSync(),
    );

    test('passes the check', () {
      final out = StringBuffer();
      final err = StringBuffer();

      final code = runApiVocabulary(['--ci'], out: out, err: err);

      expect(code, 0, reason: '$err');
    });

    test('the baseline is exactly the deviations of today', () {
      expect(baseline, inventory.deviations);
      for (final id in baseline) {
        expect(
          id,
          matches(RegExp(r'^coui_(flutter|web)::[A-Z]\w*::[a-z]\w*$')),
        );
      }
    });

    test('reads the components of both packages', () {
      for (final package in kVocabularyPackages.keys) {
        final names = {
          for (final component in inventory.components)
            if (component.package == package) component.name,
        };

        expect(names.length, greaterThan(150), reason: package);
        expect(
          names,
          containsAll(['Button', 'Checkbox', 'Dialog', 'Tabs']),
          reason: package,
        );
      }
      expect(
        inventory.components.map((component) => component.name),
        isNot(contains('CoreButtonStyle')),
      );
      expect(inventory.unclassified, isEmpty);
    });

    test('a rule is declared exactly where the components agree', () {
      // The guide declares a rule when at least three of four components
      // that have the concept follow it, on both platforms. A concept below
      // that on either platform is an open question. If the kit moves, this
      // fails and the guide is read again.
      for (final concept in kVocabularyConcepts) {
        final shares = {
          for (final package in kVocabularyPackages.keys)
            package: agreementOn(inventory, concept, package),
        };

        if (concept.isDecided) {
          expect(
            shares.values.every((share) => share >= kRuleShare),
            isTrue,
            reason: '${concept.id} has a rule and $shares follow it',
          );
        } else {
          expect(
            shares.values.any((share) => share < kRuleShare),
            isTrue,
            reason: '${concept.id} is open and one spelling leads: $shares',
          );
        }
        expect(
          componentsWith(inventory, concept, 'coui_flutter'),
          isNotEmpty,
          reason: '${concept.id} matches nothing',
        );
      }
    });

    test('the shape the guide gives a change callback is the usual one', () {
      final titles = [for (final (title, _) in kShapeRows) title];
      for (final package in kVocabularyPackages.keys) {
        final counts = shapeCounts(inventory, package);
        final total =
            counts[titles.indexOf('nullable')] +
            counts[titles.indexOf('required')];

        expect(total, greaterThan(50), reason: package);
        expect(
          counts.take(3).fold<int>(0, (sum, count) => sum + count),
          total,
          reason: package,
        );
        for (final title in ['one argument', 'nullable']) {
          expect(
            counts[titles.indexOf(title)] / total,
            greaterThanOrEqualTo(kRuleShare),
            reason: '$package, $title',
          );
        }
      }
    });

    test('the guide shows the counts of the inventory', () {
      expect(countsIn(guide), renderCounts(inventory));
    });

    test('the guide names every concept, the commands and the way out', () {
      for (final concept in kVocabularyConcepts) {
        expect(guide, contains('| `${concept.id}` |'), reason: concept.id);
      }
      expect(guide, contains(kVocabularyUpdateCommand));
      expect(guide, contains('dart run tool/api_vocabulary.dart --ci'));
      expect(guide, contains(kVocabularyBaselinePath));
      expect(guide, contains('](upgrading.md'));
      expect(guide, contains('${(kRuleShare * 100).round()}%'));
      expect(
        File('docs/contributing/README.md').readAsStringSync(),
        contains('](api-vocabulary.md)'),
      );
    });

    test('the deviations the guide lists are those of the baseline', () {
      const packages = {'Flutter': 'coui_flutter', 'Web': 'coui_web'};
      final row = RegExp(
        r'^\| `(\w+)\.(\w+)` \| ([A-Za-z, ]+) \|',
        multiLine: true,
      );
      final section = guide.substring(
        guide.indexOf('\n## 지금의 편차\n'),
        guide.indexOf('\n## 검사 실행\n'),
      );
      final listed = {
        for (final match in row.allMatches(section))
          for (final platform in match[3]!.split(', '))
            '${packages[platform.trim()]}::${match[1]}::${match[2]}',
      };

      expect(listed, baseline);
    });

    test('the workflow that runs this test watches the files it reads', () {
      final workflow = File(
        '.github/workflows/public-ci.yml',
      ).readAsStringSync();
      final push = workflow.indexOf('\n  push:\n');
      final jobs = workflow.indexOf('\njobs:\n');
      expect(push, greaterThan(0));
      expect(jobs, greaterThan(push));
      // A pull request and a push to main each have a list of paths.
      final triggers = {
        'pull_request': workflow.substring(0, push),
        'push': workflow.substring(push, jobs),
      };
      final entry = RegExp(r"^      - '([^']+)'$", multiLine: true);

      for (final MapEntry(key: trigger, value: text) in triggers.entries) {
        final patterns = [
          for (final match in entry.allMatches(text)) match[1]!,
        ];
        bool watched(String path) => patterns.any(
          (pattern) =>
              pattern == path ||
              (pattern.endsWith('/**') &&
                  path.startsWith(
                    pattern.substring(0, pattern.length - 2),
                  )) ||
              // `tool/*.dart`: the Dart files directly in one directory.
              (pattern.endsWith('/*.dart') &&
                  path.endsWith('.dart') &&
                  path.startsWith(
                    pattern.substring(0, pattern.length - 6),
                  ) &&
                  !path.substring(pattern.length - 6).contains('/')),
        );

        for (final path in [
          'tool/api_vocabulary.dart',
          'tool/test/api_vocabulary_test.dart',
          kVocabularyBaselinePath,
          kVocabularyGuidePath,
          'packages/coui_flutter/lib/coui_flutter.dart',
          'tool/test/public_api/coui_web/coui_web.txt',
        ]) {
          expect(watched(path), isTrue, reason: '$trigger: $path');
        }
      }
    });
  });
}
