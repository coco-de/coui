import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_playground_actions.dart';
import 'package:docs_core/internal/preview/web_selection.dart';
import 'package:docs_core/shared/playground_spec.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, div;
import 'package:universal_web/web.dart' as web;

import '../model/capture_surface.dart';
import '../model/docs_measurement_frame.dart';

/// One new fixture input and one actual invocation of the normal props factory.
/// It is deliberately unrelated to the old full-documentation-stage receipt.
final class WebDocsMeasurementFrameInput {
  WebDocsMeasurementFrameInput({
    required this.frameCase,
    required this.scene,
  }) {
    frameCase.requireScene(scene);
    if (!frameCase.supportsFrame) {
      throw StateError('DOCS_MEASUREMENT_FRAME_UNSUPPORTED_DECLARATION');
    }
    final selection = scene.selections.single;
    final specification = kDocsPlaygrounds[selection.component];
    if (specification == null || selection.label != specification.label) {
      throw StateError('DOCS_MEASUREMENT_FRAME_ORIGINAL_LABEL_REQUIRED');
    }
    _normalSelectionFactoryCalls++;
    final result = renderWebSelection(selection);
    if (result == null) {
      throw StateError('DOCS_MEASUREMENT_FRAME_NORMAL_RETURN_REQUIRED');
    }
    originalReturn = result;
    seat = WebPlaygroundActions(
      setProps: _retainInitialProps,
      child: originalReturn,
    );
  }

  final DocsMeasurementFrameCase frameCase;
  final DocsScene scene;
  late final Component originalReturn;
  late final WebPlaygroundActions seat;
  final Map<Element, _FrameBuild> _builds = {};
  int _normalSelectionFactoryCalls = 0;

  /// This instance makes one call, before any mount. Reads never call it again.
  int get normalSelectionFactoryCalls => _normalSelectionFactoryCalls;
}

void _retainInitialProps(Map<String, String> _) {}

/// New authored measurement layout, mounted under the ordinary CoUIWeb root.
/// No existing docs frame, selected component, or global stylesheet is changed.
final class WebDocsMeasurementFrame extends StatelessComponent {
  const WebDocsMeasurementFrame({required this.input, super.key});

  final WebDocsMeasurementFrameInput input;

  @override
  Component build(BuildContext context) {
    input.frameCase.requireScene(input.scene);
    if (context is! Element) {
      throw StateError('DOCS_MEASUREMENT_FRAME_CLIENT_ELEMENT_REQUIRED');
    }
    final themeElement = context
        .getElementForInheritedComponentOfExactType<coui.Theme>();
    final themeInput = themeElement?.component;
    if (themeElement == null || themeInput is! coui.Theme) {
      throw StateError('DOCS_MEASUREMENT_FRAME_NORMAL_THEME_REQUIRED');
    }
    final theme = coui.Theme.of(context);
    final backdrop = coui.CoreColorToCss(
      theme.colorScheme.resolve(
        coui.CoreColor.surfaceContainer,
      ),
    ).toValue();
    final seat = div(
      [input.seat],
      styles: const Styles(
        raw: {
          'display': 'flex',
          'align-items': 'center',
          'justify-content': 'center',
          'flex': '0 0 auto',
          'padding': '0',
          'border': '0',
          'overflow': 'visible',
        },
      ),
    );
    final frame = div(
      [seat],
      styles: Styles(
        raw: {
          'display': 'flex',
          'width': '${kCaptureAvailableWidthPx}px',
          'min-height': '200px',
          'height': 'auto',
          'align-items': 'center',
          'justify-content': 'center',
          'flex-shrink': '0',
          'box-sizing': 'border-box',
          'padding': '0',
          'border': '0',
          'overflow': 'visible',
          'background-color': backdrop,
        },
      ),
    );
    input._builds[context] = _FrameBuild(
      context,
      this,
      frame,
      seat,
      themeElement,
      themeInput,
      theme,
      backdrop,
    );
    return frame;
  }
}

