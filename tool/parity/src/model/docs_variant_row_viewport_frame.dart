import 'dart:convert';

import 'docs_normal_capture_context.dart';
import 'docs_surface_capture_request.dart';

/// A predeclared capture quantity, never a shared-frame or source authority.
/// The ordinary VariantRow scene, layout and selected-root policy are retained.
final class DocsVariantRowViewportFrameSpec {
  const DocsVariantRowViewportFrameSpec._();

  static const originalNormalV1 = DocsVariantRowViewportFrameSpec._();
  static const quantity = 'variant-row-whole-viewport-frame-v1';
  static const maximumWireBytes = 16777216;
  static const unproved = <String, Object?>{
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
    'pairEligible': false,
  };

  factory DocsVariantRowViewportFrameSpec.fromJson(Object? value) {
    final raw = _object(value);
    final frame = _object(raw['frame']);
    if (raw['schemaVersion'] is! int ||
        frame.values.any((value) => value is! int) ||
        docsSurfaceJsonSha256(raw) !=
            docsSurfaceJsonSha256(originalNormalV1.toJson())) {
      throw const FormatException('Unknown whole-viewport frame declaration.');
    }
    return originalNormalV1;
  }

  factory DocsVariantRowViewportFrameSpec.fromLiteral(String literal) =>
      DocsVariantRowViewportFrameSpec.fromJson(jsonDecode(literal));

  int get width => DocsNormalCaptureProfile.originalVariantRowV1.logicalWidth;
  int get height => DocsNormalCaptureProfile.originalVariantRowV1.logicalHeight;
  int get pixelRatio => 1;
  String get sha256 => docsSurfaceJsonSha256(toJson());

  void requireRequest(DocsSurfaceCaptureRequest request) {
    if (!identical(
      DocsNormalCaptureProfile.fromRequest(request),
      DocsNormalCaptureProfile.originalVariantRowV1,
    )) {
      throw const FormatException('Original normal frame profile required.');
    }
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'quantityId': quantity,
    'profile': DocsNormalCaptureProfile.profileName,
    'frame': {
      'x': 0,
      'y': 0,
      'width': width,
      'height': height,
      'pixelRatio': 1,
    },
    'layoutPolicy': 'retain-original-normal-stage-and-host',
    'coordinateSpace': 'actual-viewport-origin',
    'extent': 'finite-viewport-only',
    ...unproved,
  };
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map<Object?, Object?> ||
      value.keys.any((key) => key is! String)) {
    throw const FormatException('Whole-viewport frame object required.');
  }
  return Map<String, Object?>.from(value);
}
