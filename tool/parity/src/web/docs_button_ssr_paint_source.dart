import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr/dom.dart' show a, div, figure;
import 'package:jaspr/server.dart';

import '../model/box_observation_source_spec.dart';
import '../model/matrix_entry.dart';

const _kKind = 'canonical-ssr-docs-button-paint-root-v1';
const _kNamespace = 'http://www.w3.org/1999/xhtml';
const _kUnproved = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

/// Passive correspondence from an original SSR Button return to its own root.
/// It never builds, resolves, renders or reads private State or slot content.
final class DocsSsrButtonPaintSource {
  DocsSsrButtonPaintSource.record({
    required this.entry,
    required this.scene,
    required Component originalRegistryResult,
    required div originalCapture,
  }) : _registry = originalRegistryResult,
       _capture = originalCapture {
    _source = _inputs();
  }

  final MatrixEntry entry;
  final DocsScene scene;
  final Component _registry;
  final div _capture;
  late final _Inputs _source;
  Element? _root;
  _Read? _observed;
  String? _completed;
  bool _failed = false;

  /// Called only from the existing renderer's one actual mounted-root hook.
  void observe(Element root) => _guard(() {
    if (_observed != null) throw _changed('one actual observation');
    final before = _read(root);
    final after = _read(root);
    if (!before.same(after)) {
      throw _changed('unchanged actual root observation');
    }
    _root = root;
    _observed = before;
  });

  /// Receives the capture parsed from the SAME old frame body's completion.
  /// The caller must complete the original strict frame receipt first.
  void completeWithSerializedCapture(
    html.Element capture, {
    required Map<String, Object?> frameSource,
  }) => _guard(() {
    final root = _root;
    final observed = _observed;
    if (root == null || observed == null || _completed != null) {
      throw _changed('one completion after mounted observation');
    }
    final current = _read(root);
    if (!observed.same(current)) throw _changed('retained original root');
    final frameKind = scene.tag == 'SizeSpec'
        ? 'canonical-ssr-docs-size-preview-v1'
        : 'canonical-ssr-documentation-frame-v1';
    if (frameSource['kind'] != frameKind ||
        frameSource['entryKey'] != entry.key ||
        frameSource['currentRaw'] is! Map ||
        capture.attributes['data-parity-key'] != entry.key) {
      throw _changed('same completed original frame source');
    }
    // Normal body projection: capture -> host -> section -> registry -> frame.
    // The old frame completion has already checked this entire authored route.
    var frame = capture;
    for (var depth = 0; depth < 4; depth++) {
      if (frame.children.isEmpty) throw _changed('completed original frame');
      frame = frame.children[0];
    }
    if (frame.localName != current.frameTag ||
        !_sameMap(_attributes(frame), current.frameAttributes)) {
      throw _changed('original frame declaration in actual body');
    }
    final used = <html.Element>{};
    for (final row in current.rows) {
      var node = frame;
      for (final index in row['pathFromFrame']! as List<int>) {
        if (index >= node.children.length) {
          throw _changed('complete declared root roster');
        }
        node = node.children[index];
      }
      final ownRoot = row['root']! as Map<String, Object?>;
      if (!used.add(node) ||
          node.namespaceUri != ownRoot['namespaceURI'] ||
          node.localName != ownRoot['localName'] ||
          !_sameMap(_attributes(node), ownRoot['attributes']! as Map)) {
        throw _changed('typed own root in the actual original body');
      }
    }
    final after = _read(root);
    if (!current.same(after)) throw _changed('root through body completion');
    _completed = jsonEncode({
      'kind': _kKind,
      'entryKey': entry.key,
      'sceneTag': scene.tag,
      'sceneReference': scene.reference,
      'logicalUnitId': _logicalUnitId,
      'frameKind': frameKind,
      'currentFrameRaw': frameSource['currentRaw'],
      'roots': current.rows,
      'suppliedInteriorsRead': false,
      'liveClientElementIdentityProved': false,
      ..._kUnproved,
    });
  });