final class _FrameBuild {
  const _FrameBuild(
    this.element,
    this.component,
    this.frame,
    this.seat,
    this.themeElement,
    this.themeInput,
    this.theme,
    this.backdropCss,
  );

  final Element element;
  final WebDocsMeasurementFrame component;
  final div frame;
  final div seat;
  final InheritedElement themeElement;
  final coui.Theme themeInput;
  final coui.ThemeData theme;
  final String backdropCss;
}

/// Exact own frame/seat/return edges; no selected paint/text owner is inferred.
final class WebDocsMeasurementFrameWitness {
  WebDocsMeasurementFrameWitness._(
    this.input,
    this.frameElement,
    this._build,
    this.frameWrapperElement,
    this.frameDomElement,
    this.seatWrapperElement,
    this.seatDomElement,
    this.actionElement,
    this.returnElement,
    this.frame,
    this.seat,
    this._held,
    this._seatNodes,
  );

  factory WebDocsMeasurementFrameWitness.bind({
    required WebDocsMeasurementFrameInput input,
    required Element frameElement,
  }) {
    input.frameCase.requireScene(input.scene);
    if (input._builds.length != 1 ||
        !identical(input._builds.keys.single, frameElement)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_SINGLE_MOUNT_REQUIRED');
    }
    final build = input._builds[frameElement]!;
    if (!frameElement.binding.isClient ||
        !identical(frameElement.component, build.component) ||
        !identical(build.component.input, input)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_NORMAL_CLIENT_REQUIRED');
    }
    final frameWrapper = _single(frameElement);
    final frameElementDom = requireWebMeasurementDivOutput(
      frameWrapper,
      build.frame,
    );
    final seatWrapper = _single(frameElementDom);
    final seatElementDom = requireWebMeasurementDivOutput(
      seatWrapper,
      build.seat,
    );
    final action = _single(seatElementDom);
    final returned = _single(action);
    if (action is! InheritedElement ||
        !identical(action.component, input.seat) ||
        !identical(input.seat.child, input.originalReturn) ||
        !identical(returned.component, input.originalReturn)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_DECLARED_EDGE_CHANGED');
    }
    final frame = frameElementDom.renderObject;
    final seat = seatElementDom.renderObject;
    if (frame is! DomRenderElement || seat is! DomRenderElement) {
      throw StateError('DOCS_MEASUREMENT_FRAME_DOM_RETURN_REQUIRED');
    }
    final held = <Object?>[
      frameElement.parent,
      frameElement.slot,
      frameElement.slot.target,
      frameWrapper.parent,
      frameWrapper.slot,
      frameWrapper.slot.target,
      frameElementDom.parent,
      frameElementDom.slot,
      frameElementDom.slot.target,
      seatWrapper.parent,
      seatWrapper.slot,
      seatWrapper.slot.target,
      seatElementDom.parent,
      seatElementDom.slot,
      seatElementDom.slot.target,
      action.parent,
      action.slot,
      action.slot.target,
      returned.parent,
      returned.slot,
      returned.slot.target,
      build.themeElement,
      build.themeInput,
      build.theme,
    ];
    return WebDocsMeasurementFrameWitness._(
      input,
      frameElement,
      build,
      frameWrapper,
      frameElementDom,
      seatWrapper,
      seatElementDom,
      action,
      returned,
      frame,
      seat,
      held,
      _children(seat.node),
    )..requireCurrent();
  }

  final WebDocsMeasurementFrameInput input;
  final Element frameElement;
  final _FrameBuild _build;
  final Element frameWrapperElement;
  final DomElement frameDomElement;
  final Element seatWrapperElement;
  final DomElement seatDomElement;
  final InheritedElement actionElement;
  final Element returnElement;
  final DomRenderElement frame;
  final DomRenderElement seat;
  final List<Object?> _held;
  final List<web.Node> _seatNodes;
  String? _readFrameFactsJson;

