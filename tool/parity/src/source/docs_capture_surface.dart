import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

/// A semantic target declared before either engine measures a scene.
///
/// This first recipe names a real Button returned inside a normal Playground.
/// It supplies no layout, typography, paint values, replacement UI or key list.
final class DocsCaptureSurface {
  DocsCaptureSurface(DocsScene scene, {required this.sourceComponent})
    : scene = scene,
      identity = scene.identity,
      selection = scene.selections.length == 1
          ? scene.selections.single
          : null {
    if (sourceComponent.isEmpty) throw ArgumentError.value(sourceComponent);
  }

  static const quantity = 'docs-selected-component-surface-v1';

  final DocsScene scene;

  /// Original manifest/MD page component, not the selected component's name.
  final String sourceComponent;
  final String identity;
  final PreviewSelection? selection;
  String get sceneValueSha256 =>
      sha256.convert(utf8.encode(identity)).toString();

  bool get supportsButtonPlayground =>
      scene.tag == 'Playground' &&
      selection?.kind == PreviewSelectionKind.props &&
      selection?.component == 'button';

  /// Unsupported scenes remain in the matrix; this is never an exclusion list.
  String? get unprovedReason {
    if (supportsButtonPlayground) return null;
    if (scene.selections.any((s) => s.kind == PreviewSelectionKind.demo)) {
      return 'An opaque demo name has no shared authenticated '
          'case declaration.';
    }
    return 'This scene has no implemented paired semantic-owner recipe.';
  }

  void requireCurrent(DocsScene original) {
    if (!identical(original, scene) || original.identity != identity) {
      throw StateError('DOCS_CAPTURE_SURFACE_SCENE_CHANGED');
    }
  }

  void requireButtonPlayground() {
    requireCurrent(scene);
    if (!supportsButtonPlayground) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: $unprovedReason');
    }
  }
}
