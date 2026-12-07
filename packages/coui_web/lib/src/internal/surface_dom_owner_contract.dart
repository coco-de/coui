import 'package:jaspr/jaspr.dart';

/// An internal normal renderer command for one actual owner source lifetime.
/// Null removes only the owned override and restores the authored channel.
class SurfaceDomPatch {
  /// Creates an internal patch for the retained owner source lifetime.
  const SurfaceDomPatch({
    required this.sourceEpoch,
    this.generatedId,
    this.styleText,
  });

  /// The actual owner source identity to which this patch belongs.
  final Object sourceEpoch;

  /// The owned ID override, or null to restore the authored ID channel.
  final String? generatedId;

  /// The owned style override, or null to restore authored style channels.
  final String? styleText;
}

/// A completed normal declaration commit, not a browser or raster frame ID.
class SurfaceDomCommitAck {
  /// Retains actual public declaration, mount, render and currentness facts.
  const SurfaceDomCommitAck({
    required this.sourceEpoch,
    required this.sequence,
    required this.declaration,
    required this.element,
    required this.render,
    required this.requireCurrent,
    required this.actualAttributes,
  });

  /// The actual owner source identity that submitted the declaration.
  final Object sourceEpoch;

  /// The owner's declaration sequence, not a shared or raster frame ID.
  final int sequence;

  /// The exact normal declaration retained for this commit.
  final DomComponent declaration;

  /// The actual public element mounted from [declaration].
  final DomElement element;

  /// The public render object retained from [element].
  final RenderObject render;

  /// Rejects a changed source, declaration, mount, render or boundary.
  final void Function() requireCurrent;

  /// Actual post-commit DOM attributes, not source authentication.
  final Map<String, String> actualAttributes;
}

/// Submits one internal patch and returns its actual declaration commit.
typedef SurfaceDomCommitter =
    Future<SurfaceDomCommitAck> Function(
      SurfaceDomPatch patch,
    );
