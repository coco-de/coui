// A tone alert's quiet edge is drawn inside the box: it changes the colour
// at the box's rim and nothing about its size. The Web twin takes the same
// width back out of the padding (`alert_quiet_edge_test.dart` there).
//
// Only the coui barrel is imported, as in `banner_alert_height_test.dart`.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Size> _size(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    CoUIApp(
      theme: ThemeData.fromCore(CoreThemePresets.light),
      home: Center(child: SizedBox(width: 480, child: child)),
    ),
  );
  await tester.pumpAndSettle();

  return tester.getSize(find.byWidget(child));
}

void main() {
  const description =
      'Two lines of description so the floor does not decide '
      'the height, and the padding and the edge are what is measured.';

  testWidgets('a tone edge makes the alert no larger than neutral', (
    tester,
  ) async {
    final neutral = await _size(
      tester,
      const Alert(title: 'Title', description: description),
    );
    for (final variant in [
      CoreAlertVariant.info,
      CoreAlertVariant.success,
      CoreAlertVariant.warning,
      CoreAlertVariant.destructive,
    ]) {
      final toned = await _size(
        tester,
        Alert(title: 'Title', description: description, variant: variant),
      );
      expect(toned, neutral, reason: variant.name);
    }
  });

  testWidgets('the tone edge is painted, in the outline token', (
    tester,
  ) async {
    await _size(
      tester,
      const Alert(title: 'Title', variant: CoreAlertVariant.warning),
    );
    final scheme = ThemeData.fromCore(CoreThemePresets.light).colorScheme;
    final edges = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((d) => d.position == DecorationPosition.foreground)
        .map((d) => (d.decoration as BoxDecoration).border)
        .whereType<Border>();
    expect(edges, isNotEmpty);
    expect(
      edges.first.top.color,
      scheme.resolve(CoreColor.warningContainerOutline).toValue(),
    );
    expect(edges.first.top.width, greaterThan(0));
  });

  testWidgets('a stated borderWidth is the box border, as before', (
    tester,
  ) async {
    final quiet = await _size(
      tester,
      const Alert(title: 'Title', description: description),
    );
    final stated = await _size(
      tester,
      const Alert(
        title: 'Title',
        description: description,
        variant: CoreAlertVariant.info,
        alertStyle: CoreAlertStyle(borderWidth: CoreStrokeWidth.stroke2),
      ),
    );
    expect(stated.height, greaterThan(quiet.height));
  });

  testWidgets('neutral paints no edge over its box', (tester) async {
    await _size(tester, const Alert(title: 'Title'));
    final edges = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((d) => d.position == DecorationPosition.foreground)
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.border != null);
    expect(edges, isEmpty);
  });
}
