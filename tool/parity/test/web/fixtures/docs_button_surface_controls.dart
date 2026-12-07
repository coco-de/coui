import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style, Styles, div;
import 'package:universal_web/web.dart' as web;

import '../../../src/source/docs_capture_surface.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/docs_capture_surface.dart';
import '../../../src/web/docs_playground_current_route.dart';

@JS('requestAnimationFrame')
external JSNumber _frame(JSFunction callback);

/// Unit fixture for real normal scene factory returns. It does not claim the
/// production capture coordinator is wired to this new semantic quantity yet.
class DocsButtonSurfaceFixture {
  DocsButtonSurfaceFixture() {
    scene = DocsScene(
      tag: 'Playground',
      attributes: {'component': 'button'},
      selections: [PreviewSelection.playground('button')],
      origins: ['docs_core/content/components/button.md:Playground'],
    );
    contract = DocsCaptureSurface(scene, sourceComponent: 'button');
    final content = renderWebScene(scene);
    normalSceneFactoryCalls++;
    final host = docsSceneHost(scene, content);
    if (host is! div) throw StateError('Original div host required');
    final key = 'button-${scene.reference}-light-defaultStyle';
    final capture = div(
      [host],
      styles: const Styles(raw: {'display': 'flex', 'width': '800px'}),
      attributes: {'data-parity-key': key, 'data-parity-client-key': key},
    );
    input = RecordedDocsPlaygroundInput(
      scene: scene,
      content: content,
      host: host,
      capture: capture,
    );
    stage = _NormalStage(capture);
    app = Component.fragment([
      Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(theme: .coui, child: stage),
    ]);
  }

  late final DocsScene scene;
  late final DocsCaptureSurface contract;
  late final RecordedDocsPlaygroundInput input;
  late final Component stage;
  late final Component app;
  int normalSceneFactoryCalls = 0;
  late final AppBinding binding;
  WebDocsCaptureSurface? _witness;

  /// The retained normal mount, authenticated again before a sampler reads it.
  WebDocsCaptureSurface get currentWitness {
    final witness = _witness;
    if (witness == null) throw StateError('Ready must precede sampling');
    witness.requireCurrent();
    return witness;
  }

  Future<Map<String, Object?>> ready() async {
    await web.document.fonts.ready.toDart;
    for (var i = 0; i < 2; i++) {
      final done = Completer<void>();
      _frame(((JSNumber _) => done.complete()).toJS);
      await done.future;
    }
    await settleFiniteCaptureAnimations(timeout: const Duration(seconds: 3));
    final mountedBinding = binding;
    if (mountedBinding.rootElement == null) {
      throw StateError('Mounted fixture binding required');
    }
    final mounted = <Element>[];
    void visit(Element e) {
      if (identical(e.component, stage)) mounted.add(e);
      e.visitChildren(visit);
    }

    visit(mountedBinding.rootElement!);
    if (mounted.length != 1) {
      throw StateError('One normal mounted stage required');
    }
    final witness = WebDocsCaptureSurface.bind(
      contract: contract,
      input: input,
      captureElement: mounted.single,
    );
    _witness = witness;
    return {
      'quantity': DocsCaptureSurface.quantity,
      'normalSceneFactoryCalls': normalSceneFactoryCalls,
      'component': contract.selection!.component,
      'rootTag': witness.geometry.node.localName,
      'paintIsActualButtonRoot': identical(witness.paint, witness.geometry),
      'textIsOriginalButtonChild': identical(
        witness.textElement.component,
        witness.button.child,
      ),
      'text': (witness.button.child as coui.Text).data,
      'declaredTextLeaf': witness.textLeafElement.component.text,
      'actualTextLeaf': witness.textLeaf.node.data,
      'actualTextLeafCount': witness.text.node.childNodes.length,
      'originalLabel': contract.selection!.label,
      'isDocumentationStage': identical(
        witness.geometry,
        input.read(mounted.single).stage,
      ),
      'layoutBoundsProveWholePaintExtent':
          witness.layoutBoundsProveWholePaintExtent,
      'runtimeCoordinatorIntegrationClaim': false,
    };
  }

  Map<String, Object?> mutateAndReject(String mutation) {
    final witness = _witness;
    if (witness == null) throw StateError('Ready must precede mutation');
    // A stale baseline is a setup failure, never evidence for this mutation.
    witness.requireCurrent();
    switch (mutation) {
      case 'equal-button':
        witness.componentElement.update(witness.button.copyWith());
      case 'equal-text':
        final original = witness.button.child as coui.Text;
        witness.textElement.update(coui.Text(original.data));
      case 'extra-root-attribute':
        witness.geometry.node.setAttribute('data-unowned', 'true');
      case 'cloned-root-dom':
        final node = witness.geometry.node;
        node.parentNode!.replaceChild(node.cloneNode(true), node);
      case 'foreign-text-leaf':
        final leaf = witness.textLeaf.node;
        leaf.parentNode!.replaceChild(leaf.cloneNode(true), leaf);
      case 'changed-text-leaf':
        witness.textLeaf.node.data = 'Foreign label';
      case 'empty-text-leaf':
        witness.textLeaf.node.data = '';
      case 'extra-text-leaf':
        final leaf = witness.textLeaf.node;
        leaf.parentNode!.appendChild(leaf.cloneNode(true));
      default:
        throw ArgumentError.value(mutation);
    }
    try {
      witness.requireCurrent();
    } on Object catch (error) {
      if (error is! StateError ||
          (!error.message.contains('DOCS_CAPTURE_SURFACE') &&
              !error.message.startsWith('CLIENT_PLAYGROUND_SOURCE_CHANGED:'))) {
        rethrow;
      }
      return {'mutation': mutation, 'rejected': true, 'reason': '$error'};
    }
    throw StateError('Mutation did not invalidate actual ownership');
  }
}

class _NormalStage extends StatefulComponent {
  const _NormalStage(this.capture);
  final div capture;
  @override
  State<_NormalStage> createState() => _NormalStageState();
}

class _NormalStageState extends State<_NormalStage> {
  @override
  Component build(BuildContext context) => component.capture;
}
