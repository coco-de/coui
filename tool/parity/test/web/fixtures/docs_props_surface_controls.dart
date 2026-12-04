import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style, Styles, div;

import '../../../src/model/property_field.dart';
import '../../../src/model/property_snapshot.dart';
import '../../../src/source/docs_capture_surface.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_capture_surface.dart';
import '../../../src/web/docs_playground_current_route.dart';

@JS('requestAnimationFrame')
external JSNumber _frame(JSFunction callback);

/// Calls the normal scene factory once. These client-unit controls prove
/// ownership/rosters, not normal asset loading or source-authenticated pairing.
final class DocsPropsSurfaceFixture {
  DocsPropsSurfaceFixture(
    String component, {
    Map<String, String> props = const {},
  }) {
    final initial = PreviewSelection.playground(component);
    scene = DocsScene(
      tag: 'Playground',
      attributes: {'component': component},
      selections: [
        PreviewSelection.playground(
          component,
          props: {...initial.props, ...props},
        ),
      ],
      origins: ['synthetic-client-fixture:$component'],
    );
    contract = DocsCaptureSurface(scene, sourceComponent: component);
    final content = renderWebScene(scene);
    normalSceneFactoryCalls++;
    final host = docsSceneHost(scene, content);
    if (host is! div) {
      throw StateError('Normal div host required');
    }
    final key = '$component-${scene.reference}-light-defaultStyle';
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
    stage = _PropsStage(capture);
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
  late AppBinding binding;
  int normalSceneFactoryCalls = 0;
  late WebDocsPropsSurface _surface;
  late WebDocsPropsSample _sample;
  WebDocsPropsSurface get surface => _surface;
  WebDocsPropsSample get sample => _sample;

  Future<void> ready() async {
    for (var i = 0; i < 2; i++) {
      final done = Completer<void>();
      _frame(((JSNumber _) => done.complete()).toJS);
      await done.future;
    }
    final matches = <Element>[];
    void visit(Element e) {
      if (identical(e.component, stage)) {
        matches.add(e);
      }
      e.visitChildren(visit);
    }

    visit(binding.rootElement!);
    if (matches.length != 1) {
      throw StateError('One original mounted stage required');
    }
    final surface = WebDocsPropsSurface.bind(
      contract: contract,
      input: input,
      captureElement: matches.single,
    );
    _surface = surface;
    _sample = WebDocsPropsSample.read(surface);
    surface.requireCurrent();
    sample.requireCurrent();
  }

  void replacePrimaryText() {
    final owner = surface.textElement;
    if (owner != null) {
      final original = owner.component;
      if (original is coui.TextBlock) {
        owner.update(original.copyWith());
        return;
      }
    }
    if (owner == null || owner.component is! coui.Text) {
      throw StateError('Plain supplied Text required');
    }
    final text = owner.component as coui.Text;
    owner.update(
      coui.Text(
        text.data,
        key: text.key,
        style: text.style,
        styleBuilder: text.styleBuilder,
        softWrap: text.softWrap,
        overflow: text.overflow,
        maxLines: text.maxLines,
        textAlign: text.textAlign,
        textDirection: text.textDirection,
        locale: text.locale,
        semanticsLabel: text.semanticsLabel,
        textScaler: text.textScaler,
      ),
    );
  }

  Map<String, Object?> replaceSelectedWrapperAndReject() {
    surface.requireCurrent();
    sample.requireCurrent();
    final original = surface.selectedComponent;
    if (original is! div) {
      throw StateError('This control requires the declared Text div wrapper');
    }
    final matches = <Element>[];
    void visit(Element element) {
      if (identical(element.component, original)) {
        matches.add(element);
      }
      element.visitChildren(visit);
    }

    visit(binding.rootElement!);
    if (matches.length != 1) {
      throw StateError('One retained selected wrapper is required');
    }
    matches.single.update(
      div(
        original.children,
        id: original.id,
        classes: original.classes,
        styles: original.styles,
        attributes: original.attributes,
        events: original.events,
        key: original.key,
      ),
    );
    String requireRejection(void Function() check) {
      try {
        check();
      } on Object catch (error) {
        if (error is! StateError ||
            (!error.message.startsWith('DOCS_CAPTURE_PROPS_') &&
                !error.message.startsWith(
                  'CLIENT_PLAYGROUND_SOURCE_CHANGED:',
                ))) {
          rethrow;
        }
        return '$error';
      }
      throw StateError('Foreign selected wrapper was accepted');
    }

    final cached = requireRejection(sample.requireCurrent);
    final fresh = requireRejection(() {
      WebDocsPropsSurface.bind(
        contract: contract,
        input: input,
        captureElement: surface.captureElement,
      );
    });
    return {
      'rejected': true,
      'cachedRejected': true,
      'freshRejected': true,
      'cachedReason': cached,
      'freshReason': fresh,
    };
  }

  Map<String, Object?> describe() => {
    'recipe': contract.recipe?.name,
    'normalSceneFactoryCalls': normalSceneFactoryCalls,
    'geometryTag': surface.geometry.node.localName,
    'paintTag': surface.paint?.node.localName,
    'textTag': surface.text?.node.localName,
    'primaryText': surface.primaryText,
    'separateBorderPaint': surface.hasSeparateBorderPaint,
    'fields': [
      for (final field in PropertyField.values)
        if (sample.values.containsKey(field))
          {
            'field': field.name,
            'status': 'observed',
            'value': _wire(sample.values[field]!),
          }
        else
          {
            'field': field.name,
            'status': 'unproved',
            'reason': sample.unproved[field],
          },
    ],
    'sourceAuthenticatedEligible': false,
    'constraintCorrespondenceProved': false,
    'wholePaintExtentProved': false,
  };

  Map<String, Object?> mutateAndReject(String command) {
    if (command == 'equal-selected-wrapper') {
      return replaceSelectedWrapperAndReject();
    }
    surface.requireCurrent();
    sample.requireCurrent();
    if (command == 'equal-primary-text') {
      replacePrimaryText();
    } else if (command == 'foreign-physical-leaf') {
      final text = surface.text;
      if (text == null) {
        throw StateError('A primary text role is required by this control');
      }
      text.node.textContent = 'Foreign physical text';
    } else {
      throw ArgumentError.value(command);
    }
    var rejected = false;
    try {
      sample.requireCurrent();
    } on Object catch (error) {
      if (error is! StateError ||
          (error.message != 'DOCS_CAPTURE_SURFACE_AMBIGUOUS_DECLARED_CHILD' &&
              !const [
                'DOCS_CAPTURE_PROPS_',
                'DOCS_CAPTURE_SAMPLE_CHANGED',
                'CLIENT_PLAYGROUND_SOURCE_CHANGED',
              ].any(error.message.contains))) {
        rethrow;
      }
      rejected = true;
      return {'rejected': rejected, 'reason': '$error'};
    }
    throw StateError('Mutation was not rejected');
  }
}

Object _wire(Object value) => switch (value) {
  NormalizedColor c => c.toJson(),
  FourSidePx p => p.toJson(),
  List<BoxShadowLayer> shadows => shadows.map((s) => s.toJson()).toList(),
  _ => value,
};

final class _PropsStage extends StatefulComponent {
  const _PropsStage(this.capture);
  final div capture;
  @override
  State<_PropsStage> createState() => _PropsStageState();
}

final class _PropsStageState extends State<_PropsStage> {
  @override
  Component build(BuildContext context) => component.capture;
}