  void requireCurrent() {
    input.frameCase.requireScene(input.scene);
    final currentTheme = frameElement
        .getElementForInheritedComponentOfExactType<coui.Theme>();
    final currentThemeInput = currentTheme?.component;
    final currentHeld = <Object?>[
      frameElement.parent,
      frameElement.slot,
      frameElement.slot.target,
      frameWrapperElement.parent,
      frameWrapperElement.slot,
      frameWrapperElement.slot.target,
      frameDomElement.parent,
      frameDomElement.slot,
      frameDomElement.slot.target,
      seatWrapperElement.parent,
      seatWrapperElement.slot,
      seatWrapperElement.slot.target,
      seatDomElement.parent,
      seatDomElement.slot,
      seatDomElement.slot.target,
      actionElement.parent,
      actionElement.slot,
      actionElement.slot.target,
      returnElement.parent,
      returnElement.slot,
      returnElement.slot.target,
      currentTheme,
      currentThemeInput,
      if (currentThemeInput is coui.Theme) currentThemeInput.data else null,
    ];
    if (input._builds.length != 1 ||
        !identical(input._builds[frameElement], _build) ||
        !identical(frameElement.component, _build.component) ||
        !identical(_single(frameElement), frameWrapperElement) ||
        !identical(
          requireWebMeasurementDivOutput(
            frameWrapperElement,
            _build.frame,
          ),
          frameDomElement,
        ) ||
        !identical(_single(frameDomElement), seatWrapperElement) ||
        !identical(
          requireWebMeasurementDivOutput(
            seatWrapperElement,
            _build.seat,
          ),
          seatDomElement,
        ) ||
        !identical(_single(seatDomElement), actionElement) ||
        !identical(_single(actionElement), returnElement) ||
        !identical(actionElement.component, input.seat) ||
        !identical(returnElement.component, input.originalReturn) ||
        !identical(frameDomElement.renderObject, frame) ||
        !identical(seatDomElement.renderObject, seat) ||
        !identical(seat.parent, frame) ||
        !identical(seat.node.parentNode, frame.node) ||
        !frame.node.isConnected ||
        !seat.node.isConnected ||
        frame.node.childNodes.length != 1 ||
        !identical(frame.node.childNodes.item(0), seat.node) ||
        !_identities(currentHeld, _held) ||
        !_identities(_children(seat.node), _seatNodes)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_STALE');
    }
    _requireOwnDeclaration(frameDomElement.component, frame.node);
    _requireOwnDeclaration(seatDomElement.component, seat.node);
    final actual = _readPolicyAndFacts();
    if (_readFrameFactsJson != null &&
        jsonEncode(actual.frameFacts) != _readFrameFactsJson) {
      throw StateError('DOCS_MEASUREMENT_FRAME_READ_CHANGED');
    }
  }

  /// A successful row also requires the unchanged original Web viewport.
  /// This helper observes it; it never calls a browser emulation/resize API.
  DocsMeasurementFrameRow read() {
    requireCurrent();
    if (web.window.innerWidth != kCaptureAvailableWidthPx ||
        web.window.innerHeight != 1200 ||
        web.window.devicePixelRatio != 1) {
      throw StateError('DOCS_MEASUREMENT_FRAME_ORIGINAL_VIEWPORT_REQUIRED');
    }
    final actual = _readPolicyAndFacts();
    final row = input.frameCase.read(
      platform: 'web',
      policyReadback: actual.policy,
      frameFacts: actual.frameFacts,
      seatFacts: {
        'boundary': 'new-authored-seat-only',
        'rect': _rect(seat.node),
        'directFrameChild': identical(seat.node.parentNode, frame.node),
        'actualTopLevelNodeCount': _seatNodes.length,
      },
      factoryReturnFacts: {
        'factory': 'renderWebSelection',
        'callsForThisInput': input.normalSelectionFactoryCalls,
        'originalSelection': input.scene.selections.single.toJson(),
        'actualReturnIsRetainedDeclaration': identical(
          returnElement.component,
          input.originalReturn,
        ),
        'directPublicActionSeatChild': identical(
          returnElement.parent,
          actionElement,
        ),
      },
      checkpoint: {
        'operation': 'synchronous-new-frame-read',
        'clientMounted': frameElement.binding.isClient,
        'viewport': {
          'width': web.window.innerWidth,
          'height': web.window.innerHeight,
          'devicePixelRatio': web.window.devicePixelRatio,
        },
        'rasterAndSettling': 'original-producer-procedure-required-separately',
      },
    );
    requireCurrent();
    if (jsonEncode(actual.frameFacts) !=
        jsonEncode(_readPolicyAndFacts().frameFacts)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_CHANGED_DURING_READ');
    }
    _readFrameFactsJson = jsonEncode(actual.frameFacts);
    return row;
  }

