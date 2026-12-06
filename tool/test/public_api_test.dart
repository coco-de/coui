// The public API snapshots under `tool/test/public_api/` pin every name the
// published packages export. The last group compares them with the tree; the
// groups before it pin the scanner the comparison rests on, because a
// declaration the scanner does not see is a name missing from a snapshot, and
// nothing else would notice.
//
// Runs from the repo root (`melos run test:tool`), like the tool itself.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../public_api.dart';

List<TopLevelDeclaration> _declarations(String source) =>
    parseUnit(source).declarations;

List<String> _names(String source) => [
  for (final declaration in _declarations(source)) declaration.name,
];

/// A throwaway repository holding one package, `demo`.
final class _Fixture {
  _Fixture() : root = Directory.systemTemp.createTempSync('public_api_test_') {
    addTearDown(() => root.deleteSync(recursive: true));
    write('packages/demo/pubspec.yaml', 'name: demo\nversion: 1.0.0\n');
  }

  final Directory root;

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  List<LibrarySurface> surfaces() => collectSurfaces(
    root: root.path,
    packageDirectories: const ['packages/demo'],
  );

  LibrarySurface surface() => surfaces().single;
}

void main() {
  group('parseUnit finds every kind of top-level declaration', () {
    test('a class behind any modifiers, and a mixin application', () {
      const source = '''
class Plain {}
abstract class Abstract {}
abstract interface class AbstractInterface {}
abstract base mixin class AbstractBaseMixin {}
base class Base {}
final class Final {}
interface class Interface {}
mixin class MixinClass {}
sealed class Sealed {}
class Generic<T extends Comparable<T>> extends Plain implements Sealed {}
class Application = Plain with MixinClass;
class Declaring(final int x, final int y);
class const Constant(final int x);
abstract final class const ConstantGeneric<T>(final T value) {}
mixin class const ConstantMixin(int x);
class Bodyless;
''';

      expect(_declarations(source), [
        for (final name in [
          'Plain',
          'Abstract',
          'AbstractInterface',
          'AbstractBaseMixin',
          'Base',
          'Final',
          'Interface',
          'MixinClass',
          'Sealed',
          'Generic',
          'Application',
          'Declaring',
          'Constant',
          'ConstantGeneric',
          'ConstantMixin',
          'Bodyless',
        ])
          (name: name, kind: DeclarationKind.classDeclaration),
      ]);
    });

    test('a mixin', () {
      const source = '''
mixin Focusable on Object {}
base mixin Sealing<T> implements Comparable<T> {}
mixin Marker;
base mixin MarkerOn on Object;
''';

      expect(_declarations(source), [
        (name: 'Focusable', kind: DeclarationKind.mixinDeclaration),
        (name: 'Sealing', kind: DeclarationKind.mixinDeclaration),
        (name: 'Marker', kind: DeclarationKind.mixinDeclaration),
        (name: 'MarkerOn', kind: DeclarationKind.mixinDeclaration),
      ]);
    });

    test('an enum', () {
      const source = '''
enum Size { small, large }
enum Rich<T> implements Comparable<Rich<T>> {
  one(1);

  const Rich(this.value);
  final int value;
}
enum const Declared(final int value) { one(1) }
enum Empty;
''';

      expect(_declarations(source), [
        (name: 'Size', kind: DeclarationKind.enumDeclaration),
        (name: 'Rich', kind: DeclarationKind.enumDeclaration),
        (name: 'Declared', kind: DeclarationKind.enumDeclaration),
        (name: 'Empty', kind: DeclarationKind.enumDeclaration),
      ]);
    });

    test('a named extension', () {
      const source = '''
extension StringX on String {}
extension ListX<T> on List<T> {}
extension type on int {}
''';

      expect(_declarations(source), [
        (name: 'StringX', kind: DeclarationKind.extensionDeclaration),
        (name: 'ListX', kind: DeclarationKind.extensionDeclaration),
        (name: 'type', kind: DeclarationKind.extensionDeclaration),
      ]);
    });

    test('an extension type', () {
      const source = '''
extension type Id(int value) {}
extension type const Token._(String value) implements String {}
extension type Box<T>(T value) {}
''';

      expect(_declarations(source), [
        (name: 'Id', kind: DeclarationKind.extensionType),
        (name: 'Token', kind: DeclarationKind.extensionType),
        (name: 'Box', kind: DeclarationKind.extensionType),
      ]);
    });

    test('a typedef in either syntax', () {
      const source = '''
typedef Callback = void Function(int value);
typedef Mapper<T> = T Function(T value);
typedef Pair = ({int first, int second});
typedef void OldCallback(int value);
typedef T OldMapper<T>(T value);
typedef Untyped(int value);
''';

      expect(_declarations(source), [
        for (final name in [
          'Callback',
          'Mapper',
          'Pair',
          'OldCallback',
          'OldMapper',
          'Untyped',
        ])
          (name: name, kind: DeclarationKind.typeAlias),
      ]);
    });

    test('a function, whatever its return type and body', () {
      const source = '''
void block() {}
int arrow() => 1;
Future<void> later() async {}
Stream<int> stream() async* {}
Iterable<int> lazy() sync* {}
T generic<T extends num>(T value) => value;
Map<String, List<int>> nested() => {};
(int, int) record() => (1, 2);
void Function(int) callback() => (_) {};
ui.Image prefixed() => throw UnimplementedError();
external int outside();
untyped() {}
void braces({Map<String, int> values = const {}, int? other}) {}
int? nullable([int value = 1]) => value == 1 ? null : value;
''';

      expect(_declarations(source), [
        for (final name in [
          'block',
          'arrow',
          'later',
          'stream',
          'lazy',
          'generic',
          'nested',
          'record',
          'callback',
          'prefixed',
          'outside',
          'untyped',
          'braces',
          'nullable',
        ])
          (name: name, kind: DeclarationKind.function),
      ]);
    });

    test('a getter and a setter', () {
      const source = '''
int get arrow => 1;
int get block {
  return 1;
}
Future<int> get later async => 1;
(int, int) get record => (1, 2);
external int get outside;
get untyped => 1;
int get async => 1;
set value(int value) {}
void set typed(int value) => _value = value;
''';

      expect(_declarations(source), [
        (name: 'arrow', kind: DeclarationKind.getter),
        (name: 'block', kind: DeclarationKind.getter),
        (name: 'later', kind: DeclarationKind.getter),
        (name: 'record', kind: DeclarationKind.getter),
        (name: 'outside', kind: DeclarationKind.getter),
        (name: 'untyped', kind: DeclarationKind.getter),
        (name: 'async', kind: DeclarationKind.getter),
        (name: 'value', kind: DeclarationKind.setter),
        (name: 'typed', kind: DeclarationKind.setter),
      ]);
    });

    test('a variable and a constant', () {
      const source = '''
const kLimit = 1;
const int kTyped = 1;
final computed = 2;
var mutable = 3;
int typed = 4;
late final String lazy;
external int outside;
final Map<String, List<int>> generic = {};
final void Function(int)? callback = null;
(int, int) record = (1, 2);
final closure = () {
  return 1;
};
final base = 1;
var mixin = 2;
var sealed = 3;
int interface = 4, on = 5, type = 6;
''';

      expect(_declarations(source), [
        for (final name in [
          'kLimit',
          'kTyped',
          'computed',
          'mutable',
          'typed',
          'lazy',
          'outside',
          'generic',
          'callback',
          'record',
          'closure',
          'base',
          'mixin',
          'sealed',
          'interface',
          'on',
          'type',
        ])
          (name: name, kind: DeclarationKind.variable),
      ]);
    });

    // One declaration, several names. Reading only the first would drop the
    // rest from the snapshot.
    test('every variable of a declaration that declares several', () {
      const source = '''
int a = 1, b = 2;
Map<String, int> c, d;
final e = <String, int>{}, f = 1 < 2, g = [1, 2];
''';

      expect(_names(source), ['a', 'b', 'c', 'd', 'e', 'f', 'g']);
    });

    test('a declaration behind annotations', () {
      const source = '''
@immutable
class Annotated {}

@Deprecated('Use other.')
@pragma('vm:prefer-inline')
void function() {}

@prefix.Marker<int>.named(1, [2]) const kValue = 1;

@marker (int, int) record() => (1, 2);
''';

      expect(_names(source), ['Annotated', 'function', 'kValue', 'record']);
    });

    test('a private declaration, kept out of the public names', () {
      const source = '''
class _Hidden {}
const _kHidden = 1;
void _hidden() {}
class Shown {}
''';
      final unit = parseUnit(source);

      expect(unit.declarations, hasLength(4));
      expect(unit.publicNames, {'Shown'});
    });
  });

  group('parseUnit skips what declares no top-level name', () {
    test('comments', () {
      const source = '''
// class LineComment {}
/// class DocComment {}
/* class BlockComment {} */
/* outer /* class Nested {} */ class StillComment {} */
class Real {} // class Trailing {}
''';

      expect(_names(source), ['Real']);
    });

    // The failure this guards: documentation examples live in string
    // literals, and a code sample that starts a line with `class` is not a
    // declaration.
    test('string literals', () {
      const source = r"""
const single = 'class Single {}';
const double = "class Double {}";
const raw = r'class Raw {} \';
const multi = '''
class Multi {}
void function() {}
''';
const rawMulti = r'''
class RawMulti {}
''';
const escaped = 'it\'s class Escaped {}';
final interpolated = '${map['class Key {}']} and ${{'a': 1}.length} }';
final nested = '${'${'class Deep {}'}'}';
class Real {}
""";

      expect(_names(source), [
        'single',
        'double',
        'raw',
        'multi',
        'rawMulti',
        'escaped',
        'interpolated',
        'nested',
        'Real',
      ]);
    });

    test('an unnamed extension', () {
      const source = '''
extension on String {}
extension<T> on List<T> {}
''';

      expect(_declarations(source), isEmpty);
    });

    // Column 0 is not what makes a declaration top level. Unformatted members
    // and local declarations sit inside a body.
    test('members and local declarations, wherever they start', () {
      const source = '''
class Owner {
const Owner();
static const kMember = 1;
void method() {}
int get getter => 1;
}

void function() {
class Local {}
final local = 1;
void inner() {}
}

enum Choice {
first;

void method() {}
}
''';

      expect(_names(source), ['Owner', 'function', 'Choice']);
    });

    test('directives', () {
      const source = '''
#!/usr/bin/env dart
library;

import 'dart:io';
import 'a.dart' as a show A hide B;
import 'b.dart' deferred as b;
import 'c.dart' if (dart.library.io) 'c_io.dart';
export 'd.dart';
part 'e.dart';
''';
      final unit = parseUnit(source);

      expect(unit.declarations, isEmpty);
      expect(unit.exports.single.uri, 'd.dart');
      expect(unit.parts, ['e.dart']);
      expect(unit.isPart, isFalse);
      expect(parseUnit("part of 'owner.dart';\nclass A {}").isPart, isTrue);
      expect(parseUnit('library legacy.name;').declarations, isEmpty);
    });
  });

  // A top-level construct the scanner cannot read is a name it may be
  // dropping. It has to stop there, not carry on with a shorter list.
  group('parseUnit fails instead of guessing', () {
    test('on a declaration keyword it does not know', () {
      for (final source in [
        'macro class Future {}',
        'augment class Future {}',
      ]) {
        expect(
          () => parseUnit(source),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'Unrecognised top-level declaration',
            ),
          ),
          reason: source,
        );
      }
    });

    test('on source that is not lexically complete', () {
      for (final source in [
        "const a = 'unterminated;\nclass A {}",
        'const a = 1; /* unterminated',
        'void f() { if (true) { }',
        'class A {} }',
        '@lonely',
        'const a = 1',
        r"const a = '${unterminated';",
      ]) {
        expect(
          () => parseUnit(source),
          throwsFormatException,
          reason: source,
        );
      }
    });

    test('with the file and line of the construct', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', "export 'src/a.dart';\n")
        ..write(
          'packages/demo/lib/src/a.dart',
          'class A {}\n\nmacro class Future {}\n',
        );

      expect(
        fixture.surfaces,
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'packages/demo/lib/src/a.dart:3: '
                'Unrecognised top-level declaration',
          ),
        ),
      );
    });
  });

  group('parseUnit reads export directives', () {
    test('with show and hide, on one line or several', () {
      const source = '''
export 'a.dart';
export 'b.dart' show B1, B2;
export 'c.dart'
    hide
        C1,
        C2;
export 'd.dart' show D1, D2 hide D2;
@Deprecated('Gone soon.')
export 'e.dart' show E1;
''';
      final exports = parseUnit(source).exports;

      expect(
        [for (final export in exports) export.uri],
        [
          'a.dart',
          'b.dart',
          'c.dart',
          'd.dart',
          'e.dart',
        ],
      );
      expect(exports[0].combinators, isEmpty);
      expect(exports[1].combinators.single.isShow, isTrue);
      expect(exports[1].combinators.single.names, {'B1', 'B2'});
      expect(exports[2].combinators.single.isShow, isFalse);
      expect(exports[2].combinators.single.names, {'C1', 'C2'});
      expect([for (final c in exports[3].combinators) c.isShow], [true, false]);
      expect(exports[3].combinators.first.names, {'D1', 'D2'});
      expect(exports[3].combinators.last.names, {'D2'});
      expect(exports[4].combinators.single.names, {'E1'});
    });

    test('with conditional alternatives', () {
      const source = '''
export 'stub.dart'
    if (dart.library.io) 'io.dart'
    if (dart.library.js_interop  ==  'true') 'web.dart'
    show A;
''';
      final export = parseUnit(source).exports.single;

      expect(export.uri, 'stub.dart');
      expect(export.configurations, {
        'dart.library.io': 'io.dart',
        "dart.library.js_interop == 'true'": 'web.dart',
      });
      expect(export.combinators.single.names, {'A'});
    });
  });

  group('NameFilter composes show and hide in order', () {
    NameFilter filter(List<ExportCombinator> combinators) =>
        NameFilter.of(combinators);

    test('one clause', () {
      expect(filter(const []).allows('A'), isTrue);
      expect(
        filter(const [
          ExportCombinator.show({'A'}),
        ]).allows('A'),
        isTrue,
      );
      expect(
        filter(const [
          ExportCombinator.show({'A'}),
        ]).allows('B'),
        isFalse,
      );
      expect(
        filter(const [
          ExportCombinator.hide({'A'}),
        ]).allows('A'),
        isFalse,
      );
      expect(
        filter(const [
          ExportCombinator.hide({'A'}),
        ]).allows('B'),
        isTrue,
      );
    });

    test('an inner filter seen through an outer one', () {
      final showAb = filter(const [
        ExportCombinator.show({'A', 'B'}),
      ]);
      final hideA = filter(const [
        ExportCombinator.hide({'A'}),
      ]);
      final showBc = filter(const [
        ExportCombinator.show({'B', 'C'}),
      ]);

      expect(showAb.then(showBc).shown, {'B'});
      expect(showAb.then(hideA).shown, {'B'});
      expect(hideA.then(showAb).shown, {'B'});
      expect(hideA.then(hideA).hidden, {'A'});
      expect(
        hideA
            .then(
              filter(const [
                ExportCombinator.hide({'B'}),
              ]),
            )
            .hidden,
        {'A', 'B'},
      );
      expect(showAb.then(filter(const [])).shown, {'A', 'B'});
      expect(
        showAb
            .then(
              filter(const [
                ExportCombinator.show({'C'}),
              ]),
            )
            .allowsNothing,
        isTrue,
      );
    });
  });

  group('collectSurfaces follows the export graph', () {
    test('through nested exports, with every filter on the way', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', '''
export 'src/a.dart';
export 'src/b.dart' show B1, Inner1;
export 'src/c.dart' hide C2;
''')
        ..write('packages/demo/lib/src/a.dart', '''
class A1 {}
class _Private {}
''')
        ..write('packages/demo/lib/src/b.dart', '''
export 'inner.dart' hide Inner2;

class B1 {}
class B2 {}
''')
        ..write('packages/demo/lib/src/inner.dart', '''
class Inner1 {}
class Inner2 {}
class Inner3 {}
''')
        ..write('packages/demo/lib/src/c.dart', '''
class C1 {}
class C2 {}
''');

      final surface = fixture.surface();

      expect(surface.uri, 'package:demo/demo.dart');
      expect(surface.snapshotPath, 'tool/test/public_api/demo/demo.txt');
      expect(surface.names, ['A1', 'B1', 'C1', 'Inner1']);
      expect(surface.reexports, isEmpty);
    });

    // A part belongs to its library, so what it declares is exported with
    // the library. Reading only the file an export names would miss it.
    test('into part files', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', "export 'src/owner.dart';\n")
        ..write('packages/demo/lib/src/owner.dart', '''
part 'owner_part.dart';

class Owner {}
''')
        ..write('packages/demo/lib/src/owner_part.dart', '''
part of 'owner.dart';

class InPart {}
''');

      expect(fixture.surface().names, ['InPart', 'Owner']);
    });

    test('through a package: URI of the same package', () {
      final fixture = _Fixture()
        ..write(
          'packages/demo/lib/demo.dart',
          "export 'package:demo/src/a.dart';\n",
        )
        ..write('packages/demo/lib/src/a.dart', 'class A {}\n');

      final surface = fixture.surface();

      expect(surface.names, ['A']);
      expect(surface.reexports, isEmpty);
    });

    // What another package declares is that package's surface. Here it is
    // one line for each fact about the re-export, so a name added to a
    // `show` list is a one-line diff.
    test('and records another package as a directive, not as names', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', '''
export 'dart:math' show Random;
export 'package:whole/whole.dart';
export 'package:shown/shown.dart' show S2, S1;
export 'package:hidden/hidden.dart' hide H1, H2;
export 'src/nested.dart' hide N2;
''')
        ..write('packages/demo/lib/src/nested.dart', '''
export 'package:nested/nested.dart' show N1, N2;
export 'package:gone/gone.dart' show N2;
''');

      final surface = fixture.surface();

      expect(surface.names, isEmpty);
      expect(surface.reexports, [
        'dart:math show Random',
        'package:hidden/hidden.dart hide H1',
        'package:hidden/hidden.dart hide H2',
        'package:nested/nested.dart show N1',
        'package:shown/shown.dart show S1',
        'package:shown/shown.dart show S2',
        'package:whole/whole.dart',
      ]);
    });

    // A conditional export should expose the same names whichever file is
    // picked. Where it does not, the snapshot says under which condition a
    // name is there, instead of recording one platform as the truth.
    test('and marks what only one side of a condition exports', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', '''
export 'src/stub.dart' if (dart.library.io) 'src/io.dart';
''')
        ..write('packages/demo/lib/src/stub.dart', '''
class Shared {}
class StubOnly {}
''')
        ..write('packages/demo/lib/src/io.dart', '''
export 'dart:io' show File;

class Shared {}
class IoOnly {}
''');

      final surface = fixture.surface();

      expect(surface.names, [
        'IoOnly [only if dart.library.io]',
        'Shared',
        'StubOnly [not if dart.library.io]',
      ]);
      expect(surface.reexports, [
        'dart:io show File [only if dart.library.io]',
      ]);
    });

    test('for every library outside lib/src, and for no part', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', '''
part 'demo_part.dart';

class Demo {}
''')
        ..write('packages/demo/lib/demo_part.dart', '''
part of 'demo.dart';

class DemoPart {}
''')
        ..write('packages/demo/lib/extra/tools.dart', 'class Tool {}\n')
        ..write('packages/demo/lib/src/internal.dart', 'class Internal {}\n');

      final surfaces = fixture.surfaces();

      expect(
        [for (final surface in surfaces) surface.uri],
        [
          'package:demo/demo.dart',
          'package:demo/extra/tools.dart',
        ],
      );
      expect(surfaces.first.names, ['Demo', 'DemoPart']);
      expect(
        surfaces.last.snapshotPath,
        'tool/test/public_api/demo/extra/tools.txt',
      );
    });

    // The language allows no directive but `part of` in a part file. Were
    // an export allowed there, the walk would pass it by.
    test('and fails on an export directive in a part file', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', "part 'demo_part.dart';\n")
        ..write('packages/demo/lib/demo_part.dart', '''
part of 'demo.dart';

export 'src/a.dart';
''')
        ..write('packages/demo/lib/src/a.dart', 'class A {}\n');

      expect(
        fixture.surfaces,
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'packages/demo/lib/demo_part.dart: '
                'export directive in a part file',
          ),
        ),
      );
    });

    test('and fails on an export it cannot follow', () {
      final missing = _Fixture()
        ..write('packages/demo/lib/demo.dart', "export 'src/missing.dart';\n");
      expect(missing.surfaces, throwsFormatException);

      final cycle = _Fixture()
        ..write('packages/demo/lib/demo.dart', "export 'src/a.dart';\n")
        ..write('packages/demo/lib/src/a.dart', "export 'b.dart';\n")
        ..write('packages/demo/lib/src/b.dart', "export 'a.dart';\n");
      expect(
        cycle.surfaces,
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            startsWith('Export cycle: '),
          ),
        ),
      );
    });

    test('and says what declares each name, parts and conditions included', () {
      final fixture = _Fixture()
        ..write('packages/demo/lib/demo.dart', '''
export 'src/a.dart' show Shape, Doubling, Meters, level;
export 'src/stub.dart' if (dart.library.io) 'src/io.dart';

part 'piece.dart';
''')
        ..write('packages/demo/lib/piece.dart', '''
part of 'demo.dart';

typedef InPart = void Function();
''')
        ..write('packages/demo/lib/src/a.dart', '''
class Shape {}
class NotShown {}
extension Doubling on int {}
extension type Meters(int value) {}
int get level => 0;
set level(int value) {}
''')
        ..write('packages/demo/lib/src/stub.dart', 'void open() {}\n')
        ..write('packages/demo/lib/src/io.dart', '''
void open() {}
const int kHandles = 3;
''');

      final surface = fixture.surface();

      // A name under an export condition is keyed without the condition.
      expect(surface.names, contains('kHandles [only if dart.library.io]'));
      expect(surface.kinds, {
        'Shape': {DeclarationKind.classDeclaration},
        'Doubling': {DeclarationKind.extensionDeclaration},
        'Meters': {DeclarationKind.extensionType},
        'level': {DeclarationKind.getter, DeclarationKind.setter},
        'InPart': {DeclarationKind.typeAlias},
        'open': {DeclarationKind.function},
        'kHandles': {DeclarationKind.variable},
      });
    });
  });

  group('snapshots', () {
    _Fixture fixtureWith(String library) => _Fixture()
      ..write('packages/demo/lib/demo.dart', library)
      ..write('packages/demo/lib/src/a.dart', 'class A {}\nclass B {}\n');

    test('a written snapshot matches, and is sorted without duplicates', () {
      final fixture = fixtureWith('''
export 'package:other/other.dart' show Z, Y;
export 'src/a.dart';
export 'src/a.dart' show A;
''');
      final surface = fixture.surface();

      expect(writeSnapshots([surface], root: fixture.root.path), [
        'tool/test/public_api/demo/demo.txt',
      ]);
      expect(describeDrift(surface, root: fixture.root.path), isNull);
      expect(writeSnapshots([surface], root: fixture.root.path), isEmpty);

      final written = File(
        '${fixture.root.path}/${surface.snapshotPath}',
      ).readAsStringSync();
      expect(
        written.split('\n').where((l) => l.isNotEmpty && !l.startsWith('#')),
        [
          'A',
          'B',
          'package:other/other.dart show Y',
          'package:other/other.dart show Z',
        ],
      );
      expect(parseSnapshot(written), surface.entries);
    });

    test('drift lists what was added and removed, and how to update', () {
      final fixture = fixtureWith("export 'src/a.dart';\n");
      writeSnapshots([fixture.surface()], root: fixture.root.path);
      fixture.write(
        'packages/demo/lib/src/a.dart',
        'class A {}\nclass Added {}\nconst kAdded = 1;\n',
      );

      final drift = describeDrift(fixture.surface(), root: fixture.root.path);

      expect(drift, contains('The public API of package:demo/demo.dart'));
      expect(drift, contains('Now exported, not in the snapshot (2):'));
      expect(drift, contains('     + Added\n     + kAdded\n'));
      expect(drift, contains('In the snapshot, no longer exported (1):'));
      expect(drift, contains('     - B\n'));
      expect(drift, contains(kUpdateCommand));
      expect(drift, contains(kGuidePath));
    });

    test('a snapshot edited by hand into another order is drift', () {
      final fixture = fixtureWith("export 'src/a.dart';\n");
      final surface = fixture.surface();
      writeSnapshots([surface], root: fixture.root.path);
      File(
        '${fixture.root.path}/${surface.snapshotPath}',
      ).writeAsStringSync('B\nA\n');

      expect(
        describeDrift(surface, root: fixture.root.path),
        allOf(contains('not in the generated form'), contains(kUpdateCommand)),
      );
    });

    // Git may check a text file out with CRLF line endings. It is the same
    // snapshot.
    test('a snapshot checked out with CRLF line endings is current', () {
      final fixture = fixtureWith("export 'src/a.dart';\n");
      final surface = fixture.surface();
      writeSnapshots([surface], root: fixture.root.path);
      final path = '${fixture.root.path}/${surface.snapshotPath}';
      File(path).writeAsStringSync(
        File(path).readAsStringSync().replaceAll('\n', '\r\n'),
      );

      expect(File(path).readAsStringSync(), contains('\r\n'));
      expect(describeDrift(surface, root: fixture.root.path), isNull);
      expect(writeSnapshots([surface], root: fixture.root.path), isEmpty);
    });

    test('a public library without a snapshot is drift', () {
      final fixture = fixtureWith("export 'src/a.dart';\n");

      expect(
        describeDrift(fixture.surface(), root: fixture.root.path),
        allOf(contains('has no snapshot'), contains(kUpdateCommand)),
      );
    });

    test('a snapshot without a public library is reported and removed', () {
      final fixture = fixtureWith("export 'src/a.dart';\n")
        ..write('tool/test/public_api/demo/gone.txt', 'Old\n');
      final surfaces = fixture.surfaces();

      expect(
        describeStraySnapshots(surfaces, root: fixture.root.path).single,
        contains('tool/test/public_api/demo/gone.txt belongs to no public'),
      );
      expect(
        writeSnapshots(surfaces, root: fixture.root.path),
        containsAll(['tool/test/public_api/demo/gone.txt']),
      );
      expect(
        describeStraySnapshots(surfaces, root: fixture.root.path),
        isEmpty,
      );
    });

    // Updating deletes the snapshot files that belong to no library. It
    // must not reach through a link into another directory to do so.
    test(
      'a link inside the snapshot directory is not followed',
      () {
        final fixture = fixtureWith("export 'src/a.dart';\n")
          ..write('elsewhere/notes.txt', 'keep\n')
          ..write('tool/test/public_api/demo/demo.txt', '');
        Link(
          '${fixture.root.path}/tool/test/public_api/link',
        ).createSync('${fixture.root.path}/elsewhere');
        final surfaces = fixture.surfaces();

        expect(
          describeStraySnapshots(surfaces, root: fixture.root.path),
          isEmpty,
        );
        writeSnapshots(surfaces, root: fixture.root.path);
        expect(
          File('${fixture.root.path}/elsewhere/notes.txt').existsSync(),
          isTrue,
        );
      },
      testOn: '!windows',
    );
  });

  group('the command line', () {
    ({int code, String out, String err}) run(
      _Fixture fixture,
      List<String> args,
    ) {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = runPublicApi(
        args,
        out: out,
        err: err,
        root: fixture.root.path,
        packageDirectories: const ['packages/demo'],
      );

      return (code: code, out: out.toString(), err: err.toString());
    }

    _Fixture fixture() => _Fixture()
      ..write('packages/demo/lib/demo.dart', "export 'src/a.dart';\n")
      ..write('packages/demo/lib/src/a.dart', 'class A {}\n');

    test('writes with --update, and --check then passes', () {
      final demo = fixture();

      final update = run(demo, ['--update']);
      expect(update.code, 0);
      expect(update.out, contains('tool/test/public_api/demo/demo.txt'));

      final check = run(demo, ['--check']);
      expect(check.code, 0);
      expect(check.out, contains('1 libraries match their snapshots'));
      expect(check.err, isEmpty);
    });

    test('--check exits 1 with the drift, and writes nothing', () {
      final demo = fixture();
      run(demo, ['--update']);
      demo.write('packages/demo/lib/src/a.dart', 'class A {}\nclass B {}\n');
      final snapshot = File(
        '${demo.root.path}/tool/test/public_api/demo/demo.txt',
      );
      final before = snapshot.readAsStringSync();

      final check = run(demo, ['--check']);

      expect(check.code, 1);
      expect(check.err, contains('     + B\n'));
      expect(snapshot.readAsStringSync(), before);
    });

    test('prints a summary without arguments, and writes nothing', () {
      final demo = fixture();

      final summary = run(demo, []);

      expect(summary.code, 0);
      expect(summary.out, contains('package:demo/demo.dart: 1 names'));
      expect(
        Directory('${demo.root.path}/tool/test/public_api').existsSync(),
        isFalse,
      );
    });

    // A mistyped flag used to fall through to the summary and exit 0, which
    // a script reads as a passed check.
    test('refuses arguments it does not know', () {
      final demo = fixture();

      for (final args in [
        ['--chekc'],
        ['check'],
        ['--check', '--update'],
      ]) {
        final result = run(demo, args);

        expect(result.code, 64, reason: '$args');
        expect(result.err, contains('Usage: '), reason: '$args');
        expect(result.out, isEmpty, reason: '$args');
      }
    });

    test('exits 2 with the file and line when it cannot read the tree', () {
      final demo = fixture()
        ..write('packages/demo/lib/src/a.dart', 'macro class A {}\n');

      final check = run(demo, ['--check']);

      expect(check.code, 2);
      expect(
        check.err,
        contains(
          'packages/demo/lib/src/a.dart:1: '
          'Unrecognised top-level declaration',
        ),
      );
    });
  });

  // The drift message and the header of every snapshot send the reader to
  // the guide. A page that moved would leave them pointing nowhere.
  group('the contributor guide', () {
    test('is where the messages point, and names the update command', () {
      final guide = File(kGuidePath);

      expect(guide.existsSync(), isTrue, reason: kGuidePath);
      expect(guide.readAsStringSync(), contains(kUpdateCommand));
    });
  });

  group('the published packages', () {
    // The list of packages is written down in the tool. This ties it to the
    // pubspecs, so a package that becomes publishable is pinned from then on.
    test('are exactly the workspace packages that pub.dev receives', () {
      final workspace =
          (loadYaml(File('pubspec.yaml').readAsStringSync())
                  as YamlMap)['workspace']
              as YamlList;
      final publishable = [
        for (final member in workspace.cast<String>())
          if ((loadYaml(File('$member/pubspec.yaml').readAsStringSync())
                  as YamlMap)['publish_to'] !=
              'none')
            member,
      ]..sort();

      expect(kPublishedPackageDirectories, publishable);
    });

    test('export exactly what their snapshots list', () {
      final surfaces = collectSurfaces();
      final problems = [
        for (final surface in surfaces) ?describeDrift(surface),
        ...describeStraySnapshots(surfaces),
      ];

      expect(surfaces, isNotEmpty);
      if (problems.isNotEmpty) fail(problems.join('\n\n'));
    });
  });
}
