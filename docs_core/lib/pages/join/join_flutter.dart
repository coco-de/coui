/// Join 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="join/...">` 가 읽는다. 같은 이름의 Web 파일(`join_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'join_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _join;

/// 장면 이름(`join/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'join/anatomy': () => Join(children: [for (final text in page.joinDemoLabels) _button(text)]),
  'join/directions': () => _captionedStack([
    ('가로(기본)', Join(children: [for (final text in page.joinDemoLabels) _button(text)])),
    ('vertical: true', Join(vertical: true, children: [for (final text in page.joinDemoLabels) _button(text)])),
  ]),
  'join/input': () => Join(
    children: [
      SizedBox(
        width: page.joinDemoFieldWidth,
        child: TextField(placeholder: const Text(page.joinDemoPlaceholder)),
      ),
      _button('구독'),
    ],
  ),
  'join/radius': () => _captionedStack([
    ('radius0', Join(children: [for (final text in page.joinDemoLabels) _button(text)]).radius0),
    ('radius10(기본)', Join(children: [for (final text in page.joinDemoLabels) _button(text)])),
    ('radius9999', Join(children: [for (final text in page.joinDemoLabels) _button(text)]).radius9999),
  ]),
  'join/related-button': () => _button('저장'),
  'join/related-text-field': () => SizedBox(width: 180, child: TextField(placeholder: const Text('검색'))),
};

Widget _join(Map<String, String> props, String? label) => Join(
  vertical: page.joinDemoVertical(props),
  joinStyle: CoreJoinStyle(borderRadius: CoreBorderRadius.all(page.joinDemoRadius(props))),
  children: [for (final text in page.joinDemoLabels) _button(text)],
);

Button _button(String text) => Button(variant: CoreButtonVariant.outline, onPressed: () {}, child: Text(text));

/// 위에 이름을 단 조각을 세로로 쌓는다.
Widget _captionedStack(List<(String, Widget)> entries) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: CoreSpace.space24,
  children: [
    for (final (caption, child) in entries)
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CoreSpace.space8,
        children: [Text(caption).labelSmall.onSurfaceVariant, child],
      ),
  ],
);
