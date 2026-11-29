/// PanelHeader 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="panel-header/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`panel_header_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'panel_header_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _panelHeader;

/// 장면 이름(`panel-header/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'panel-header/anatomy': () => _sized(_sample()),
  'panel-header/wrap': () => _captionedStack([
    ('부모 폭 360', _sized(_sample())),
    ('부모 폭 200', _sized(_sample(), width: page.panelHeaderNarrowWidth)),
  ]),
  'panel-header/in-card': () => _sized(
    Card(
      variant: CoreCardVariant.outlined,
      cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
      header: _sample(),
      body: const Text('파일 3개'),
    ),
  ),
  'panel-header/related-page-header': () => const SizedBox(
    width: 180,
    child: PageHeader(title: Text('프로젝트')),
  ),
  'panel-header/related-card': () => const Card(
    variant: CoreCardVariant.outlined,
    body: Text('카드 본문'),
  ),
  'panel-header/related-button': () => Button(
    variant: CoreButtonVariant.plain,
    size: CoreComponentSize.sm,
    onPressed: () {},
    child: const Text(page.panelHeaderDemoAction),
  ),
};

Widget _panelHeader(Map<String, String> props, String? label) => _sized(
  _sample(title: label, action: previewFlag(props, 'action')),
  width: previewFlag(props, 'narrow') ? page.panelHeaderNarrowWidth : page.panelHeaderDemoWidth,
);

Widget _sample({String? title, bool action = true}) => PanelHeader(
  headingLevel: page.panelHeaderDemoHeadingLevel,
  title: Text(title ?? page.panelHeaderDemoTitle),
  action: action
      ? Button(
          variant: CoreButtonVariant.plain,
          size: CoreComponentSize.sm,
          onPressed: () {},
          trailing: const Icon(LucideIcons.chevronRight, iconStyle: CoreIconStyle(size: CoreIconSize.size14)),
          child: const Text(page.panelHeaderDemoAction),
        )
      : null,
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child, {double width = page.panelHeaderDemoWidth}) => SizedBox(width: width, child: child);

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