  /// Copied completed data only; no surviving client Element is represented.
  Map<String, Object?> get completed {
    if (_failed || _completed == null) {
      throw _changed('successful original body completion');
    }
    return (jsonDecode(_completed!) as Map).cast<String, Object?>();
  }

  /// An observed failure in the original frame also closes this companion.
  void retire() => _failed = true;

  String get _logicalUnitId => scene.tag == 'SizeSpec'
      ? BoxObservationSourceSpec.docsSizePreview.logicalUnitId
      : BoxObservationSourceSpec.wholeDocCard.logicalUnitId;

  void _guard(void Function() action) {
    if (_failed) throw _changed('retired observer');
    try {
      action();
    } on Object {
      _failed = true;
      rethrow;
    }
  }

  _Inputs _inputs() {
    if (!const {'SizeSpec', 'Card'}.contains(scene.tag) ||
        entry.component != 'button' ||
        scene.attributes['component'] != 'button' ||
        scene.reference != entry.variant ||
        entry.probes.length != 1 ||
        entry.probes.single.role != 'root' ||
        entry.probes.single.boxObservationSource?.logicalUnitId !=
            _logicalUnitId ||
        _capture.attributes?['data-parity-key'] != entry.key ||
        _registry.runtimeType != div) {
      throw _changed('original Button SizeSpec or Card root tuple');
    }
    final held = <Object?>[
      entry,
      scene,
      scene.attributes,
      _registry,
      _capture,
      _capture.children,
      ..._capture.children,
    ];
    final registryChildren = _children(_registry, held);
    final roles = <_Role>[];
    late final Component frame;
    if (scene.tag == 'SizeSpec') {
      if (registryChildren.length != 2) throw _changed('preview and table');
      frame = registryChildren[0];
      if (frame.runtimeType != div) throw _changed('normal size frame');
      final figures = _children(frame, held);
      if (figures.length != 6) throw _changed('all six original size rows');
      for (final (index, row) in figures.indexed) {
        if (row.runtimeType != figure) throw _changed('original size figure');
        final parts = _children(row, held);
        if (parts.length != 2) throw _changed('preview then caption');
        roles.add(_role('size-row:$index.preview', [index, 0], row, parts[0]));
      }
    } else {
      if (registryChildren.length != 1) throw _changed('one original Card');
      frame = registryChildren.single;
      final cardChildren = _children(frame, held);
      if (cardChildren.isEmpty || cardChildren[0].runtimeType != div) {
        throw _changed('original preview Card stage');
      }
      final stage = cardChildren[0];
      final preview = _children(stage, held);
      if (preview.length != 1) throw _changed('one original Card preview');
      roles.add(_role('card-preview', [0, 0], stage, preview.single));
    }
    final buttons = Set<Component>.identity();
    for (final role in roles) {
      if (!buttons.add(role.button)) {
        throw _changed('distinct original returns');
      }
      final b = role.button;
      held.addAll([
        b,
        b.key,
        b.variant,
        b.size,
        b.shape,
        b.role,
        b.child,
        b.leading,
        b.trailing,
        b.onPressed,
        b.enabled,
        b.href,
        b.external,
        b.buttonStyle,
        b.alignment,
        b.marginAlignment,
        b.expanded,
        b.focusNode,
        b.statesController,
        b.disableTransition,
        b.disableFocusOutline,
        b.disableHoverEffect,
        b.enableFeedback,
        b.onFocus,
        b.onHover,
        b.onTapDown,
        b.onTapUp,
        b.onTapCancel,
        b.onSecondaryTapDown,
        b.onSecondaryTapUp,
        b.onSecondaryTapCancel,
        b.onTertiaryTapDown,
        b.onTertiaryTapUp,
        b.onTertiaryTapCancel,
        b.onLongPressStart,
        b.onLongPressUp,
        b.onLongPressMoveUpdate,
        b.onLongPressEnd,
        b.onSecondaryLongPress,
        b.onTertiaryLongPress,
        b.classes,
        b.css,
        b.id,
        b.userAttributes,
        b.eventHandlers,
      ]);
    }
    return _Inputs(
      frame,
      roles,
      held,
      jsonEncode({
        'entry': entry.toJson(),
        'scene': scene.toJson(),
        'buttons': [
          for (final r in roles)
            {
              ..._buttonData(r.button),
              'userAttributes': r.button.userAttributes,
              'css': r.button.css?.properties,
            },
        ],
      }),
    );
  }

