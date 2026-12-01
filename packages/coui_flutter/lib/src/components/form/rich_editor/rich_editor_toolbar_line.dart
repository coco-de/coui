import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts the trailing control of a `RichEditor` toolbar at the end of the row
/// its buttons scroll sideways in, so the control stays in view however
/// narrow the toolbar is.
///
/// The control takes the width it asks for, up to [trailingMaxShare] of the
/// row; the buttons take what is left, and scroll when that is less than they
/// need. Both are centred on the row. A row that has to fill a width pushes
/// the control to the far end of it; one that may hug its content keeps the
/// control next to the buttons.
///
/// A `Row` cannot do this: the control would be offered no width limit, and
/// a share of the row is only known once the row's own width is. Not
/// exported.
class RichEditorToolbarLine extends MultiChildRenderObjectWidget {
  /// Creates a [RichEditorToolbarLine].
  RichEditorToolbarLine({
    required Widget buttons,
    required Widget trailing,
    required this.trailingMaxShare,
    super.key,
  }) : super(children: [buttons, trailing]);

  /// The most of the row the trailing control may take, from 0 to 1.
  final double trailingMaxShare;

  @override
  RenderRichEditorToolbarLine createRenderObject(BuildContext context) =>
      RenderRichEditorToolbarLine(
        Directionality.of(context),
        trailingMaxShare,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRichEditorToolbarLine renderObject,
  ) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..trailingMaxShare = trailingMaxShare;
  }
}

/// Parent data of a [RenderRichEditorToolbarLine] child.
class RichEditorToolbarLineParentData
    extends ContainerBoxParentData<RenderBox> {}

/// The render object of [RichEditorToolbarLine]: the buttons are its first
/// child, the trailing control its last.
class RenderRichEditorToolbarLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, RichEditorToolbarLineParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          RichEditorToolbarLineParentData
        > {
  /// Creates a [RenderRichEditorToolbarLine] running in a direction, its
  /// trailing control held to a share of the row.
  RenderRichEditorToolbarLine(this._textDirection, this._trailingMaxShare);

  TextDirection _textDirection;

  /// The direction the row runs in.
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _trailingMaxShare;

  /// The most of the row the trailing control may take, from 0 to 1.
  double get trailingMaxShare => _trailingMaxShare;
  set trailingMaxShare(double value) {
    if (_trailingMaxShare == value) return;
    _trailingMaxShare = value;
    markNeedsLayout();
  }

  RenderBox get _buttons => firstChild!;

  RenderBox get _trailing => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! RichEditorToolbarLineParentData) {
      child.parentData = RichEditorToolbarLineParentData();
    }
  }

  /// The trailing control is measured first, held to its share; the buttons
  /// are then given what it leaves.
  Size _layOutChildren(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final trailing = layoutChild(
      _trailing,
      BoxConstraints(
        maxWidth: constraints.maxWidth * trailingMaxShare,
        maxHeight: constraints.maxHeight,
      ),
    );
    final buttons = layoutChild(
      _buttons,
      BoxConstraints(
        maxWidth: math.max(0, constraints.maxWidth - trailing.width),
        maxHeight: constraints.maxHeight,
      ),
    );

    return constraints.constrain(
      Size(
        buttons.width + trailing.width,
        math.max(buttons.height, trailing.height),
      ),
    );
  }

  @override
  void performLayout() {
    size = _layOutChildren(constraints, ChildLayoutHelper.layoutChild);
    final ltr = textDirection == TextDirection.ltr;
    // The buttons start the row, the trailing control ends it.
    _place(_buttons, ltr ? 0 : size.width - _buttons.size.width);
    _place(_trailing, ltr ? size.width - _trailing.size.width : 0);
  }

  void _place(RenderBox child, double dx) {
    (child.parentData! as RichEditorToolbarLineParentData).offset = Offset(
      dx,
      (size.height - child.size.height) / 2,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layOutChildren(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _buttons.getMinIntrinsicWidth(height),
    _trailing.getMinIntrinsicWidth(height),
  );

  /// Wide enough for both to be laid out as they ask: side by side, and the
  /// trailing control no more than its share of that width.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final trailing = _trailing.getMaxIntrinsicWidth(height);

    return math.max(
      _buttons.getMaxIntrinsicWidth(height) + trailing,
      trailing / trailingMaxShare,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _buttons.getMinIntrinsicHeight(double.infinity),
    _trailing.getMinIntrinsicHeight(_trailingWidthIn(width)),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _buttons.getMaxIntrinsicHeight(double.infinity),
    _trailing.getMaxIntrinsicHeight(_trailingWidthIn(width)),
  );

  /// The width the trailing control gets in a row [width] wide.
  double _trailingWidthIn(double width) => math.min(
    _trailing.getMaxIntrinsicWidth(double.infinity),
    width * trailingMaxShare,
  );

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
