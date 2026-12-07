// The exported-consumers guard keeps a baseline of public names a published
// package exports and nothing in the monorepo uses. The groups before the
// last pin the two things it rests on: which names it takes for exported, and
// what it takes for a use. The last group runs it on this repository, which
// is what makes it part of CI.
//
// Runs from the repo root (`melos run test:tool`), like the tool itself.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

import '../check_exported_consumers.dart';

/// A throwaway repository holding one published package, `demo`.
final class _Fixture {
  _Fixture() : root = Directory.systemTemp.createTempSync('consumers_test_') {
    addTearDown(() => root.deleteSync(recursive: true));
    write('packages/demo/pubspec.yaml', 'name: demo\nversion: 1.0.0\n');
  }

  final Directory root;

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  /// The barrel of the package.
  void barrel(String content) => write('packages/demo/lib/demo.dart', content);

  /// A file under `lib/src/`.
  void source(String name, String content) =>
      write('packages/demo/lib/src/$name', content);

  List<String> unconsumed() => unconsumedExports(
    root: root.path,
    packageDirectories: const ['packages/demo'],
  );

  ({int code, String out, String err}) run(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = runExportedConsumers(
      args,
      root: root.path,
      packageDirectories: const ['packages/demo'],
      out: out,
      err: err,
    );

    return (code: code, out: out.toString(), err: err.toString());
  }

  String get baseline =>
      File('${root.path}/$kExportedConsumersBaselinePath').readAsStringSync();
}

