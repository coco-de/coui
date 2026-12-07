import 'package:jaspr/jaspr.dart';

/// An internal normal renderer command for one actual owner source lifetime.
/// Null removes only the owned override and restores the authored channel.
class SurfaceDomPatch {
  const SurfaceDomPatch({
    required this.sourceEpoch,
    this.generatedId,
    this.styleText,
  });

  final Object sourceEpoch;
  final String? generatedId;
  final String? styleText;
}

/// A completed normal declaration commit, not a browser or raster frame ID.
class SurfaceDomCommitAck {
  const SurfaceDomCommitAck({
    required this.sourceEpoch,
    required this.sequence,
    required this.declaration,
    required this.element,
    required this.render,
    required this.requireCurrent,
    required this.actualAttributes,
  });

  final Object sourceEpoch;
  final int sequence;
  final DomComponent declaration;
  final DomElement element;
  final RenderObject render;
  final void Function() requireCurrent;
  // Actual post-commit DOM conditions, not declaration/source authentication.
  final Map<String, String> actualAttributes;
}

typedef SurfaceDomCommitter =
    Future<SurfaceDomCommitAck> Function(
      SurfaceDomPatch patch,
    );
