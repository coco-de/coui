/// BottomActionBar 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="bottom-action-bar/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`bottom_action_bar_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'bottom_action_bar_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _bottomActionBar;

/// 장면 이름(`bottom-action-bar/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'bottom-action-bar/anatomy': () => _anatomySized(_sample(marked: true)),
  'bottom-action-bar/related-dock': () => _sized(
    Dock(
      items: [
        CoreDockItemData<Component>(icon: Icon(LucideIcons.house), label: '홈', isActive: true),
        CoreDockItemData<Component>(icon: Icon(LucideIcons.user), label: '내 정보'),
      ],
    ),
  ),
  'bottom-action-bar/related-button': () => Button(onPressed: () {}, child: Text(page.bottomActionBarDemoPrimary)),
  'bottom-action-bar/related-page-header': () => PageHeader(headingLevel: 3, title: Text('설정')),
};

Component _bottomActionBar(Map<String, String> props, String? label) => _sized(
  _sample(
    layout: page.bottomActionBarDemoLayout(props),
    description: previewFlag(props, 'description'),
    secondary: previewFlag(props, 'secondary'),
    divider: previewFlag(props, 'divider'),
    primaryLabel: label,
  ),
);

Component _sample({
  CoreBottomActionBarLayout layout = CoreBottomActionBarLayout.vertical,
  bool description = true,
  bool secondary = true,
  bool divider = true,
  String? primaryLabel,
  bool marked = false,
}) {
  final summary = page.bottomActionBarHasSummary(layout);
  Component mark(String name, Component child) => marked ? span(attributes: {'data-docs-part': name}, [child]) : child;

  return BottomActionBar(
    layout: layout,
    showDivider: divider,
    description: description ? mark('description', Text(page.bottomActionBarDemoNote)) : null,
    summaryLabel: summary ? Text(page.bottomActionBarDemoSummaryLabel) : null,
    summaryValue: summary ? Text(page.bottomActionBarDemoSummaryValue) : null,
    primaryAction: Button(
      size: layout == CoreBottomActionBarLayout.summaryCompact ? CoreComponentSize.lg : CoreComponentSize.xl,
      onPressed: () {},
      attributes: marked ? {'data-docs-part': 'primary'} : null,
      child: Text(primaryLabel ?? (summary ? page.bottomActionBarDemoPay : page.bottomActionBarDemoPrimary)),
    ),
    secondaryAction: !summary && secondary ? _secondary(layout, marked: marked) : null,
  );
}

Component _secondary(CoreBottomActionBarLayout layout, {required bool marked}) {
  final part = marked ? {'data-docs-part': 'secondary'} : <String, String>{};
  return layout == CoreBottomActionBarLayout.icon
      ? Button(
          variant: CoreButtonVariant.secondary,
          shape: CoreButtonShape.square,
          size: CoreComponentSize.xl,
          onPressed: () {},
          attributes: {...part, 'aria-label': page.bottomActionBarDemoIconName},
          child: Icon(LucideIcons.heart),
        )
      : Button(
          variant: _secondaryVariant(layout),
          size: layout == CoreBottomActionBarLayout.vertical ? CoreComponentSize.lg : CoreComponentSize.xl,
          onPressed: () {},
          attributes: part,
          child: Text(page.bottomActionBarDemoSecondary),
        );
}

CoreButtonVariant _secondaryVariant(CoreBottomActionBarLayout layout) =>
    layout == CoreBottomActionBarLayout.vertical ? CoreButtonVariant.ghost : CoreButtonVariant.secondary;

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.bottomActionBarDemoWidth)})'}),
  [child],
);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'width':
          'min(${pinnedLengthCss(page.bottomActionBarDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);
