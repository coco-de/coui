/// Arrow edge axis for `CoachMark`.
library;

/// Which edge of a `CoachMark` card its arrow grows from — the edge that
/// faces the target.
///
/// A card placed **below** its target points up, so its arrow is on the
/// [top] edge. [start] and [end] follow the reading direction: in a
/// right-to-left locale [start] is the right edge.
enum CoreCoachMarkArrowSide {
  /// No arrow — a card that explains the whole screen, not one control.
  none,

  /// The top edge — the card sits below its target.
  top,

  /// The bottom edge — the card sits above its target.
  bottom,

  /// The leading edge — the card sits after its target.
  start,

  /// The trailing edge — the card sits before its target.
  end;

  /// Default side — no arrow. The Flutter / Web constructors reference this
  /// so the default cannot silently diverge.
  static const CoreCoachMarkArrowSide defaultSide = none;

  /// Whether the arrow sits on the top or bottom edge, so its position runs
  /// along the card's width.
  bool get isHorizontalEdge => this == top || this == bottom;

  /// The distance from the start of an edge of [edgeLength] to the arrow's
  /// centre.
  ///
  /// [offset] is what the caller asked for; `null` centres the arrow. The
  /// answer keeps the whole [arrowWidth] clear of the two rounded corners
  /// ([cornerRadius]), so an arrow asked to point past the card stops at the
  /// last straight stretch instead of hanging off the curve. An edge too
  /// short to hold the arrow between its corners gets it in the middle.
  ///
  /// Flutter paints with this answer; the Web resolver states the same rule
  /// as a CSS `clamp()`, because the card's width is not known on the server.
  static double arrowCenter({
    required double edgeLength,
    required double arrowWidth,
    required double cornerRadius,
    double? offset,
  }) {
    final center = edgeLength / 2;
    if (offset == null) return center;
    final inset = cornerRadius + arrowWidth / 2;
    if (inset >= center) return center;

    return offset.clamp(inset, edgeLength - inset);
  }
}
