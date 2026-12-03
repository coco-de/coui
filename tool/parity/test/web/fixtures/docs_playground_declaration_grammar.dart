// Shared declaration controls only: no mounting, CSS, or live source claim.
import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:jaspr/dom.dart' show Styles, div;

import '../../../src/web/docs_playground_current_route.dart';

class DocsPlaygroundDeclarationControl {
  const DocsPlaygroundDeclarationControl._(
    this.name, {
    this.mutate,
    this.expectedRejection,
  });

  final String name;
  final void Function(div inner)? mutate;
  final String? expectedRejection;

  Map<String, Object?> run() {
    late final _NormalInput input;
    try {
      input = _NormalInput.create();
    } on Object catch (error) {
      return _failure('normal-factory', error);
    }
    try {
      mutate?.call(input.inner);
    } on Object catch (error) {
      // A mutation/setup error is never credited as collector rejection.
      return _failure('test-mutation', error);
    }
    try {
      input.record();
    } on Object catch (error) {
      if (error is StateError &&
          expectedRejection != null &&
          error.message.contains(expectedRejection!)) {
        return {
          'name': name,
          'passed': true,
          'collectorRejected': true,
          'observedError': error.toString(),
        };
      }
      return _failure('collector', error);
    }
    if (expectedRejection != null) {
      return _failure('collector', 'Expected closed declaration rejection');
    }
    return {'name': name, 'passed': true, 'collectorRejected': false};
  }

  Map<String, Object?> _failure(String phase, Object error) => {
    'name': name,
    'passed': false,
    'phase': phase,
    'observedError': error.toString(),
  };
}

class _NormalInput {
  _NormalInput(this.scene, this.content, this.host, this.capture, this.inner);

  factory _NormalInput.create() {
    final scene = DocsScene(
      tag: 'Playground',
      attributes: {'component': 'autocomplete'},
      selections: [PreviewSelection.playground('autocomplete')],
      origins: ['normal-declaration-grammar-test'],
    );
    // Each fixture invokes these original normal factories exactly once.
    final content = renderWebScene(scene);
    final host = docsSceneHost(scene, content);
    if (host is! div) {
      throw StateError('Normal original docs scene host must be div');
    }
    final key = 'documentation-page-${scene.reference}-light-defaultStyle';
    final capture = div(
      styles: const Styles(raw: {'display': 'flex', 'width': '320px'}),
      attributes: {
        'data-parity-key': key,
        'data-parity-client-key': key,
      },
      [host],
    );
    final app = (content as div).children.single as coui.CoUIWeb;
    final inner = app.child as div;
    if (inner.attributes?.length != 1 ||
        inner.attributes?['data-playground-component'] != 'autocomplete') {
      throw StateError('Normal original inner component declaration missing');
    }
    return _NormalInput(scene, content, host, capture, inner);
  }

  final DocsScene scene;
  final coui.Component content;
  final div host;
  final div capture;
  final div inner;

  void record() {
    RecordedDocsPlaygroundInput(
      scene: scene,
      content: content,
      host: host,
      capture: capture,
    );
  }
}

final docsPlaygroundDeclarationControls = <DocsPlaygroundDeclarationControl>[
  const DocsPlaygroundDeclarationControl._(
    'normal source selection owns the inner attribute, not page slug',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject wrong component',
    mutate: (inner) => inner.attributes!['data-playground-component'] = 'chat',
    expectedRejection: 'normal original Playground component declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject missing component',
    mutate: (inner) => inner.attributes!.remove('data-playground-component'),
    expectedRejection: 'normal original Playground component declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject extra id attribute',
    mutate: (inner) => inner.attributes!['id'] = 'foreign',
    expectedRejection: 'normal original Playground component declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject extra style attribute',
    mutate: (inner) => inner.attributes!['style'] = 'padding: 91px',
    expectedRejection: 'normal original Playground component declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject extra event attribute',
    mutate: (inner) => inner.attributes!['onclick'] = 'foreign()',
    expectedRejection: 'normal original Playground component declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject extra owned child',
    mutate: (inner) => inner.children.add(const div([])),
    expectedRejection: 'main plus original empty codeView declaration',
  ),
  DocsPlaygroundDeclarationControl._(
    'normal declarations reject extra owned wrapper',
    mutate: (inner) => inner.children[0] = div([inner.children[0]]),
    expectedRejection: 'main normal class',
  ),
];
