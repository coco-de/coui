import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildApp(Widget child) => material.MaterialApp(
  home: material.Scaffold(
    body: Theme(data: const ThemeData(), child: child),
  ),
  localizationsDelegates: const [
    CoUILocalizationsDelegate(),
    material.DefaultMaterialLocalizations.delegate,
    material.DefaultWidgetsLocalizations.delegate,
  ],
);

/// #415: a field at `lg` and up draws every line it owns at 14 — the
/// label (the composed FormLabel's own ladder), the helper, the counter
/// and the error message. `md` keeps 13. Read off the rendered text.
void main() {
  double fontSizeOf(WidgetTester tester, String text) => tester
      .renderObject<RenderParagraph>(find.text(text))
      .text
      .style!
      .fontSize!;

  Future<void> pumpField(
    WidgetTester tester, {
    required CoreComponentSize size,
    String? error,
  }) async {
    await tester.pumpWidget(
      _buildApp(
        FormField(
          label: 'Email',
          description: 'We never share it',
          counterText: '0 / 20',
          error: error,
          size: size,
          child: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lg draws label, helper and counter at 14', (tester) async {
    await pumpField(tester, size: CoreComponentSize.lg);
    expect(fontSizeOf(tester, 'Email'), 14);
    expect(fontSizeOf(tester, 'We never share it'), 14);
    expect(fontSizeOf(tester, '0 / 20'), 14);
  });

  testWidgets('lg draws the error message at 14', (tester) async {
    await pumpField(tester, size: CoreComponentSize.lg, error: 'Required');
    expect(fontSizeOf(tester, 'Required'), 14);
  });

  testWidgets('md keeps label, helper, counter and error at 13', (
    tester,
  ) async {
    await pumpField(tester, size: CoreComponentSize.md, error: 'Required');
    expect(fontSizeOf(tester, 'Email'), 13);
    expect(fontSizeOf(tester, '0 / 20'), 13);
    expect(fontSizeOf(tester, 'Required'), 13);
  });
}
