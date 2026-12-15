import 'dart:convert';

import 'package:coui_web/coui_web.dart' show Component;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_site/components/docs_preview_blocks.dart';
import 'package:jaspr_content/jaspr_content.dart' as markdown;

import '../model/docs_surface_capture_request.dart' show docsSurfaceJsonSha256;

/// The existing original-node payload shape, retaining attribute insertion
/// order, null versus empty children and text/raw literals. Server object
/// identity is not transported. Decoded live node identities are held
/// separately
/// before the normal factory call and throughout its currentness checks.
/// This is metadata, never source or shared-case authentication.
Map<String, Object?> originalVariantRowNodeJson(markdown.Node node) =>
    switch (node) {
      markdown.TextNode() => {'text': node.text, 'raw': node.raw},
      markdown.ElementNode() => {
        'tag': node.tag,
        'attributes': {
          for (final entry in node.attributes.entries) entry.key: entry.value,
        },
        'children': node.children?.map(originalVariantRowNodeJson).toList(),
      },
      _ => throw const FormatException(
        'An original unbuilt Markdown node is required.',
      ),
    };

/// Client-side use of exactly one normal DocsPreviewBlocks.create return.
/// The server read of the original AST supplies this closed payload; no body,
/// expected style or compact-stage fixture is synthesized from a selection.
final class DocsOriginalVariantRowFactory {
  DocsOriginalVariantRowFactory._(
    this._config,
    this._payload,
    this.scene,
    this.node,
  ) : _payloadLiteral = jsonEncode(_payload),
      _nodeLiteral = jsonEncode(originalVariantRowNodeJson(node)),
      _sceneLiteral = jsonEncode(scene.toJson()),
      _held = _nodeObjects(node);

  factory DocsOriginalVariantRowFactory.fromConfig(
    Map<String, Object?> config,
    DocsScene scene,
  ) {
    final value = config['normalOriginalVariantRowInput'];
    if (value is! Map ||
        value.length != 2 ||
        !value.containsKey('origin') ||
        !value.containsKey('node') ||
        scene.tag != 'VariantRow' ||
        scene.reference != 'docs-v2-daf0078dab52b7a9b88d2e26e188ae75' ||
        scene.attributes['component'] != 'button' ||
        scene.attributes['name'] != 'primary' ||
        scene.origins.length != 1 ||
        value['origin'] != scene.origins.single) {
      throw const FormatException(
        'Closed original primary VariantRow AST required.',
      );
    }
    final node = _decodeNode(value['node']);
    if (node is! markdown.ElementNode ||
        node.tag != 'VariantRow' ||
        docsSurfaceJsonSha256(node.attributes) !=
            docsSurfaceJsonSha256(scene.attributes) ||
        jsonEncode(originalVariantRowNodeJson(node)) !=
            jsonEncode(value['node'])) {
      throw const FormatException(
        'Original VariantRow node roundtrip changed.',
      );
    }
    // Match the already-supported normal source reader. Rich/custom Markdown
    // requires its original Page context and remains explicitly unsupported.
    for (final child in node.children ?? const <markdown.Node>[]) {
      if (child is markdown.TextNode) {
        continue;
      }
      if (child is! markdown.ElementNode ||
          child.tag != 'p' ||
          child.attributes.isNotEmpty ||
          (child.children ?? const <markdown.Node>[]).any(
            (item) => item is! markdown.TextNode,
          )) {
        throw const FormatException(
          'The original richer VariantRow body is unsupported.',
        );
      }
    }
    return DocsOriginalVariantRowFactory._(config, value, scene, node);
  }

  final Map<String, Object?> _config;
  final Map<Object?, Object?> _payload;
  final DocsScene scene;
  final markdown.ElementNode node;
  final String _payloadLiteral;
  final String _nodeLiteral;
  final String _sceneLiteral;
  final List<Object> _held;
  DocsScene? _actualScene;
  Component? _result;
  bool _attempted = false;
  bool _retired = false;

  Component build(DocsScene actualScene) {
    try {
      requireCurrent();
      if (_attempted || jsonEncode(actualScene.toJson()) != _sceneLiteral) {
        throw StateError('DOCS_ORIGINAL_VARIANT_FACTORY_ONE_SHOT');
      }
      _attempted = true;
      _actualScene = actualScene;
      final result = DocsPreviewBlocks().create(
        node,
        const markdown.NodesBuilder([]),
      );
      if (result == null) {
        throw StateError('DOCS_ORIGINAL_VARIANT_FACTORY_NULL');
      }
      _result = result;
      requireCurrent(result: result, actualScene: actualScene);
      return result;
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  void requireCurrent({Component? result, DocsScene? actualScene}) {
    try {
      final now = _nodeObjects(node);
      if (_retired ||
          !identical(_config['normalOriginalVariantRowInput'], _payload) ||
          jsonEncode(_payload) != _payloadLiteral ||
          jsonEncode(originalVariantRowNodeJson(node)) != _nodeLiteral ||
          jsonEncode(scene.toJson()) != _sceneLiteral ||
          now.length != _held.length ||
          now.indexed.any((item) => !identical(item.$2, _held[item.$1])) ||
          (result != null && !identical(result, _result)) ||
          (actualScene != null && !identical(actualScene, _actualScene)) ||
          (_actualScene != null &&
              jsonEncode(_actualScene!.toJson()) != _sceneLiteral)) {
        throw StateError('DOCS_ORIGINAL_VARIANT_FACTORY_CHANGED');
      }
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  void close() => _retired = true;
}

/// Pure closed node roundtrip for internal transport and model controls only.
markdown.Node originalVariantRowNodeFromJson(Object? value) =>
    _decodeNode(value);

markdown.Node _decodeNode(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Original Markdown node object required.');
  }
  if (value.containsKey('text')) {
    if (value.length != 2 ||
        !value.containsKey('raw') ||
        value['text'] is! String ||
        value['raw'] is! bool) {
      throw const FormatException('Original text/raw literal required.');
    }
    return markdown.TextNode(
      value['text']! as String,
      raw: value['raw']! as bool,
    );
  }
  if (value.length != 3 ||
      !value.containsKey('tag') ||
      !value.containsKey('attributes') ||
      !value.containsKey('children') ||
      value['tag'] is! String ||
      value['attributes'] is! Map ||
      (value['children'] != null && value['children'] is! List)) {
    throw const FormatException('Closed original element node required.');
  }
  final attributes = value['attributes']! as Map;
  if (attributes.keys.any((key) => key is! String) ||
      attributes.values.any((item) => item is! String)) {
    throw const FormatException('Original string attributes required.');
  }
  return markdown.ElementNode(
    value['tag']! as String,
    {
      for (final entry in attributes.entries)
        (entry.key as String): entry.value as String,
    },
    (value['children'] as List?)?.map(_decodeNode).toList(),
  );
}

List<Object> _nodeObjects(markdown.Node node) => [
  node,
  if (node is markdown.ElementNode) ...[
    node.attributes,
    if (node.children case final children?) ...[
      children,
      for (final child in children) ..._nodeObjects(child),
    ],
  ],
];