  _Read _read(Element root) {
    final inputs = _inputs();
    if (!_source.same(inputs)) throw _changed('original declarations retained');
    final held = <Object?>[...inputs.held];
    final capture = _identity(root, _capture);
    final registry = _identity(capture, _registry);
    final registryChildren = _ordered(registry, _registry, held);
    if (registryChildren.isEmpty ||
        !identical(registryChildren[0].component, inputs.frame)) {
      throw _changed('original frame return edge');
    }
    final frame = registryChildren[0];
    final frameRoot = _dom(frame, held);
    final frameChildren = _ordered(frame, inputs.frame, held);
    final rows = <Map<String, Object?>>[];
    final used = Set<MarkupRenderElement>.identity();
    for (final role in inputs.roles) {
      final parent = frameChildren[role.path[0]];
      if (!identical(parent.component, role.parent)) {
        throw _changed('original declared preview parent');
      }
      final children = _ordered(parent, role.parent, held);
      if (children.isEmpty || !identical(children[0].component, role.button)) {
        throw _changed('exact originally declared preview occurrence');
      }
      final element = children[0];
      final ownRoot = _dom(element, held, opaque: true);
      if (!used.add(ownRoot.render) ||
          ownRoot.input.tag != role.button.tag ||
          !const {'button', 'a'}.contains(ownRoot.input.tag)) {
        throw _changed('one original own Button DOM root');
      }
      rows.add({
        'role': role.name,
        'pathFromFrame': role.path,
        'button': _buttonData(role.button),
        'root': {
          'nodeType': 1,
          'namespaceURI': _kNamespace,
          'localName': ownRoot.input.tag,
          'attributes': ownRoot.attributes,
        },
      });
    }
    return _Read(held, rows, frameRoot.input.tag, frameRoot.attributes);
  }
}

// These two searches stop at the exact capture/registry return. Descendants of
// that return, including supplied Button contents, are never searched.
Element _identity(Element root, Component original) {
  final matches = <Element>[];
  void visit(Element element) {
    if (identical(element.component, original)) {
      matches.add(element);
      return;
    }
    element.visitChildren(visit);
  }

  visit(root);
  if (matches.length != 1) throw _changed('one original source occurrence');
  return matches.single;
}

final class _Role {
  const _Role(this.name, this.path, this.parent, this.button);
  final String name;
  final List<int> path;
  final Component parent;
  final coui.Button button;
}

_Role _role(String name, List<int> path, Component parent, Component button) {
  if (button.runtimeType != coui.Button) {
    throw _changed('exact original public Button return');
  }
  return _Role(name, path, parent, button as coui.Button);
}

List<Component> _children(Component component, List<Object?> held) {
  final children = switch (component) {
    final div c => c.children,
    final figure c => c.children,
    final a c => c.children,
    _ => throw _changed('original public declaration children'),
  };
  held.addAll([component, children, ...children]);
  return children;
}

Map<String, Object?> _buttonData(coui.Button b) => {
  'variant': b.variant.name,
  'size': b.size.name,
  'shape': b.shape.name,
  'tag': b.tag,
  'expanded': b.expanded,
  'enabled': b.enabled,
  'href': b.href,
  'external': b.external,
};

