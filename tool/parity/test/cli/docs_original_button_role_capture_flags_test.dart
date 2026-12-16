import 'package:test/test.dart';

import '../../capture_docs_original_button_roles.dart' as cli;

List<String> _requiredFlags() => [
  for (final name in [
    'cases',
    'manifest',
    'manifest-sha256',
    'source-root',
    'source-head',
    'source-tree',
    'out',
    'work',
    'compiler-out',
    'space',
    'page',
    'ego-helper',
    'ego-helper-sha256',
  ])
    '--$name=fixture',
];

void main() {
  test('legacy capture flags leave source-origin disabled and absent', () {
    final flags = cli.parseDocsOriginalButtonRoleCaptureFlags(_requiredFlags());
    expect(flags.containsKey('source-origin'), isFalse);
    expect(flags['source-origin'] == 'true', isFalse);
  });

  for (final value in ['true', 'false']) {
    test(
      'source-origin $value coexists with existing batch and context flags',
      () {
        final flags = cli.parseDocsOriginalButtonRoleCaptureFlags([
          ..._requiredFlags(),
          '--source-origin=$value',
          '--context-profile=original-normal-six-scene-context-v1',
          '--batch-start=1',
          '--batch-end=2',
        ]);
        expect(flags['source-origin'], value);
        expect(flags['batch-start'], '1');
        expect(flags['batch-end'], '2');
      },
    );
  }

  for (final arguments in <List<String>>[
    ['--source-origin'],
    ['--source-origin='],
    ['--source-origin=1'],
    ['--source-origin=True'],
    ['--source-origin=true', '--source-origin=false'],
    ['--source-origin=true', '--foreign=true'],
  ]) {
    test('rejects malformed or duplicate opt-in flags $arguments', () {
      expect(
        () => cli.parseDocsOriginalButtonRoleCaptureFlags([
          ..._requiredFlags(),
          ...arguments,
        ]),
        throwsFormatException,
      );
    });
  }

  test('opt-in never replaces a required source or case-book flag', () {
    for (var missing = 0; missing < _requiredFlags().length; missing++) {
      final flags = _requiredFlags()..removeAt(missing);
      expect(
        () => cli.parseDocsOriginalButtonRoleCaptureFlags([
          ...flags,
          '--source-origin=true',
        ]),
        throwsFormatException,
      );
    }
  });
}
