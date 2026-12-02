import 'package:coui_flutter/coui_flutter.dart';
import 'package:docs_core/previews/examples/flutter/mockup/mockup_inspector_example.dart';
import 'package:docs_core/previews/examples/flutter/mockup/mockup_checkout_screen.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';

Finder tool(String label) => find.byWidgetPredicate((w) => w is Tooltip && w.message == label);

void main() {
  testWidgets('the inspector renders and updates the example inside a narrow docs pane', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 780);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CoUIApp(theme: ThemeData(), home: MockupInspectorExample()));
    await tester.pumpAndSettle();

    expect(find.byType(DescriptionCard), findsNothing);
    final details = find.widgetWithText(Button, '상세보기');
    await tester.ensureVisible(details);
    final trigger = Focus.of(tester.element(find.text('상세보기')));
    trigger.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('측정 조건과 영역'), findsOneWidget);
    final report = tester.widget<DescriptionCard>(find.byType(DescriptionCard));
    expect(report.rows.singleWhere((row) => row.label == '화면').value, '440 × 956 pt');
    await tester.tap(find.widgetWithText(Button, '닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(DescriptionCard), findsNothing);
    expect(trigger.hasFocus, isTrue);

    expect(find.byType(MockupBrowser), findsNothing);
    expect(tool('부분 열림'), findsNothing);
    expect(find.text('데일리 노트'), findsOneWidget);
    final displayZoom = find.widgetWithText(Toggle, '디스플레이 확대');
    await tester.ensureVisible(displayZoom);
    final nativeWidth = tester.widget<MockupDevice>(find.byType(MockupDevice)).profile!.resolve().width;
    await tester.tap(displayZoom);
    await tester.pumpAndSettle();
    final zoomed = tester.widget<MockupDevice>(find.byType(MockupDevice)).profile!;
    expect(zoomed.condition.zoom, 'zoomed');
    expect(zoomed.resolve().width, lessThan(nativeWidth));
    await tester.tap(displayZoom);
    await tester.pumpAndSettle();
    final purchase = find.widgetWithText(Button, '구매하기');
    await tester.ensureVisible(purchase);
    await tester.tap(purchase);
    await tester.pumpAndSettle();
    expect(find.text('주문 완료'), findsOneWidget);
    final fit = find.widgetWithText(Toggle, '안전 영역 맞춤');
    await tester.ensureVisible(fit);
    await tester.tap(fit);
    await tester.pumpAndSettle();
    String code() => tester.widget<CodeSnippet>(find.byType(CodeSnippet, skipOffstage: false)).code;
    expect(code(), contains('contentFit: .fullScreen'));

    Future<void> tapTool(String label) async {
      final button = tool(label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    final originalWidth = tester.widget<MockupDevice>(find.byType(MockupDevice)).width!;
    await tapTool('확대');
    expect(tester.widget<MockupDevice>(find.byType(MockupDevice)).width, greaterThan(originalWidth));
    await tapTool('실제 크기 (1:1)');
    final actual = tester.widget<MockupDevice>(find.byType(MockupDevice));
    expect(actual.width, actual.profile!.resolve().bodyWidth);
    final canvas = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == '기기 미리보기');
    final scrolls = tester.stateList<ScrollableState>(find.descendant(of: canvas, matching: find.byType(Scrollable)));
    expect(scrolls.where((s) => s.axisDirection == AxisDirection.right).first.position.maxScrollExtent, greaterThan(0));
    expect(scrolls.where((s) => s.axisDirection == AxisDirection.down).first.position.maxScrollExtent, greaterThan(0));
    await tapTool('화면에 맞춤');
    expect(tester.widget<MockupDevice>(find.byType(MockupDevice)).width, originalWidth);
    final rotationButton = tool('왼쪽으로 회전');
    await tester.ensureVisible(rotationButton);
    final icon = find.descendant(of: rotationButton, matching: find.byType(Icon));
    Focus.of(tester.element(icon)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    final transforms = tester.widgetList<Transform>(
      find.ancestor(of: find.byType(MockupDevice), matching: find.byType(Transform)),
    );
    expect(transforms.any((t) => t.transform.entry(1, 0) > 0.01 && t.transform.entry(1, 0) < 0.99), isTrue);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MockupDevice>(find.byType(MockupDevice)).profile!.condition.rotation,
      isNot(MockupRotation.portrait),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Duo posture presets select measured faces and dragging preserves the selected angle', (tester) async {
    await tester.pumpWidget(
      const CoUIApp(
        theme: ThemeData(),
        home: MockupInspectorExample.playground(props: {'mode': 'foldable'}),
      ),
    );
    await tester.pumpAndSettle();
    MockupFoldable fold() => tester.widget<MockupFoldable>(find.byType(MockupFoldable));
    for (final preset in {'닫힘': 0.0, '부분 열림': fold().profile!.model.partialAngle, '펼침': 180.0}.entries) {
      await tester.ensureVisible(tool(preset.key));
      await tester.tap(tool(preset.key));
      await tester.pumpAndSettle();
      expect(fold().foldAngle, preset.value);
      expect(
        fold().profile!.resolve(foldAngle: fold().foldAngle).display,
        preset.value == 0 ? MockupDisplay.cover : MockupDisplay.inner,
      );
    }
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(87);
    await tester.pumpAndSettle();
    expect(fold().foldAngle, 87);
    expect(fold().profile!.resolve(foldAngle: 87).capture, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Duo keeps referenced safe bounds during a drag and after release at 97 degrees', (tester) async {
    await tester.pumpWidget(
      const CoUIApp(
        theme: ThemeData(),
        home: MockupInspectorExample.playground(props: {'mode': 'foldable'}),
      ),
    );
    await tester.pumpAndSettle();
    MockupFoldable fold() => tester.widget<MockupFoldable>(find.byType(MockupFoldable));
    Slider slider() => tester.widget<Slider>(find.byType(Slider));
    Size appSize() => tester.getSize(find.byType(MockupCheckoutScreen));
    const inside = Size(867, 635);
    expect(appSize(), inside);

    await tester.ensureVisible(tool('닫힘'));
    await tester.tap(tool('닫힘'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final closing = fold().foldAngle;
    expect(closing, inExclusiveRange(45.0, 180.0));
    expect(slider().value, closing);
    expect(fold().profile!.resolve(foldAngle: closing).safeRect, isNull);
    expect(appSize(), inside);

    await tester.tap(tool('펼침'));
    await tester.pump();
    expect(fold().foldAngle, closeTo(closing, .01));
    await tester.pump(const Duration(milliseconds: 65));
    expect(fold().foldAngle, inExclusiveRange(closing, 180));
    await tester.pumpAndSettle();
    expect(appSize(), inside);

    slider().onChangeStart!(180);
    slider().onChanged!(97);
    await tester.pump();
    expect(fold().foldAngle, 97);
    expect(appSize(), inside);
    slider().onChangeEnd!(97);
    await tester.pump();
    expect(appSize(), inside);
    final view = fold().profile!.resolve(foldAngle: 97);
    expect(view.safeRect, isNull);
    expect(view.safeAreaReference?.safeRect?.width, 867);
    expect(find.textContaining('안전 영역은 180° 기준'), findsOneWidget);

    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await tester.tap(tool('닫힘'));
    await tester.pump();
    expect(fold().foldAngle, 0);
    expect(appSize(), const Size(382, 644));

    slider().onChangeStart!(0);
    slider().onChanged!(180);
    await tester.pump();
    slider().onChangeEnd!(180);
    await tester.pumpAndSettle();
    expect(appSize(), inside);
    expect(fold().profile!.resolve(foldAngle: 180).capture?.id, 'duo-reference-open');
  });
}
