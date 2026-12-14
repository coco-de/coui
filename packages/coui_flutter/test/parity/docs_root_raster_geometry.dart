import 'package:flutter/rendering.dart';

/// Existing selected-root rectangle math only.
/// This math provides no owner or source authority.
/// The caller must retain and guard its real normal owner before and after IO.
({Rect bounds, List<double> matrix}) docsRootRasterGeometry({
  required RenderBox root,
  required RenderBox boundary,
}) {
  final transform = root.getTransformTo(boundary);
  final matrix = transform.storage.toList();
  // A rotated/scaled perspective bounding rectangle is a different quantity.
  for (var index = 0; index < 16; index++) {
    final value = matrix[index];
    if (!value.isFinite ||
        (index != 12 &&
            index != 13 &&
            value != (const {0, 5, 10, 15}.contains(index) ? 1 : 0))) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_TRANSFORM_UNPROVED');
    }
  }
  final bounds = MatrixUtils.transformRect(
    transform,
    Offset.zero & root.size,
  );
  if (!bounds.isFinite ||
      bounds.isEmpty ||
      !(Offset.zero & boundary.size).contains(bounds.topLeft) ||
      bounds.right > boundary.size.width ||
      bounds.bottom > boundary.size.height) {
    throw StateError('DOCS_SELECTED_ROOT_RASTER_BOUNDS_UNPROVED');
  }
  return (bounds: bounds, matrix: matrix);
}