  ({Map<String, Object?> policy, Map<String, Object?> frameFacts})
  _readPolicyAndFacts() {
    final document = web.document.documentElement;
    final context = input.frameCase.originalRequest.context.toJson();
    final actualStyle = document?.getAttribute(coui.kSurfaceStyleAttribute);
    if (document?.getAttribute('data-theme') != context['themeMode'] ||
        (actualStyle != context['style'] &&
            !(actualStyle == null &&
                context['style'] == coui.CoreSurfaceStyleId.defaultId.name))) {
      throw StateError('DOCS_MEASUREMENT_FRAME_ORIGINAL_THEME_STYLE_REQUIRED');
    }
    final css = web.window.getComputedStyle(frame.node);
    final seatCss = web.window.getComputedStyle(seat.node);
    String get(String name) => css.getPropertyValue(name).trim();
    final padding = [for (final side in _kSides) _px(get('padding-$side'))];
    final border = [for (final side in _kSides) _px(get('border-$side-width'))];
    final width = _px(get('width'));
    final minimum = _px(get('min-height'));
    final rect = frame.node.getBoundingClientRect();
    if (get('display') != 'flex' ||
        get('align-items') != 'center' ||
        get('justify-content') != 'center' ||
        width != kCaptureAvailableWidthPx ||
        minimum != 200 ||
        padding.any((n) => n != 0) ||
        border.any((n) => n != 0) ||
        get('overflow-x') != 'visible' ||
        get('overflow-y') != 'visible' ||
        get('box-sizing') != 'border-box' ||
        rect.width != width ||
        rect.height < minimum ||
        _build.frame.styles?.properties['height'] != 'auto') {
      throw StateError('DOCS_MEASUREMENT_FRAME_POLICY_CHANGED');
    }
    if (seatCss.display != 'flex' ||
        seatCss.alignItems != 'center' ||
        seatCss.justifyContent != 'center' ||
        seatCss.overflowX != 'visible' ||
        seatCss.overflowY != 'visible' ||
        _kSides.any(
          (side) =>
              _px(seatCss.getPropertyValue('padding-$side').trim()) != 0 ||
              _px(seatCss.getPropertyValue('border-$side-width').trim()) != 0,
        )) {
      throw StateError('DOCS_MEASUREMENT_FRAME_SEAT_POLICY_CHANGED');
    }
    final variables = {
      for (final match in RegExp(
        r'var\((--[a-zA-Z0-9_-]+)\)',
      ).allMatches(_build.backdropCss))
        match.group(1)!: get(match.group(1)!),
    };
    if (get('background-color').isEmpty ||
        variables.values.any((value) => value.isEmpty)) {
      throw StateError('DOCS_MEASUREMENT_FRAME_BACKDROP_UNRESOLVED');
    }
    return (
      policy: {
        'logicalWidth': width,
        'minimumNaturalHeight': minimum,
        'heightPolicy': 'natural-height-with-declared-minimum',
        'alignment': 'center',
        'ownPadding': padding,
        'ownBorder': border,
        'overflowClip': false,
        'backdrop': {
          'policy': 'ordinary-current-theme-semantic',
          'semanticRole': 'surfaceContainer',
        },
        'viewportPolicy': 'validate-original-capture-contract-without-repin',
        'localePolicy': 'retain-ordinary-platform-locale',
        'rasterAndSettlePolicy': 'retain-original-platform-procedure',
      },
      frameFacts: {
        'boundary': 'new-authored-frame-only',
        'rect': _rect(frame.node),
        'computedWidth': get('width'),
        'computedHeight': get('height'),
        'computedMinimumHeight': get('min-height'),
        'resolvedBackdropCss': get('background-color'),
        'ordinaryResolverDeclaration': _build.backdropCss,
        'actualResolverVariables': variables,
        'coordinateMeaning':
            'CSS viewport rect; physical correspondence unproved',
        'actualDirection': get('direction'),
        'actualWritingMode': get('writing-mode'),
        'documentLanguage': web.document.documentElement?.getAttribute('lang'),
        'documentTheme': web.document.documentElement?.getAttribute(
          'data-theme',
        ),
        'documentSurfaceStyle': web.document.documentElement?.getAttribute(
          'data-coui-style',
        ),
        'finiteBoundaryMeaning': 'exterior-paint-completeness-unproved',
      },
    );
  }
}

