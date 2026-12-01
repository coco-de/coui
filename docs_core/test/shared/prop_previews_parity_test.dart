import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as flutter;
import 'package:docs_core/internal/preview/flutter_selection.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/previews/examples/flutter/mockup/mockup_checkout_screen.dart' as native_example;
import 'package:docs_core/previews/examples/flutter/mockup/mockup_inspector_example.dart' as native_inspector;
import 'package:docs_core/previews/examples/web/mockup/mockup_inspector_example.dart' as web_inspector;
import 'package:docs_core/previews/props/flutter_doc_demos.dart';
import 'package:docs_core/previews/props/flutter_prop_previews.dart';
import 'package:docs_core/previews/props/web_doc_demos.dart';
import 'package:docs_core/previews/props/web_prop_previews.dart';
import 'package:docs_core/shared/playground_spec.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/gen_page_registry.dart';

/// 컴포넌트 페이지 블록의 Web · Flutter 빌더가 같은 이름을 갖는지 본다.
///
/// 사이트는 Web 빌더로, 네이티브 문서 앱은 Flutter 빌더로 같은 마크다운을
/// 그린다. 한쪽에만 있는 컴포넌트 · 장면 · 아이콘 이름은 한 렌더러에서만
/// "미리보기 없음" 으로 조용히 빠진다.
void main() {
  test('속성 빌더 — 두 플랫폼이 같은 컴포넌트를 안다', () {
    expect(kFlutterPropPreviews.keys.toSet(), kWebPropPreviews.keys.toSet());
  });

  test('Mockup device and foldable open the interactive stage on both platforms', () {
    for (final mode in ['device', 'foldable', 'flip']) {
      final props = {'mode': mode};
      expect(kFlutterPropPreviews['mockup']!(props, null), isA<native_inspector.MockupInspectorExample>());
      expect(kWebPropPreviews['mockup']!(props, null), isA<web_inspector.MockupInspectorExample>());
    }
  });

  testWidgets('Mockup playground lays out the captured window before applying zoom and updates the host', (
    tester,
  ) async {
    for (final mode in ['device', 'foldable', 'flip']) {
      Map<String, String>? edited;
      final preview = renderFlutterSelection(
        PreviewSelection.playground('mockup', props: {'mode': mode}),
        onPropsChanged: (props) => edited = props,
      )!;
      await tester.pumpWidget(
        flutter.CoUIApp(
          theme: flutter.ThemeData.fromCore(flutter.CoreThemePresets.previewLight),
          scaling: .desktop,
          home: flutter.Center(child: preview),
        ),
      );
      await tester.pumpAndSettle();
      final fold = mode != 'device';
      final selection = fold
          ? tester.widget<flutter.MockupFoldable>(find.byType(flutter.MockupFoldable)).profile!
          : tester.widget<flutter.MockupDevice>(find.byType(flutter.MockupDevice)).profile!;
      expect(selection.model.id, switch (mode) {
        'foldable' => 'iphone-duo',
        'flip' => 'galaxy-z-flip7',
        _ => 'iphone-18-pro-max',
      });
      final view = selection.resolve(foldAngle: fold ? 180 : null);
      final rect = view.contentRect(flutter.MockupContentFit.safeArea);
      final child = find.byType(native_example.MockupCheckoutScreen);
      expect(tester.getSize(child), flutter.Size(rect.width, rect.height));
      double displayed() => tester.getTopRight(child).dx - tester.getTopLeft(child).dx;
      final scale = mode == 'flip' ? 490 / view.bodyHeight : (fold ? 300 : 220) / view.bodyWidth;
      expect(displayed(), closeTo(rect.width * scale, 1));

      final plus = find.byWidgetPredicate((w) => w is flutter.Tooltip && w.message == '확대');
      await tester.ensureVisible(plus);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(edited, isNotNull);
      expect(edited!['mode'], mode);
      expect(displayed(), greaterThan(rect.width * scale));
      expect(tester.getSize(child), flutter.Size(rect.width, rect.height));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Desktop and browser show the same checkout at 800 × 520 inside a responsive window', (tester) async {
    for (final mode in ['desktop', 'browser']) {
      for (final paneWidth in [280.0, 600.0]) {
        final props = {'mode': mode, 'frameColor': '#475569'};
        await tester.pumpWidget(
          flutter.CoUIApp(
            theme: const flutter.ThemeData(),
            home: flutter.Center(
              child: flutter.SizedBox(width: paneWidth, child: kFlutterPropPreviews['mockup']!(props, null)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final frame = find.byType(flutter.MockupBrowser);
        final browser = tester.widget<flutter.MockupBrowser>(frame);
        expect(browser.addressBar, mode == 'browser' ? 'docs.example.com' : isNull);
        expect(browser.frameColor, const flutter.CoreColor(0xFF475569));
        expect(tester.getSize(frame), const flutter.Size(800, 520));
        expect(tester.getTopRight(frame).dx - tester.getTopLeft(frame).dx, closeTo(paneWidth.clamp(0, 440), .01));
        expect(find.descendant(of: frame, matching: find.byType(native_example.MockupCheckoutScreen)), findsOneWidget);
        expect(find.text('데일리 노트'), findsOneWidget);
        final purchase = find.widgetWithText(flutter.Button, '구매하기');
        await tester.tap(purchase);
        await tester.pumpAndSettle();
        expect(find.text('주문 완료'), findsOneWidget);
        await tester.tap(find.widgetWithText(flutter.Button, '다시 보기'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('generic phone, tablet and landscape demos use their native content widths at the same scale', (
    tester,
  ) async {
    final sizes = <flutter.CoreMockupDevice, double>{};
    for (final scene in ['mockup/tablet', 'mockup/landscape']) {
      await tester.pumpWidget(
        flutter.CoUIApp(
          theme: const flutter.ThemeData(),
          home: flutter.Center(child: kFlutterDocDemos[scene]!()),
        ),
      );
      final devices = tester.widgetList<flutter.MockupDevice>(find.byType(flutter.MockupDevice)).toList();
      expect(devices.length, scene == 'mockup/tablet' ? 2 : 1);
      for (final device in devices) {
        expect(device.useDeviceResolution, isTrue);
        expect(device.child, isA<native_example.MockupCheckoutScreen>());
        final style = flutter.CoreMockupDeviceStyle.defaultsByDevice[device.device]!;
        final inset = (style.railWidth ?? flutter.CoreMockupDeviceStyle.defaultRailWidth) + style.bezelWidth!;
        final ref = device.orientation == flutter.CoreMockupOrientation.landscape
            ? style.landscapeSystemBarReferenceWidth!
            : style.systemBarReferenceWidth!;
        expect((device.width! - 2 * inset) / ref, closeTo(0.5, 1e-8));
        if (scene == 'mockup/tablet') sizes[device.device] = device.width!;
      }
      expect(tester.takeException(), isNull);
    }
    expect(sizes[flutter.CoreMockupDevice.tablet], greaterThan(2 * sizes[flutter.CoreMockupDevice.phone]!));
  });

  test('장면 — 두 플랫폼이 같은 이름을 안다', () {
    expect(kFlutterDocDemos.keys.toSet(), kWebDocDemos.keys.toSet());
  });

  test('플레이그라운드가 있는 컴포넌트는 두 플랫폼 속성 빌더가 있다', () {
    for (final component in kDocsPlaygrounds.keys) {
      expect(kWebPropPreviews, contains(component));
      expect(kFlutterPropPreviews, contains(component));
    }
  });

  test('아이콘 이름 — 두 빌더가 같은 이름을 읽는다', () {
    Set<String> icons(String file) {
      final source = File('lib/pages/$file').readAsStringSync();
      final body = RegExp(
        r'Icon\(String\? name\) => switch \(name\) \{(.*?)\};',
        dotAll: true,
      ).firstMatch(source)!.group(1)!;
      return {for (final m in RegExp(r"'([a-z0-9-]+)' =>").allMatches(body)) m.group(1)!};
    }

    expect(icons('page_kit_flutter.dart'), icons('page_kit_web.dart'));
  });

  test('플래그 컨트롤은 받은 속성을 바꾸지 않는다', () {
    const flag = DocsPlaygroundFlag(label: 'leading', on: {'leading': 'plus'});
    final props = {'leading': 'plus', 'size': 'md'};
    expect(flag.apply(props, value: false), {'size': 'md'});
    expect(props, {'leading': 'plus', 'size': 'md'});
    expect(flag.isOn(flag.apply(props, value: true)), isTrue);
  });

  test('버튼 코드 — 속성이 코드에 그대로 나온다', () {
    final spec = kDocsPlaygrounds['button']!;
    final code = spec.code({...spec.initial, 'trailing': 'arrow-right', 'enabled': 'false'}, spec.label);
    expect(code, contains('size: CoreComponentSize.lg,'));
    expect(code, contains('leading: Icon(LucideIcons.plus),'));
    expect(code, contains('trailing: Icon(LucideIcons.arrowRight),'));
    expect(code, contains('enabled: false,'));
    expect(code, contains("child: Text('저장하기'),"));
  });

  test('페이지 레지스트리가 lib/pages 의 폴더와 같다', () {
    final outputs = renderPageRegistry(Directory('lib/pages'));
    for (final MapEntry(key: path, value: content) in outputs.entries) {
      expect(File(path).readAsStringSync(), content, reason: '$path 가 낡았습니다 — dart run tool/gen_page_registry.dart');
    }
  });

  test('장면 이름은 페이지 슬러그로 시작한다', () {
    final slugs = {for (final folder in findPageFolders(Directory('lib/pages'))) folder.slug};
    for (final name in [...kWebDocDemos.keys, ...kFlutterDocDemos.keys]) {
      expect(slugs, contains(name.split('/').first), reason: name);
    }
  });
}
