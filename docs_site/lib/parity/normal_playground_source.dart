/// Original document input and one normal factory operation for the separate
/// embedded capture entry. This is not the reduced renderWebScene fixture.
library;

import 'dart:convert';

import 'package:coui_web/coui_web.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr_content/jaspr_content.dart' as markdown;

import '../components/docs_playground.dart';
import '../components/docs_preview_blocks.dart';

final class NormalPlaygroundSource {
  NormalPlaygroundSource._(this.payload, this.scene, this.node)
      : _payloadBytes = jsonEncode(payload),
        _sceneBytes = jsonEncode(scene.toJson()),
        _nodeBytes = jsonEncode(_nodeValue(node)),
        _nodeReferences = _nodeObjects(node);

  factory NormalPlaygroundSource.parse(String payloadJson) {
    final payload = (jsonDecode(payloadJson) as Map).cast<String, Object?>();
    final descriptor = (payload['descriptor']! as Map).cast<String, Object?>();
    final scene = DocsScene.fromJson((payload['scene']! as Map).cast());
    final source = payload['markdown']! as String;
    final path = payload['sourcePath']! as String;
    final width = payload['captureAvailableWidthPx'];
    final component = descriptor['component'];
    if (scene.tag != 'Playground' ||
        scene.origins.length != 1 ||
        scene.reference != descriptor['variant'] ||
        descriptor['key'] != payload['entryKey'] ||
        descriptor['theme'] != 'light' ||
        descriptor['surfaceStyle'] != 'defaultStyle' ||
        payload['probeRole'] != 'root' ||
        component is! String || scene.selections.length != 1 ||
        scene.selections.single.component != component ||
        path != 'docs_core/content/components/$component.md' ||
        descriptor['key'] != '$component-${scene.reference}-light-defaultStyle' ||
        width is! int || width <= 0) {
      throw StateError('One original normal Playground root is required.');
    }
    final declared = visibleDocsScenes(source, sourcePath: path).where(
      (candidate) => candidate.reference == scene.reference,
    );
    if (declared.length != 1 ||
        jsonEncode(declared.single.toJson()) != jsonEncode(scene.toJson())) {
      throw StateError('The original Playground document/scene changed.');
    }
    final parsed = parseOriginalDocsScenePage(source, sourcePath: path);
    final matches = <markdown.ElementNode>[];
    void visit(List<markdown.Node> nodes, String parent) {
      for (final (index, child) in nodes.indexed) {
        if (child is! markdown.ElementNode) continue;
        final origin = '$parent:${child.tag}[$index]';
        if (origin == scene.origins.single && child.tag == 'Playground') {
          matches.add(child);
        }
        visit(child.children ?? const [], origin);
      }
    }

    visit(parsed.nodes, path);
    if (matches.length != 1 ||
        jsonEncode(_sorted(matches.single.attributes)) !=
            jsonEncode(_sorted(scene.attributes))) {
      throw StateError('The retained original Playground node is required.');
    }
    return NormalPlaygroundSource._(payload, scene, matches.single);
  }

  final Map<String, Object?> payload;
  final DocsScene scene;
  final markdown.ElementNode node;
  final String _payloadBytes;
  final String _sceneBytes;
  final String _nodeBytes;
  final List<Object> _nodeReferences;
  DocsPlayground? _returned;
  bool _attempted = false;

  String get entryKey => payload['entryKey']! as String;
  int get captureAvailableWidthPx => payload['captureAvailableWidthPx']! as int;
  int get factoryCalls => _attempted ? 1 : 0;

  /// Exactly one original DocsPreviewBlocks.create, with the original AST.
  DocsPlayground build() {
    requireCurrent();
    if (_attempted) throw StateError('The normal Playground factory is one-shot.');
    _attempted = true;
    final returned = DocsPreviewBlocks().create(node, const markdown.NodesBuilder([]));
    if (returned is! DocsPlayground ||
        returned.component != node.attributes['component'] || returned.panelId.isEmpty) {
      throw StateError('The original DocsPlayground return is required.');
    }
    _returned = returned;
    requireCurrent(result: returned);
    return returned;
  }

  void requireCurrent({DocsPlayground? result}) {
    final now = _nodeObjects(node);
    if (jsonEncode(payload) != _payloadBytes ||
        jsonEncode(scene.toJson()) != _sceneBytes ||
        jsonEncode(_nodeValue(node)) != _nodeBytes ||
        now.length != _nodeReferences.length ||
        now.indexed.any((entry) => !identical(entry.$2, _nodeReferences[entry.$1])) ||
        (result != null && !identical(result, _returned))) {
      throw StateError('The original normal Playground input/return changed.');
    }
  }

  Map<String, Object?> inputFacts() {
    requireCurrent();
    return {
      'entryKey': entryKey,
      'sceneReference': scene.reference,
      'origin': scene.origins.single,
      'originalNode': _nodeValue(node),
      'factoryCalls': factoryCalls,
    };
  }
}

Map<String, String> _sorted(Map<String, String> values) => {
  for (final key in values.keys.toList()..sort()) key: values[key]!,
};
Map<String, Object?> _nodeValue(markdown.Node node) => switch (node) {
  markdown.TextNode() => {'text': node.text, 'raw': node.raw},
  markdown.ElementNode() => {
    'tag': node.tag,
    'attributes': _sorted(node.attributes),
    'children': node.children?.map(_nodeValue).toList(),
  },
  _ => throw StateError('An unbuilt original Markdown node is required.'),
};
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
