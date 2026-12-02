import 'package:coui_web/coui_web.dart';
import 'package:docs_core/internal/preview/web_playground_actions.dart';
import 'package:docs_core/pages/mockup/mockup_web.dart';
import 'package:docs_core/previews/examples/web/mockup/mockup_inspector_example.dart';
import 'package:jaspr_test/jaspr_test.dart';

Button _tool(String label) => find
    .byType(Button)
    .evaluate()
    .map((element) => element.component as Button)
    .singleWhere((item) => item.componentAttributes['aria-label'] == label);

Select<String> _choice(String label) => find
    .byType(Select<String>)
    .evaluate()
    .map((element) => element.component as Select<String>)
    .singleWhere((control) => control.label == label);

Toggle _toggle(String label) => find
    .byType(Toggle)
    .evaluate()
    .map((element) => element.component as Toggle)
    .singleWhere((control) => control.label == label);

void main() {
  testComponents('choosing an uncaptured Duo angle updates both the readings and the Dart', (tester) async {
    tester.pumpComponent(Theme.defaults(child: const MockupInspectorExample()));
    await tester.pump();

    expect(find.byType(MockupBrowser).evaluate(), isEmpty);
    expect(find.text('데일리 노트').evaluate(), isNotEmpty);
    _choice('기기').onChanged!('iphone-duo');
    await tester.pump();
    _tool('펼침').onPressed!();
    await tester.pump();
    final angle = find.byComponentPredicate((item) => item is Slider).evaluate().single.component as Slider;
    expect(angle.componentAttributes['aria-label'], '접힘 각도');
    angle.onChanged!(121);
    await tester.pump();

    expect(find.byType(DescriptionCard).evaluate(), isEmpty);
    final details = find
        .byType(Button)
        .evaluate()
        .map((el) => el.component as Button)
        .singleWhere(
          (control) => control.componentAttributes['aria-haspopup'] == 'dialog',
        );
    details.onPressed!();
    await tester.pump();
    final readings = find.byType(DescriptionCard).evaluate().single.component as DescriptionCard;
    expect(readings.rows.singleWhere((row) => row.label == '기록').value, '이 조건은 미측정');
    final snippet = find.byType(CodeSnippet).evaluate().single.component as CodeSnippet;
    expect(snippet.mode, 'dart');
    expect(snippet.code, contains('foldAngle: 121.0'));

    (find.byType(Dialog).evaluate().single.component as Dialog).onClose!();
    await tester.pump();
    _tool('닫힘').onPressed!();
    await tester.pump();
    expect(_toggle('내부 카메라').enabled, isFalse);
    expect(_toggle('Split View').onChanged, isNull);
  });

  testComponents('compact phone actions publish actual geometry and settings to the playground', (tester) async {
    Map<String, String>? published;
    tester.pumpComponent(
      Theme.defaults(
        child: WebPlaygroundActions(
          setProps: (props) => published = props,
          child: propPreview!({'mode': 'device'}, null),
        ),
      ),
    );
    await tester.pump();
    MockupDevice phone() => find.byType(MockupDevice).evaluate().single.component as MockupDevice;
    expect(phone().profile!.model.id, 'iphone-18-pro-max');
    expect(phone().width, 220);
    expect(phone().contentFit, MockupContentFit.safeArea);
    expect(find.byType(DescriptionCard).evaluate(), isEmpty);
    expect(_choice('기기').items.map((item) => item.value), isNot(contains('iphone-duo')));
    expect(find.byComponentPredicate((item) => item is Slider).evaluate(), isEmpty);

    _tool('실제 크기 (1:1)').onPressed!();
    await tester.pump();
    expect(phone().width, phone().profile!.resolve().bodyWidth);
    expect(published!['previewZoom'], '100');
    _tool('왼쪽으로 회전').onPressed!();
    await tester.pump();
    expect(phone().profile!.condition.rotation, MockupRotation.landscapeLeft);
    expect(published!['rotation'], 'landscapeLeft');
    _tool('화면에 맞춤').onPressed!();
    await tester.pump();
    expect(phone().width, 220);
    _toggle('디스플레이 확대').onChanged!(true);
    await tester.pump();
    expect(phone().profile!.condition.zoom, 'zoomed');
    expect(published!['displayZoom'], 'zoomed');
    expect(find.byComponentPredicate((item) => item is Toggle && item.label == '안전 영역 채우기').evaluate(), isEmpty);
    _toggle('Safe Area').onChanged!(true);
    await tester.pump();
    expect(phone().measurements, contains(MockupMeasurement.safeArea));
    expect(published!['measurements'], 'safeArea');
    _toggle('Safe Area').onChanged!(false);
    await tester.pump();
    expect(phone().showSafeArea, isFalse);
    expect(phone().measurements, isEmpty);
    expect(phone().contentFit, MockupContentFit.safeArea);
    expect(published!.containsKey('safeArea'), isFalse);
  });

  for (final mode in ['desktop', 'browser']) {
    testComponents('$mode displays the same interactive checkout within its window', (tester) async {
      tester.pumpComponent(Theme.defaults(child: propPreview!({'mode': mode}, null)));
      await tester.pump();
      expect(find.byType(MockupInspectorExample).evaluate(), isEmpty);
      final window = find.byType(MockupBrowser).evaluate().single.component as MockupBrowser;
      expect(window.addressBar, mode == 'desktop' ? isNull : 'docs.example.com');
      expect(find.text('데일리 노트').evaluate(), isNotEmpty);
      final buy = find.byType(Button).evaluate().single.component as Button;
      buy.onPressed!();
      await tester.pump();
      expect(find.text('주문 완료').evaluate(), isNotEmpty);
    });
  }

  testComponents('compact fold starts open and its camera changes with posture', (tester) async {
    tester.pumpComponent(Theme.defaults(child: propPreview!({'mode': 'foldable'}, null)));
    await tester.pump();
    MockupFoldable fold() => find.byType(MockupFoldable).evaluate().single.component as MockupFoldable;
    expect(fold().width, 300);
    expect(fold().foldAngle, 180);
    expect(fold().profile!.model.id, 'iphone-duo');
    _tool('부분 열림').onPressed!();
    await tester.pump();
    expect(fold().foldAngle, fold().profile!.model.partialAngle);
    _tool('닫힘').onPressed!();
    await tester.pump();
    expect(fold().foldAngle, 0);
    expect(_toggle('내부 카메라').enabled, isFalse);
  });
}
