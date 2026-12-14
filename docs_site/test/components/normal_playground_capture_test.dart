@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/shared/playground_spec.dart';
import 'package:docs_site/parity/normal_playground_capture.server.options.dart';
import 'package:docs_site/parity/normal_playground_capture.server.dart'
    show normalPlaygroundDocument;
import 'package:docs_site/parity/normal_playground_source.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:jaspr_content/jaspr_content.dart' show FilesystemDataLoader;

const _logicalPath = 'docs_core/content/components/button.md';

Map<String, Object?> _originalInput() {
  final sourceRoot = Directory('..').resolveSymbolicLinksSync();
  final markdown = File('../$_logicalPath').readAsStringSync();
  final scene = visibleDocsScenes(markdown, sourcePath: _logicalPath).singleWhere((scene) => scene.tag == 'Playground');
  final key = 'button-${scene.reference}-light-defaultStyle';
  return {
    'entryKey': key,
    'probeRole': 'root',
    'descriptor': {
      'key': key,
      'component': 'button',
      'variant': scene.reference,
      'theme': 'light',
      'surfaceStyle': 'defaultStyle',
    },
    'scene': scene.toJson(),
    'markdown': markdown,
    'sourcePath': _logicalPath,
    'captureAvailableWidthPx': 800,
    'sourceRoot': sourceRoot,
    'sourceFile': '$sourceRoot/$_logicalPath',
  };
}

void main() {
  setUpAll(() => Jaspr.initializeApp(options: defaultServerOptions));
  tearDownAll(FilesystemDataLoader.reset);

  testServer('normal metadata supplies one title and its original favicon', (
    tester,
  ) async {
    final component = await normalPlaygroundDocument(
      jsonEncode(_originalInput()),
    );
    tester.pumpComponent(component);
    final document = (await tester.request('/')).document!;
    expect(document.querySelectorAll('title'), hasLength(1));
    expect(document.querySelector('title')!.text, contains('CoUI'));
    final icons = document.querySelectorAll('link[rel="icon"]');
    expect(icons, hasLength(1));
    expect(icons.single.attributes['href'], '/images/logo.svg');
    expect(File('web/images/logo.svg').existsSync(), isTrue);
    expect(document.querySelector('.docs-playground'), isNotNull);
    expect(document.querySelector('.docs-code')!.text, isNotEmpty);
  });

  test('original Markdown node reaches one normal factory return', () {
    final source = NormalPlaygroundSource.parse(jsonEncode(_originalInput()));
    expect(source.node.tag, 'Playground');
    expect(source.node.attributes, source.scene.attributes);
    final returned = source.build();
    expect(returned.component, 'button');
    expect(returned.panelId, startsWith('playground-button-'));
    expect(source.factoryCalls, 1);
    source.requireCurrent(result: returned);
    expect(source.build, throwsStateError);
  });

  test('foreign descriptor or substituted original scene is rejected', () {
    final descriptor = _originalInput();
    (descriptor['descriptor']! as Map)['variant'] = 'foreign-scene';
    expect(() => NormalPlaygroundSource.parse(jsonEncode(descriptor)), throwsStateError);
    final scene = _originalInput();
    ((scene['scene']! as Map)['attributes']! as Map)['component'] = 'chip';
    expect(() => NormalPlaygroundSource.parse(jsonEncode(scene)), throwsStateError);
  });

  test('original path and origin cannot be replaced by another document', () {
    final input = _originalInput()..['sourcePath'] = 'docs_core/content/components/chip.md';
    expect(() => NormalPlaygroundSource.parse(jsonEncode(input)), throwsStateError);
    final other = _originalInput();
    (other['scene']! as Map)['origins'] = ['foreign.md:Playground[0]'];
    expect(() => NormalPlaygroundSource.parse(jsonEncode(other)), throwsStateError);
  });

  test('cached source/AST mutation rejects the retained return', () {
    final source = NormalPlaygroundSource.parse(jsonEncode(_originalInput()));
    final returned = source.build();
    source.node.attributes['component'] = 'chip';
    expect(() => source.requireCurrent(result: returned), throwsStateError);
    final payload = NormalPlaygroundSource.parse(jsonEncode(_originalInput()));
    payload.payload['entryKey'] = 'same-node-foreign-key';
    expect(payload.requireCurrent, throwsStateError);
  });

  testServer('normal State keeps real platform controls and full code', (tester) async {
    final source = NormalPlaygroundSource.parse(jsonEncode(_originalInput()));
    final returned = source.build();
    tester.pumpComponent(returned);
    final document = (await tester.request('/')).document!;
    final normal = document.querySelector('.docs-playground')!;
    final main = normal.querySelector('.docs-playground-main')!;
    expect(main.querySelectorAll('.docs-playground-control'), hasLength(kDocsPlaygrounds['button']!.controls.length));
    expect(main.querySelector('.docs-playground-platforms')!.text, contains('Flutter'));
    expect(normal.querySelector('.docs-code')!.text, isNotEmpty);
    expect(main.querySelectorAll('.docs-playground-pane'), hasLength(1));
    source.requireCurrent(result: returned);
    expect(source.factoryCalls, 1);
  });
}