void main() {
  group('which names are exported', () {
    test('an export directive that runs over several lines', () {
      final fixture = _Fixture()
        ..barrel('''
export 'src/a.dart'
    show
        Used,
        Unused;
''')
        ..source('a.dart', '''
class Used {}
class Unused {}
class NotShown {}
''')
        ..source('b.dart', 'final used = Used();\n');

      expect(fixture.unconsumed(), ['demo::Unused']);
    });

    test('an export nested inside lib/src', () {
      final fixture = _Fixture()
        ..barrel("export 'src/group.dart';\n")
        ..source('group.dart', '''
export 'inner.dart' show Nested;

class Group {}
''')
        ..source('inner.dart', '''
class Nested {}
class Inner {}
''');

      // `Inner` is not shown, so it is not public. The `show Nested` of the
      // nested directive names `Nested` and is not a use of it.
      expect(fixture.unconsumed(), ['demo::Group', 'demo::Nested']);
    });

    test('a declaration in a part file', () {
      final fixture = _Fixture()
        ..barrel("export 'src/whole.dart';\n")
        ..source('whole.dart', '''
part 'piece.dart';

class Whole {}
''')
        ..source('piece.dart', '''
part of 'whole.dart';

class InPart {}
''');

      expect(fixture.unconsumed(), ['demo::InPart', 'demo::Whole']);
    });

    test('a hidden name is not exported', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart' hide Hidden;\n")
        ..source('a.dart', '''
class Hidden {}
class Kept {}
''');

      expect(fixture.unconsumed(), ['demo::Kept']);
    });

    test('every public library of the package counts, not one barrel', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..write('packages/demo/lib/extra.dart', "export 'src/b.dart';\n")
        ..source('a.dart', 'class FromBarrel {}\n')
        ..source('b.dart', 'class FromExtra {}\n');

      expect(fixture.unconsumed(), ['demo::FromBarrel', 'demo::FromExtra']);
    });

    test('a file no public library exports is not public', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', 'class Exported {}\n')
        ..source('internal.dart', 'class Internal {}\n');

      expect(fixture.unconsumed(), ['demo::Exported']);
    });

    test('a library of another package is not the surface of this one', () {
      final fixture = _Fixture()
        ..barrel('''
export 'package:other/other.dart' show Other;
export 'src/a.dart';
''')
        ..source('a.dart', 'class Own {}\n');

      expect(fixture.unconsumed(), ['demo::Own']);
    });

    test('a named extension is left out, an extension type is kept', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', '''
extension Doubling on int {
  int get doubled => this * 2;
}

extension type Meters(int value) {}
''');

      expect(fixture.unconsumed(), ['demo::Meters']);
    });

    test('functions, getters, variables and type aliases are names too', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', '''
typedef Callback = void Function();
const int kCount = 3;
int get current => 0;
int resolveCount(int value) => value;
enum Mode { on, off }
mixin Mixed {}
''');

      expect(fixture.unconsumed(), [
        'demo::Callback',
        'demo::Mixed',
        'demo::Mode',
        'demo::current',
        'demo::kCount',
        'demo::resolveCount',
      ]);
    });
  });

  group('what counts as a use', () {
    /// The names of `a.dart` that stay unconsumed with [consumer] as the only
    /// other file. `a.dart` declares a class, a function and a constant.
    List<String> unconsumedWith(String consumer, {String path = 'b.dart'}) {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', '''
class Shape {
  const Shape();
  const Shape.named();
  factory Shape.made() => const Shape();
}

Shape resolveShape(int value) => const Shape();

const int kShapes = 3;
''')
        ..source(path, consumer);

      return fixture.unconsumed();
    }

    test('nothing uses a name that is only declared', () {
      // The constructors of `Shape` and the `const Shape()` that
      // `resolveShape` returns are in the file that declares it. The first
      // are declarations. The last is a use.
      expect(unconsumedWith('// empty\n'), [
        'demo::kShapes',
        'demo::resolveShape',
      ]);
    });

    test('a call behind return is a use', () {
      expect(
        unconsumedWith('''
int count() {
  return resolveShape(kShapes).hashCode;
}
'''),
        isEmpty,
      );
    });

    test('a call that opens a line is a use', () {
      expect(
        unconsumedWith('''
final shapes = [
  resolveShape(1),
  Shape(),
  kShapes,
];
'''),
        isEmpty,
      );
    });

    test('a pattern that opens a line in another file is a use', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', '''
sealed class Fold {}

final class Rotation extends Fold {
  Rotation._(this.radians);

  final double radians;
}
''')
        ..source('b.dart', r'''
String describe(Object fold) => switch (fold) {
  Rotation(:final radians) => '$radians',
  _ => '',
};
''');

      // `Fold` is used by `extends Fold`, and `Rotation` only by the pattern.
      expect(fixture.unconsumed(), isEmpty);
    });

    test('a constructor in the declaring file is not a use', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', '''
class Lonely {
  const Lonely();
  const Lonely.named();
  factory Lonely.made() => throw UnimplementedError();
}
''');

      expect(fixture.unconsumed(), ['demo::Lonely']);
    });

    test('a type declared in a source sample is not a use', () {
      List<String> unconsumedBeside(String consumer) {
        final fixture = _Fixture()
          ..barrel("export 'src/a.dart';\n")
          ..source('a.dart', 'class Lonely {}\nenum Alone { one }\n')
          ..source('b.dart', consumer);

        return fixture.unconsumed();
      }

      expect(
        unconsumedBeside("""
const sample = '''
    class Lonely {}
    enum Alone { one }
''';
"""),
        ['demo::Alone', 'demo::Lonely'],
      );
      // The control: the same names, indented as far, and used.
      expect(
        unconsumedBeside('''
final uses = [
    Lonely(),
    Alone.one,
];
'''),
        isEmpty,
      );
    });

    test('a comment counts as a use, on the safe side', () {
      expect(unconsumedWith('// See resolveShape and kShapes.\n'), isEmpty);
    });

    test('an export directive is not a use, over any number of lines', () {
      expect(
        unconsumedWith('''
export 'a.dart'
    show
        kShapes,
        resolveShape;
'''),
        ['demo::kShapes', 'demo::resolveShape'],
      );
    });

    test('the line after an export directive is still read', () {
      expect(
        unconsumedWith('''
export 'a.dart'
    show kShapes;
const count = kShapes + resolveShape(1).hashCode;
'''),
        isEmpty,
      );
    });

    test('a public library is not a consumer', () {
      final fixture = _Fixture()
        ..barrel('''
// Shape is the entry point.
export 'src/a.dart';
''')
        ..source('a.dart', 'class Shape {}\n');

      expect(fixture.unconsumed(), ['demo::Shape']);
    });

    test('a consumer outside the package counts', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', 'class Shape {}\nclass Unused {}\n')
        ..write('docs_core/lib/page.dart', 'final shape = Shape();\n');

      expect(fixture.unconsumed(), ['demo::Unused']);
    });

    test('a build output is not a consumer', () {
      final fixture = _Fixture()
        ..barrel("export 'src/a.dart';\n")
        ..source('a.dart', 'class Shape {}\n')
        ..write('app/build/out.dart', 'final shape = Shape();\n')
        ..write('app/.dart_tool/out.dart', 'final shape = Shape();\n');

      expect(fixture.unconsumed(), ['demo::Shape']);
    });
  });

  group('the command line', () {
    _Fixture fixtureWithOneUnconsumed() => _Fixture()
      ..barrel("export 'src/a.dart';\n")
      ..source('a.dart', 'class Dead {}\nclass Alive {}\n')
      ..source('b.dart', 'final alive = Alive();\n');

    test('without an argument lists the set', () {
      final result = fixtureWithOneUnconsumed().run([]);

      expect(result.code, 0);
      expect(result.out, contains('Exported-but-0-consumer symbols: 1'));
      expect(result.out, contains('demo::Dead'));
    });

    test('--ci fails on a name the baseline does not hold, and names it', () {
      final result = fixtureWithOneUnconsumed().run(['--ci']);

      expect(result.code, 1);
      expect(result.err, contains('1 net-new'));
      expect(result.err, contains('demo::Dead'));
      expect(result.err, contains(kExportedConsumersUpdateCommand));
    });

    test('--update writes the baseline, and --ci then passes', () {
      final fixture = fixtureWithOneUnconsumed()..write('tool/.keep', '');

      expect(fixture.run(['--update']).code, 0);
      expect(fixture.baseline, 'demo::Dead\n');

      final result = fixture.run(['--ci']);
      expect(result.code, 0);
      expect(result.out, contains('1 (baseline 1, no net-new)'));
    });

    test('--ci passes and says so when a baseline entry is consumed now', () {
      final fixture = fixtureWithOneUnconsumed()
        ..write(kExportedConsumersBaselinePath, 'demo::Dead\ndemo::Gone\n');

      final result = fixture.run(['--ci']);
      expect(result.code, 0);
      expect(result.out, contains('1 baseline entry is now consumed/removed'));
    });

    test('an unknown argument is not read as the listing', () {
      final fixture = fixtureWithOneUnconsumed();

      expect(fixture.run(['--check']).code, 64);
      expect(fixture.run(['--ci', '--update']).code, 64);
      expect(fixture.run(['--c1']).err, contains('Usage:'));
    });

    test('a package that cannot be read is an error, not an empty set', () {
      final fixture = _Fixture()..barrel("export 'src/missing.dart';\n");

      final result = fixture.run(['--ci']);
      expect(result.code, 2);
      expect(result.err, contains('missing.dart'));
    });
  });

  group('this repository', () {
    test('exports nothing unconsumed that the baseline does not hold', () {
      final out = StringBuffer();
      final err = StringBuffer();

      final code = runExportedConsumers(['--ci'], out: out, err: err);

      expect(code, 0, reason: '$err');
    });

    test('the baseline is sorted and names each entry once', () {
      final lines = File(kExportedConsumersBaselinePath).readAsLinesSync();

      expect(lines, isNotEmpty);
      expect(lines, [...lines.toSet()]..sort());
      for (final line in lines) {
        expect(line, matches(r'^coui_(core|flutter|web)::\w+$'));
      }
    });
  });
}
