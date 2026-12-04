import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/shared/preview_props.dart' show previewFlag;

/// Closed semantic recipes, selected before observing either engine's values.
enum DocsSurfaceRecipe {
  button,
  badge,
  validationBadge,
  chip,
  outlinedContainer,
  label,
  text,
  textBlock,
}

/// Distinct tool entry paths. Neither kind authenticates source or pairing.
enum DocsCaptureSurfaceEntryKind {
  normalDocumentation,
  authoredMeasurementFrame,
}

/// A semantic target declared before either engine measures a scene.
///
/// Recipes name real normal Playground returns and source-declared subroles.
/// They supply no layout, typography, paint values, replacement UI or key list.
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

  DocsSurfaceRecipe? get recipe {
    final selected = selection;
    if (scene.tag != 'Playground' ||
        selected?.kind != PreviewSelectionKind.props) {
      return null;
    }
    return switch (selected!.component) {
      'button' => DocsSurfaceRecipe.button,
      'badge' => DocsSurfaceRecipe.badge,
      'validation-badge' => DocsSurfaceRecipe.validationBadge,
      'chip' =>
        previewFlag(selected.props, 'pair') ? null : DocsSurfaceRecipe.chip,
      'outlined-container' => DocsSurfaceRecipe.outlinedContainer,
      'label' => DocsSurfaceRecipe.label,
      'text' => DocsSurfaceRecipe.text,
      'text-block' => DocsSurfaceRecipe.textBlock,
      _ => null,
    };
  }

  bool get supportsPlayground => recipe != null;
  bool get supportsButtonPlayground => recipe == DocsSurfaceRecipe.button;
  bool get isTextOnly => const {
    DocsSurfaceRecipe.label,
    DocsSurfaceRecipe.text,
    DocsSurfaceRecipe.textBlock,
  }.contains(recipe);

  /// Unsupported scenes remain in the matrix; this is never an exclusion list.
  String? get unprovedReason {
    if (supportsPlayground) return null;
    if (scene.tag == 'Playground' &&
        selection?.component == 'chip' &&
        selection?.kind == PreviewSelectionKind.props &&
        previewFlag(selection!.props, 'pair')) {
      return 'The normal Chip factory returns a pair, '
          'not one declared component.';
    }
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
      throw StateError(
        'DOCS_CAPTURE_SURFACE_UNPROVED: Button recipe required.',
      );
    }
  }

  void requireSupportedPlayground() {
    requireCurrent(scene);
    if (!supportsPlayground) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: $unprovedReason');
    }
  }
}
