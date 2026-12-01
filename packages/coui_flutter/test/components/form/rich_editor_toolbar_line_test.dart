import 'package:coui_flutter/src/components/form/rich_editor/rich_editor_toolbar_line.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The row a `RichEditor` toolbar puts its buttons and trailing control in,
// measured on its own with plain boxes: buttons 300 wide and 8 tall, and a
// control of two 40×10 blocks that wrap — 80 wide on one run, 40 on two.

const _buttons = ValueKey<String>('buttons');
const _control = ValueKey<String>('control');

/// The row, [width] wide when one is given, else as wide as it asks to be.
Widget _line({
  double? width,
  double share = 0.5,
  TextDirection direction = TextDirection.ltr,
}) => Directionality(
  textDirection: direction,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: RichEditorToolbarLine(
        trailingMaxShare: share,
        buttons: const SizedBox(key: _buttons, width: 300, height: 8),
        trailing: const Wrap(
          key: _control,
          children: [
            SizedBox(width: 40, height: 10),
            SizedBox(width: 40, height: 10),
          ],
        ),
      ),
    ),
  ),
);

RenderBox _render(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(RichEditorToolbarLine));

/// Where [key] starts, from the row's left edge.
double _left(WidgetTester tester, Key key) =>
    tester.getTopLeft(find.byKey(key)).dx -
    tester.getTopLeft(find.byType(RichEditorToolbarLine)).dx;

void main() {
  group('RichEditorToolbarLine', () {
    testWidgets('asks for room for both, and for its share of the control', (
      tester,
    ) async {
      await tester.pumpWidget(_line());
      final row = _render(tester);

      // Narrowest: the wider of the two. Widest: side by side.
      expect(row.getMinIntrinsicWidth(double.infinity), 300);
      expect(row.getMaxIntrinsicWidth(double.infinity), 380);

      // A tenth of the row has to hold the whole control: 80 / 0.1.
      await tester.pumpWidget(_line(share: 0.1));
      expect(_render(tester).getMaxIntrinsicWidth(double.infinity), 800);
    });

    testWidgets('is as tall as the control at the width its share gives', (
      tester,
    ) async {
      await tester.pumpWidget(_line());
      final row = _render(tester);

      // Half of 100 wraps the control onto two runs; half of 400 does not.
      expect(row.getMinIntrinsicHeight(100), 20);
      expect(row.getMaxIntrinsicHeight(100), 20);
      expect(row.getMinIntrinsicHeight(400), 10);
      expect(row.getMaxIntrinsicHeight(400), 10);
    });

    testWidgets('gives the same size to a dry layout as to a layout', (
      tester,
    ) async {
      for (final width in <double?>[null, 100, 400]) {
        await tester.pumpWidget(_line(width: width));
        final row = _render(tester);

        expect(
          row.getDryLayout(row.constraints),
          row.size,
          reason: 'width $width',
        );
      }
    });

    testWidgets('moves the control to the other end when the reading '
        'direction changes', (tester) async {
      await tester.pumpWidget(_line(width: 400));
      expect(_left(tester, _buttons), 0);
      expect(_left(tester, _control), 320);

      await tester.pumpWidget(_line(width: 400, direction: .rtl));
      expect(_left(tester, _control), 0);
      expect(_left(tester, _buttons), 100);
    });

    testWidgets('lays out again when the share of the control changes', (
      tester,
    ) async {
      await tester.pumpWidget(_line(width: 100));
      expect(tester.getSize(find.byKey(_control)), const Size(40, 20));

      await tester.pumpWidget(_line(width: 100, share: 0.9));
      expect(tester.getSize(find.byKey(_control)), const Size(80, 10));
    });
  });
}
