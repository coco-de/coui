import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:docs_site/components/docs_preview_blocks.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart' as markdown;

import '../model/matrix_entry.dart';
import 'docs_original_variant_row_factory.dart';

/// An opt-in call to the normal site's factory with its original AST node.
/// The legacy scene reference deliberately does not acquire a body field.
final class DocsNormalVariantRowSource {
  DocsNormalVariantRowSource._(
    this.scene,
    this._file,
    this._markdown,
    this.node,
  ) : _sceneInput = jsonEncode(scene.toJson()),
      _input = jsonEncode(_nodeValue(node)),
      _orderedInput = jsonEncode(originalVariantRowNodeJson(node)),
      _held = _nodeObjects(node);

  factory DocsNormalVariantRowSource.read(MatrixEntry entry, DocsScene scene) {
    if (scene.tag != 'VariantRow' ||
        scene.reference != entry.variant ||
        scene.origins.length != 1 ||
        !RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(entry.component)) {
      throw StateError(
        'One original normal VariantRow occurrence is required.',
      );
    }
    final file = File(
      '${findRepoRoot().path}/docs_core/content/components/${entry.component}.md',
    );
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw StateError('Original normal VariantRow source must be regular.');
    }
    final source = file.readAsStringSync();
    final declared = visibleDocsScenes(source, sourcePath: file.path).where(
      (candidate) => candidate.reference == scene.reference,
    );
    if (declared.length != 1 ||
        jsonEncode(declared.single.toJson()) != jsonEncode(scene.toJson())) {
      throw StateError('The original normal VariantRow source changed.');
    }
    final page = markdown.Page(
      path: file.path.replaceAll(r'\', '/'),
      url: '/',
      content: source,
      config: const markdown.PageConfig(parsers: [markdown.MarkdownParser()]),
      loader: markdown.MemoryLoader(pages: []),
    )..parseFrontmatter();
    final matches = <markdown.ElementNode>[];
    void visit(List<markdown.Node> nodes, String path) {
      for (final (index, child) in nodes.indexed) {
        if (child is! markdown.ElementNode) continue;
        final origin = '$path:${child.tag}[$index]';
        if (origin == scene.origins.single && child.tag == 'VariantRow') {
          matches.add(child);
        }
        visit(child.children ?? const [], origin);
      }
    }

    visit(page.parseNodes(), file.path);
    if (matches.length != 1 ||
        jsonEncode(_sorted(matches.single.attributes)) !=
            jsonEncode(_sorted(scene.attributes))) {
      throw StateError('The retained original VariantRow node is required.');
    }
    // The selected original paragraphs need only NodesBuilder's normal HTML
    // branch. Rich/custom bodies need the site's full Page context: do not
    // substitute a reduced body renderer for them in this opt-in path.
    for (final child in matches.single.children ?? const <markdown.Node>[]) {
      if (child is markdown.TextNode) continue;
      if (child is! markdown.ElementNode ||
          child.tag != 'p' ||
          child.attributes.isNotEmpty ||
          (child.children ?? const <markdown.Node>[]).any(
            (item) => item is! markdown.TextNode,
          )) {
        throw StateError('A richer normal VariantRow body is unsupported.');
      }
    }
    return DocsNormalVariantRowSource._(scene, file, source, matches.single);
  }

  final DocsScene scene;
  final File _file;
  final String _markdown;
  final markdown.ElementNode node;
  final String _sceneInput;
  final String _input;
  final String _orderedInput;
  final List<Object> _held;
  Component? _result;
  bool _attempted = false;

  /// Exactly one real DocsPreviewBlocks.create call; no shadow wrapper build.
  Component build() {
    requireCurrent();
    if (_attempted) throw StateError('The normal factory is one-shot.');
    _attempted = true;
    final returned = DocsPreviewBlocks().create(
      node,
      const markdown.NodesBuilder([]),
    );
    if (returned == null) throw StateError('The normal factory returned null.');
    _result = returned;
    requireCurrent();
    return returned;
  }

  void requireCurrent({Component? result}) {
    final now = _nodeObjects(node);
    if (FileSystemEntity.typeSync(_file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        jsonEncode(scene.toJson()) != _sceneInput ||
        _file.readAsStringSync() != _markdown ||
        jsonEncode(_nodeValue(node)) != _input ||
        jsonEncode(originalVariantRowNodeJson(node)) != _orderedInput ||
        now.length != _held.length ||
        now.indexed.any((item) => !identical(item.$2, _held[item.$1])) ||
        (result != null && !identical(result, _result))) {
      throw StateError('The retained normal VariantRow input/return changed.');
    }
  }

  /// Separate literal transport.
  /// The existing sorted SSR witness stays unchanged.
  Map<String, Object?> toOriginalClientJson() {
    requireCurrent();
    return {
      'origin': scene.origins.single,
      'node': originalVariantRowNodeJson(node),
    };
  }

  Map<String, Object?> toJson() {
    requireCurrent();
    return {'origin': scene.origins.single, 'node': _nodeValue(node)};
  }
}

/// This opt-in selector names the stage inside the actual normal wrapper.
/// The original MatrixEntry/ProbeSpec, fields and default selector stay intact.
String docsNormalVariantRowSelector(MatrixEntry entry) =>
    '[data-parity-key="${entry.key}"] '
    '[data-docs-scene="${entry.variant}"] > .content > '
    '.docs-variant-row > .docs-stage';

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
  _ => throw StateError('An original unbuilt Markdown node is required.'),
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
