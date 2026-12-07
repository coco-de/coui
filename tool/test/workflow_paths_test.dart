// `Package checks` starts only for the paths its two triggers list. The tests
// under `tool/test/` cover the scripts directly under `tool/`, so a change to
// one of those scripts has to start the workflow, or its test first runs on a
// later pull request that did not cause the failure.
//
// Runs from the repo root (`melos run test:tool`).
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _kWorkflowPath = '.github/workflows/public-ci.yml';

/// Whether [path] matches [pattern], for the part of the workflow filter
/// syntax the lists use: `*` stays inside one path segment, `**` crosses
/// segments, and a leading `**/` also matches no directory at all.
bool _matches(String pattern, String path) {
  final expression = StringBuffer('^');
  var rest = pattern;
  if (rest.startsWith('**/')) {
    expression.write('(?:.*/)?');
    rest = rest.substring(3);
  }
  expression
    ..write(
      rest
          .split('**')
          .map((part) => part.split('*').map(RegExp.escape).join('[^/]*'))
          .join('.*'),
    )
    ..write(r'$');

  return RegExp(expression.toString()).hasMatch(path);
}

List<String> _paths(YamlMap triggers, String trigger) => [
  for (final path in (triggers[trigger] as YamlMap)['paths'] as YamlList)
    path as String,
];

void main() {
  final workflow = loadYaml(File(_kWorkflowPath).readAsStringSync()) as YamlMap;
  final triggers = workflow['on'] as YamlMap;
  final pullRequest = _paths(triggers, 'pull_request');
  final push = _paths(triggers, 'push');

  group('the matcher of this test', () {
    test('keeps * inside one path segment', () {
      expect(_matches('tool/*.dart', 'tool/public_api.dart'), isTrue);
      expect(
        _matches('tool/*.dart', 'tool/test/public_api_test.dart'),
        isFalse,
      );
      expect(_matches('tool/*.dart', 'tool/README.md'), isFalse);
      expect(_matches('tool/*.dart', 'app/tool/public_api.dart'), isFalse);
    });

    test('lets ** cross path segments', () {
      expect(_matches('tool/test/**', 'tool/test/public_api/a/b.txt'), isTrue);
      expect(_matches('tool/test/**', 'tool/tests.dart'), isFalse);
      expect(_matches('**/pubspec.yaml', 'pubspec.yaml'), isTrue);
      expect(_matches('**/pubspec.yaml', 'packages/coui/pubspec.yaml'), isTrue);
      expect(
        _matches('**/pubspec.yaml', 'packages/coui/pubspec.lock'),
        isFalse,
      );
    });

    test('reads a pattern without a wildcard as that one path', () {
      expect(_matches('codecov.yml', 'codecov.yml'), isTrue);
      expect(_matches('codecov.yml', 'docs/codecov.yml'), isFalse);
      expect(_matches('codecov.yml', 'codecovXyml'), isFalse);
    });

    test('covers every character the two lists use', () {
      // `?`, `+`, `[` and `!` mean something in a workflow filter, and the
      // matcher above reads them as plain characters.
      for (final pattern in {...pullRequest, ...push}) {
        expect(pattern, isNot(matches(r'[?+\[\]!]')), reason: pattern);
      }
    });
  });

  group('Package checks', () {
    test('starts for the same paths on a pull request and on a push', () {
      expect(push, pullRequest);
    });

    test('starts for every Dart file directly under tool/', () {
      final scripts = [
        for (final entity in Directory('tool').listSync())
          if (entity is File && entity.path.endsWith('.dart'))
            entity.path.replaceAll(r'\', '/'),
      ]..sort();
      // The directory holds the scripts the tests of this directory cover.
      expect(scripts, contains('tool/public_api.dart'));

      for (final patterns in [pullRequest, push]) {
        final unwatched = [
          for (final script in scripts)
            if (!patterns.any((pattern) => _matches(pattern, script))) script,
        ];

        expect(unwatched, isEmpty);
      }
    });

    // A test that reads a contributor guide fails when the guide changes
    // under it. A pull request that changes only the guide has to start the
    // workflow, or the failure first shows on a later one.
    test('starts for the contributor guides its tests read', () {
      for (final patterns in [pullRequest, push]) {
        for (final guide in const [
          'docs/contributing/agent-skills.md',
          'docs/contributing/api-vocabulary.md',
          'docs/contributing/doc-fences.md',
          'docs/contributing/mcp-data.md',
          'docs/contributing/public-api.md',
        ]) {
          expect(File(guide).existsSync(), isTrue, reason: guide);
          expect(
            patterns.any((pattern) => _matches(pattern, guide)),
            isTrue,
            reason: guide,
          );
        }
      }
    });

    test('starts for the tests of those files and for this workflow', () {
      for (final patterns in [pullRequest, push]) {
        for (final path in [
          'tool/test/workflow_paths_test.dart',
          'tool/test/public_api/coui_web/coui_web.txt',
          _kWorkflowPath,
        ]) {
          expect(
            patterns.any((pattern) => _matches(pattern, path)),
            isTrue,
            reason: path,
          );
        }
      }
    });
  });
}
