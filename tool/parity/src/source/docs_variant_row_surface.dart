import 'package:docs_core/internal/preview/scenes.dart';

import '../model/docs_surface_capture_request.dart';
import '../model/docs_variant_row_body.dart';

/// One original VariantRow Button/plain-child semantic entry, without values.
/// The platform must still prove the actual retained public Button/Text roles.
final class DocsVariantRowSurfaceRecipe {
  factory DocsVariantRowSurfaceRecipe({
    required DocsVariantRowBodyCase bodyCase,
    required DocsScene scene,
  }) {
    bodyCase.requireScene(scene);
    final identity = bodyCase.originalRequest.identity.toJson();
    if (identity['quantityId'] != quantity || identity['recipeVersion'] != 1) {
      throw const FormatException(
        'Original selected-surface request required.',
      );
    }
    if (!bodyCase.supportsBody ||
        bodyCase.originalRequest.descriptor['component'] != 'button') {
      throw StateError('DOCS_VARIANT_SURFACE_UNSUPPORTED: original body');
    }
    return DocsVariantRowSurfaceRecipe._(
      bodyCase,
      scene,
      bodyCase.caseSha256,
      bodyCase.originalRequest.sha256,
    );
  }

  DocsVariantRowSurfaceRecipe._(
    this.bodyCase,
    this.scene,
    this._caseSha,
    this._requestSha,
  );

  static const quantity = 'docs-selected-component-surface-v1';
  static const recipe = 'original-variant-row-Button-plainText-v1';
  final DocsVariantRowBodyCase bodyCase;
  final DocsScene scene;
  final String _caseSha;
  final String _requestSha;
  DocsSurfaceCaptureRequest get request => bodyCase.originalRequest;

  void requireFor(DocsVariantRowBodyCase actualCase, DocsScene actualScene) {
    if (!identical(actualCase, bodyCase) || !identical(actualScene, scene)) {
      throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_INPUT');
    }
    bodyCase.requireScene(scene);
    if (!bodyCase.supportsBody ||
        bodyCase.caseSha256 != _caseSha ||
        request.sha256 != _requestSha) {
      throw StateError('DOCS_VARIANT_SURFACE_RECIPE_CHANGED');
    }
  }

  void requireRequest(DocsSurfaceCaptureRequest actual) {
    requireFor(bodyCase, scene);
    if (!identical(actual, request) || actual.sha256 != _requestSha) {
      throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_REQUEST');
    }
  }

  /// Declared binding identity only. These are not source-proof IDs.
  Map<String, Object?> declaration() => {
    'recipe': recipe,
    'key': request.key,
    'requestSha256': _requestSha,
    'bodyCaseSha256': _caseSha,
    'sceneValueSha256': bodyCase.sceneValueSha256,
    'sceneMetadataSha256': bodyCase.sceneMetadataSha256,
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'pairEligible': false,
    'cropCorrespondenceProved': false,
  };
}
