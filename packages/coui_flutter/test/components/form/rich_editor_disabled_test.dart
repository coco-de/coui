import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:flutter_test/flutter_test.dart';

Widget _buildApp(Widget child) => CoUIApp(
  theme: ThemeData.fromCore(CoreThemePresets.light),
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 480, child: child),
  ),
);

const _kMarkdown = '''
Body text

> Quoted text

A [linked](https://example.com) word and `inline code`

---

- [x] Done task''';

/// The colour the document paints [text] in — the colour of the innermost
/// span that holds it, or of the nearest span above it that states one.
Color? _colorOf(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.textContaining(text, findRichText: true).first,
  );
  Color? found;
  void visit(InlineSpan span, Color? inherited) {
    if (found != null || span is! TextSpan) return;
    final color = span.style?.color ?? inherited;
    if (span.text?.contains(text) ?? false) {
      found = color;
      return;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, color);
    }
  }

  visit(paragraph.text, paragraph.text.style?.color);
  return found;
}

/// The bar the document draws beside a quote — the quote block's start
/// border, as the editor hands it to the document it lays out.
Color _quoteBarColor(WidgetTester tester) {
  final styles = tester.widget<quill.QuillStyles>(
    find.byType(quill.QuillStyles).first,
  );
  final decoration = styles.data.quote!.decoration!;
  return (decoration.border! as BorderDirectional).start.color;
}

/// The horizontal rule — the one-pixel filled line in the document.
Color _ruleColor(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 1,
        ),
        matching: find.byType(ColoredBox),
      ),
    )
    .color;

Future<BuildContext> _pump(WidgetTester tester, RichEditor editor) async {
  await tester.pumpWidget(_buildApp(editor));
  await tester.pumpAndSettle();
  return tester.element(find.byType(RichEditor));
}

void main() {
  group('a disabled RichEditor', () {
    testWidgets('draws every mark of its text in the disabled text colour', (
      tester,
    ) async {
      final context = await _pump(
        tester,
        RichEditor(
          controller: RichEditorController(markdown: _kMarkdown),
          enabled: false,
        ),
      );
      final scheme = Theme.of(context).colorScheme;
      final disabled = scheme.resolve(CoreColor.disabledContent).toValue();

      expect(_colorOf(tester, 'Body text'), disabled);
      expect(_colorOf(tester, 'Quoted text'), disabled);
      expect(_colorOf(tester, 'linked'), disabled);
      expect(_colorOf(tester, 'inline code'), disabled);
    });

    testWidgets('draws the quote bar and the rule in the disabled outline', (
      tester,
    ) async {
      final context = await _pump(
        tester,
        RichEditor(
          controller: RichEditorController(markdown: _kMarkdown),
          enabled: false,
        ),
      );
      final disabledOutline = Theme.of(
        context,
      ).colorScheme.resolve(CoreColor.disabledOutline).toValue();

      expect(_quoteBarColor(tester), disabledOutline);
      expect(_ruleColor(tester), disabledOutline);
    });

    testWidgets('keeps the colours its style states', (tester) async {
      const style = CoreRichEditorStyle(
        quoteTextColor: CoreColor.error,
        linkColor: CoreColor.success,
        quoteBarColor: CoreColor.warning,
        ruleColor: CoreColor.info,
      );
      final context = await _pump(
        tester,
        RichEditor(
          controller: RichEditorController(markdown: _kMarkdown),
          enabled: false,
          richEditorStyle: style,
        ),
      );
      final scheme = Theme.of(context).colorScheme;
      Color paint(CoreColorToken token) =>
          scheme.resolve(CoreColor.token(token)).toValue();

      expect(_colorOf(tester, 'Quoted text'), paint(CoreColors.error));
      expect(_colorOf(tester, 'linked'), paint(CoreColors.success));
      expect(_quoteBarColor(tester), paint(CoreColors.warning));
      expect(_ruleColor(tester), paint(CoreColors.info));
    });
  });

  testWidgets('an enabled RichEditor keeps its marks in their own colours', (
    tester,
  ) async {
    final context = await _pump(
      tester,
      RichEditor(controller: RichEditorController(markdown: _kMarkdown)),
    );
    final scheme = Theme.of(context).colorScheme;
    Color paint(CoreColor color) => scheme.resolve(color).toValue();

    expect(
      _colorOf(tester, 'Quoted text'),
      paint(CoreRichEditorStyle.defaultQuoteTextColor),
    );
    expect(
      _colorOf(tester, 'linked'),
      paint(CoreRichEditorStyle.defaultLinkColor),
    );
    expect(
      _quoteBarColor(tester),
      paint(CoreRichEditorStyle.defaultQuoteBarColor),
    );
    expect(_ruleColor(tester), paint(CoreRichEditorStyle.defaultRuleColor));
  });
}