({
  DomComponent input,
  MarkupRenderElement render,
  Map<String, String> attributes,
})
_dom(
  Element element,
  List<Object?> held, {
  bool opaque = false,
}) {
  final target = element.slot.target;
  if (!element.mounted ||
      target == null ||
      !target.mounted ||
      target.component is! DomComponent ||
      target.renderObject is! MarkupRenderElement) {
    throw _changed('one actual public DOM render target');
  }
  final input = target.component as DomComponent;
  final render = target.renderObject as MarkupRenderElement;
  if (input.tag != render.tag ||
      input.id != render.id ||
      input.classes != render.classes ||
      !_sameMap(input.styles?.properties ?? {}, render.styles ?? {}) ||
      !_sameMap(input.attributes ?? {}, render.attributes ?? {})) {
    throw _changed('actual returned DOM declaration and render fields');
  }
  final seen = Set<Element>.identity();
  Element? current = target;
  while (true) {
    final e = current;
    if (e == null || !e.mounted || !seen.add(e)) {
      throw _changed('public target-to-original parent path');
    }
    held.addAll([e, e.component, e.parent]);
    if (identical(e, element)) break;
    current = e.parent;
  }
  held.addAll([
    element.slot,
    target,
    input,
    render,
    render.parent,
    input.styles,
    input.attributes,
    input.events,
    render.attributes,
    if (!opaque) ...[input.children, ...?input.children, ...render.children],
    for (final event
        in input.events?.entries ?? <MapEntry<String, EventCallback>>[]) ...[
      event.key,
      event.value,
    ],
  ]);
  final attributes = <String, String>{
    if (render.id != null) 'id': render.id!,
    if (render.classes?.isNotEmpty == true) 'class': render.classes!,
    if (render.styles?.isNotEmpty == true)
      'style': render.styles!.entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; '),
  };
  for (final attr
      in render.attributes?.entries ?? <MapEntry<String, String>>[]) {
    if (attributes.containsKey(attr.key)) {
      throw _changed('unambiguous own attrs');
    }
    attributes[attr.key] = attr.value;
  }
  return (input: input, render: render, attributes: attributes);
}

List<Element> _ordered(
  Element parent,
  Component declaration,
  List<Object?> held,
) {
  final own = _dom(parent, held);
  final declared = _children(declaration, held);
  if (!identical(own.input.children, declared)) {
    throw _changed('normal public child forwarding');
  }
  final target = parent.slot.target!;
  final children = <Element>[];
  target.visitChildren(children.add);
  final renders = own.render.children.toList();
  if (children.length != declared.length || renders.length != children.length) {
    throw _changed('complete original child/render roster');
  }
  for (final (index, child) in children.indexed) {
    final render = child.slot.target?.renderObject;
    if (!identical(child.component, declared[index]) ||
        !identical(child.parent, target) ||
        !identical(render, renders[index]) ||
        !identical(renders[index].parent, own.render)) {
      throw _changed('exact original public child and render edge');
    }
    held.addAll([child, child.component, child.parent, child.slot, render]);
  }
  return children;
}

final class _Inputs {
  const _Inputs(this.frame, this.roles, this.held, this.literal);
  final Component frame;
  final List<_Role> roles;
  final List<Object?> held;
  final String literal;
  bool same(_Inputs other) =>
      identical(frame, other.frame) &&
      literal == other.literal &&
      _identicalList(held, other.held);
}

final class _Read {
  _Read(this.held, this.rows, this.frameTag, this.frameAttributes)
    : literal = jsonEncode([rows, frameTag, frameAttributes]);
  final List<Object?> held;
  final List<Map<String, Object?>> rows;
  final String frameTag;
  final Map<String, String> frameAttributes;
  final String literal;
  bool same(_Read other) =>
      literal == other.literal && _identicalList(held, other.held);
}

bool _identicalList(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((e) => identical(e.$2, b[e.$1]));
bool _sameMap(Map<Object?, Object?> a, Map<Object?, Object?> b) =>
    a.length == b.length &&
    a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);
Map<String, String> _attributes(html.Element e) => {
  for (final a in e.attributes.entries) a.key.toString(): a.value,
};
StateError _changed(String detail) =>
    StateError('DOCS_SSR_BUTTON_PAINT: $detail');
