/// Success-cache regression through normal public CodeSnippet mounts.
///
/// Keep these three ordered tests in one ordinary test-file isolate. The first
/// test owns the cold Dart-language load; later tests reuse its successful
/// result across flutter_test's distinct fake-clock zones. There is no cache
/// reset, private-state read, grammar prewarm, extra preview or capture.
library;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:syntax_highlight_lite/syntax_highlight_lite.dart' as hl;

const _fakeSettleLimit = Duration(seconds: 3);
const _resourceWaitLimit = Duration(seconds: 10);

Widget _app(List<String> snippets) => material.MaterialApp(
  home: Theme(
    data: ThemeData.fromCore(CoreThemePresets.light),
    child: material.Column(
      mainAxisSize: material.MainAxisSize.min,
      crossAxisAlignment: material.CrossAxisAlignment.start,
      children: [
        for (final code in snippets)
          CodeSnippet(code: code, mode: 'dart', showCopyButton: false),
      ],
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  final _ = await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    _fakeSettleLimit,
  );
}

void _expectRich(WidgetTester tester, List<String> snippets) {
  final texts = tester
      .widgetList<material.SelectableText>(
        find.byType(material.SelectableText),
      )
      .toList();
  expect(texts, hasLength(snippets.length));
  for (var i = 0; i < snippets.length; i++) {
    expect(
      texts[i].textSpan,
      isNotNull,
      reason: 'The actual highlighter must complete, beyond loading text.',
    );
    expect(texts[i].textSpan!.toPlainText(), snippets[i]);
  }
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('cold fake-clock concurrent Dart mounts finish highlighting', (
    tester,
  ) async {
    const snippets = ['final first = 1;', 'const second = 2;'];
    await tester.pumpWidget(_app(snippets));
    await _settle(tester);
    _expectRich(tester, snippets);
  });

  testWidgets('successful Dart language is reused in a later fake-clock test', (
    tester,
  ) async {
    const snippets = ['final third = 3;', 'const fourth = 4;'];
    await tester.pumpWidget(_app(snippets));
    await _settle(tester);
    _expectRich(tester, snippets);
  });

  testWidgets(
    'successful Dart language is reused by a later real-async mount',
    (
      tester,
    ) async {
      const snippets = ['final fifth = 5;', 'const sixth = 6;'];
      await tester.runAsync(() async {
        await tester.pumpWidget(_app(snippets));
        final builders = tester
            .widgetList<FutureBuilder<hl.Highlighter?>>(
              find.descendant(
                of: find.byType(CodeSnippet),
                matching: find.byType(FutureBuilder<hl.Highlighter?>),
              ),
            )
            .toList();
        expect(builders, hasLength(snippets.length));
        expect(builders.every((builder) => builder.future != null), isTrue);
        await Future.wait([
          for (final builder in builders) builder.future!,
        ]).timeout(_resourceWaitLimit);
      });
      await _settle(tester);
      _expectRich(tester, snippets);
    },
  );
}
