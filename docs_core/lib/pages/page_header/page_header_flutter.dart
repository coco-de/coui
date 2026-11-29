/// PageHeader 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="page-header/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`page_header_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'page_header_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _pageHeader;

/// 장면 이름(`page-header/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'page-header/anatomy': () => _sized(_sample()),
  'page-header/wrap': () => _captionedStack([
    ('부모 폭 360', _sized(_sample())),
    ('부모 폭 240', _sized(_sample(), width: page.pageHeaderNarrowWidth)),
    ('부모 폭 150', _sized(_sample(primary: page.pageHeaderDemoLongPrimary), width: page.pageHeaderNarrowestWidth)),
  ]),
  'page-header/related-panel-header': () => const SizedBox(
    width: 180,
    child: PanelHeader(headingLevel: page.pageHeaderDemoHeadingLevel, title: Text('최근 파일')),
  ),
  'page-header/related-button': () => Button(onPressed: () {}, child: const Text(page.pageHeaderDemoPrimary)),
};

Widget _pageHeader(Map<String, String> props, String? label) => _sized(
  _sample(
    title: label,
    eyebrow: previewFlag(props, 'eyebrow'),
    description: previewFlag(props, 'description'),
    actions: page.pageHeaderDemoActions(props),
  ),
  width: previewFlag(props, 'narrow') ? page.pageHeaderNarrowWidth : page.pageHeaderDemoWidth,
);

Widget _sample({
  String? title,
  bool eyebrow = true,
  bool description = true,
  page.PageHeaderDemoActions actions = page.PageHeaderDemoActions.two,
  String primary = page.pageHeaderDemoPrimary,
}) => PageHeader(
  headingLevel: page.pageHeaderDemoHeadingLevel,
  eyebrow: eyebrow ? const Text(page.pageHeaderDemoEyebrow) : null,
  title: Text(title ?? page.pageHeaderDemoTitle),
  description: description ? const Text(page.pageHeaderDemoDescription) : null,
  actions: [
    if (actions == page.PageHeaderDemoActions.two)
      Button(variant: CoreButtonVariant.secondary, onPressed: () {}, child: const Text(page.pageHeaderDemoSecondary)),
    if (actions != page.PageHeaderDemoActions.none) Button(onPressed: () {}, child: Text(primary)),
  ],
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child, {double width = page.pageHeaderDemoWidth}) => SizedBox(width: width, child: child);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Widget _captionedStack(List<(String, Widget)> entries) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CoreSpace.space24,
  children: [
    for (final (caption, child) in entries)
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CoreSpace.space8,
        children: [Text(caption).labelSmall.onSurfaceVariant, child],
      ),
  ],
);
