// The Release workflow runs `tool/align_sibling_constraints.dart` on the
// release branch, so that a release which takes `coui_core` to the next 0.x
// minor also raises `coui_core: ^…` in the packages that depend on it. These
// tests pin how it reads a caret constraint (as pub does), which lines of a
// pubspec it changes, and that it still runs when the workspace does not
// resolve.
//
// Runs from the repo root (`melos run test:tool`), like the tool itself.
@TestOn('vm')
library;

import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';

import '../align_sibling_constraints.dart';

const _kVersions = {'coui_core': '0.201.0', 'coui_web': '0.202.0'};

// What a release left on its branch: it took `coui_core` to 0.201.0, and
// `coui_web` still asks for 0.200.
const _kReleasedWeb = '''
name: coui_web
description: "CoUI components for Jaspr."
version: 0.202.0

# Add regular dependencies here.
dependencies:
  coui_core: ^0.200.0
  jaspr: ">=0.23.5 <0.25.0"
''';

void main() {
  group('allowsCaret', () {
    test('reads ^ as pub does', () {
      const minimums = [
        '0.0.3',
        '0.200.0',
        '0.200.3',
        '0.202.0-dev.1',
        '1.0.0-beta.2',
        '1.2.3',
      ];
      const versions = [
        '0.0.2',
        '0.0.3',
        '0.0.4',
        '0.1.0',
        '0.199.9',
        '0.200.0',
        '0.200.1',
        '0.201.0-0',
        '0.201.0-dev.1',
        '0.201.0',
        '0.202.0-dev.1',
        '0.202.0-dev.2',
        '0.202.0-dev.10',
        '0.202.0-alpha',
        '0.202.0',
        '0.202.0+1',
        '0.203.0-0',
        '1.0.0-beta.10',
        '1.0.0-beta',
        '1.0.0',
        '1.2.2',
        '1.2.3',
        '1.9.0',
        '2.0.0-dev',
        '2.0.0',
      ];
      for (final minimum in minimums) {
        final constraint = VersionConstraint.parse('^$minimum');
        for (final version in versions) {
          expect(
            allowsCaret(minimum: minimum, version: version),
            constraint.allows(Version.parse(version)),
            reason: '^$minimum and $version',
          );
        }
      }
    });
  });

  group('alignPubspec', () {
    test('raises a constraint that does not allow the version beside it', () {
      final alignment = alignPubspec(_kReleasedWeb, _kVersions);

      expect(
        alignment.text,
        _kReleasedWeb.replaceFirst(
          'coui_core: ^0.200.0',
          'coui_core: ^0.201.0',
        ),
      );
      expect(alignment.raised, [
        'coui_core ^0.200.0 → ^0.201.0 (coui_core 0.201.0)',
      ]);
      expect(alignment.problems, isEmpty);
    });

    test('keeps a constraint that allows the version, as after a patch', () {
      const pubspec = 'dependencies:\n  coui_core: ^0.201.0\n';

      final alignment = alignPubspec(pubspec, const {'coui_core': '0.201.3'});

      expect(alignment.text, pubspec);
      expect(alignment.raised, isEmpty);
    });

    test('keeps the quotes, the comment and the line ends of the line', () {
      const pubspec =
          "dependencies:\r\n  coui_core: '^0.200.0' # same release\r\n";

      expect(
        alignPubspec(pubspec, _kVersions).text,
        "dependencies:\r\n  coui_core: '^0.201.0' # same release\r\n",
      );
    });

    test('reads the entries of the three dependency sections only', () {
      const pubspec = '''
name: example
dependencies:
  coui_core:
    hosted: https://pub.dev
    version: ^0.200.0
dev_dependencies:
  coui_core: ^0.200.0
dependency_overrides:
  coui_web: ^0.201.0
melos:
  bootstrap:
    dependencies:
      coui_core: ^0.200.0
''';

      final alignment = alignPubspec(pubspec, _kVersions);

      expect(
        alignment.text,
        pubspec
            .replaceFirst(
              'dev_dependencies:\n  coui_core: ^0.200.0',
              'dev_dependencies:\n  coui_core: ^0.201.0',
            )
            .replaceFirst('coui_web: ^0.201.0', 'coui_web: ^0.202.0'),
      );
      expect(alignment.raised, hasLength(2));
    });

    test('leaves the other packages and the other forms of constraint', () {
      const pubspec = '''
dependencies:
  coui_lints: ^0.1.0
  collection: ^1.0.0
  coui_core: ">=0.200.0 <0.201.0"
  coui_web: any
''';

      final alignment = alignPubspec(pubspec, _kVersions);

      expect(alignment.text, pubspec);
      expect(alignment.raised, isEmpty);
      expect(alignment.problems, isEmpty);
    });

    test('reports a constraint that asks for more than the version', () {
      const pubspec = 'dependencies:\n  coui_core: ^0.300.0\n';

      final alignment = alignPubspec(pubspec, _kVersions);

      expect(alignment.text, pubspec);
      expect(alignment.problems, [
        'coui_core: ^0.300.0 asks for more than coui_core 0.201.0',
      ]);
    });
  });

  group('the command line', () {
    late Directory root;

    setUp(() {
      root = Directory.systemTemp.createTempSync('align_sibling_constraints');
      void write(String path, String text) => (File(
        '${root.path}/$path',
      )..createSync(recursive: true)).writeAsStringSync(text);
      write(
        kReleaseConfigPath,
        '{"packages": {"packages/coui_core": {}, "packages/coui_web": {}}}',
      );
      write(
        'packages/coui_core/pubspec.yaml',
        'name: coui_core\n'
            'version: 0.201.0\n',
      );
      write('packages/coui_web/pubspec.yaml', _kReleasedWeb);
      write(
        'pubspec.yaml',
        'name: workspace\ndev_dependencies:\n'
            '  coui_web: ^0.202.0\n',
      );
      // The tool reads the pubspecs git tracks.
      for (final command in [
        ['init', '-q'],
        ['add', '-A'],
      ]) {
        final result = Process.runSync(
          'git',
          command,
          workingDirectory: root.path,
        );
        expect(result.exitCode, 0, reason: '${result.stderr}');
      }
    });

    tearDown(() => root.deleteSync(recursive: true));

    int run(List<String> args, StringBuffer out, StringBuffer err) =>
        runAlignSiblingConstraints(args, out: out, err: err, root: root.path);

    String web() =>
        File('${root.path}/packages/coui_web/pubspec.yaml').readAsStringSync();

    test('--check reports a lagging constraint and changes nothing', () {
      final out = StringBuffer();
      final err = StringBuffer();

      expect(run(['--check'], out, err), 1);
      expect(
        out.toString(),
        'lags packages/coui_web/pubspec.yaml: '
        'coui_core ^0.200.0 → ^0.201.0 (coui_core 0.201.0)\n',
      );
      expect(web(), _kReleasedWeb);
    });

    test('raises it, and a second run has nothing to raise', () {
      final first = StringBuffer();

      expect(run([], first, StringBuffer()), 0);
      expect(first.toString(), startsWith('raised packages/coui_web/'));
      expect(web(), contains('coui_core: ^0.201.0'));

      final second = StringBuffer();
      expect(run(['--check'], second, StringBuffer()), 0);
      expect(second.toString(), startsWith('✅ sibling constraints: 0 raised'));
    });

    test('rejects an unknown argument', () {
      expect(run(['--fix'], StringBuffer(), StringBuffer()), 64);
    });
  });

  group('the repository', () {
    test('releases the packages that depend on each other', () {
      expect(
        releasedVersions().keys,
        containsAll(['coui_core', 'coui_flutter', 'coui_web']),
      );
    });

    // `app/docs_app/release/*.pubspec.yaml` are links to released pubspecs.
    test('is read through the pubspecs git tracks, and no link to one', () {
      final pubspecs = trackedPubspecs();

      expect(
        pubspecs,
        containsAll([
          'pubspec.yaml',
          'packages/coui_flutter/pubspec.yaml',
          'packages/coui_web/pubspec.yaml',
        ]),
      );
      for (final path in pubspecs) {
        expect(FileSystemEntity.isLinkSync(path), isFalse, reason: path);
      }
    });

    test('has no constraint that lags', () {
      final err = StringBuffer();

      expect(
        runAlignSiblingConstraints(['--check'], out: StringBuffer(), err: err),
        0,
        reason: '$err',
      );
    });

    // A `package:` import would need the workspace to resolve first, and on a
    // release branch it does not until this tool has run.
    test('is a tool that imports only dart: libraries', () {
      final imports =
          RegExp(
            r'''^import\s+['"]([^'"]+)['"]''',
            multiLine: true,
          ).allMatches(
            File('tool/align_sibling_constraints.dart').readAsStringSync(),
          );

      expect(imports, isNotEmpty);
      for (final import in imports) {
        expect(import[1], startsWith('dart:'));
      }
    });
  });
}