const _kSides = ['top', 'right', 'bottom', 'left'];

/// Pinned Jaspr div is a public wrapper. Observe its already-built sole output;
/// this never invokes build or treats the wrapper as a DomComponent.
DomElement requireWebMeasurementDivOutput(Element wrapper, div declaration) {
  final output = wrapper.slot.target;
  if (!identical(wrapper.component, declaration) ||
      output is! DomElement ||
      !identical(_single(wrapper), output)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_DIV_OUTPUT_CHANGED');
  }
  final input = output.component;
  if (input.tag != 'div' ||
      input.id != declaration.id ||
      input.classes != declaration.classes ||
      !identical(input.styles, declaration.styles) ||
      !identical(input.attributes, declaration.attributes) ||
      !identical(input.events, declaration.events) ||
      !identical(input.children, declaration.children)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_DIV_FORWARDING_CHANGED');
  }
  return output;
}

Element _single(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_MEASUREMENT_FRAME_SINGLE_DECLARED_EDGE_REQUIRED');
  }
  return children.single;
}

List<web.Node> _children(web.Element node) => [
  for (var i = 0; i < node.childNodes.length; i++) node.childNodes.item(i)!,
];

bool _identities(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

void _requireOwnDeclaration(DomComponent declaration, web.Element node) {
  final expected = {
    'id': ?declaration.id,
    if (declaration.classes?.isNotEmpty == true) 'class': declaration.classes!,
    if (declaration.styles?.properties.isNotEmpty == true)
      'style': declaration.styles!.properties.entries
          .map((p) => '${p.key}: ${p.value}')
          .join('; '),
    ...?declaration.attributes,
  };
  final actual = {
    for (var i = 0; i < node.attributes.length; i++)
      node.attributes.item(i)!.name: node.attributes.item(i)!.value,
  };
  if (declaration.tag != node.localName ||
      expected.length != actual.length ||
      expected.entries.any((p) => actual[p.key] != p.value)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_OWN_DECLARATION_CHANGED');
  }
}

double _px(String value) {
  if (!RegExp(r'^-?(?:\d+(?:\.\d*)?|\.\d+)px$').hasMatch(value)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_ACTUAL_PX_REQUIRED');
  }
  final number = double.parse(value.substring(0, value.length - 2));
  if (!number.isFinite) {
    throw StateError('DOCS_MEASUREMENT_FRAME_FINITE_VALUE_REQUIRED');
  }
  return number;
}

Map<String, Object?> _rect(web.Element node) {
  final r = node.getBoundingClientRect();
  final values = [r.x, r.y, r.width, r.height];
  if (values.any((v) => !v.isFinite)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_FINITE_RECT_REQUIRED');
  }
  return {'x': r.x, 'y': r.y, 'width': r.width, 'height': r.height};
}
