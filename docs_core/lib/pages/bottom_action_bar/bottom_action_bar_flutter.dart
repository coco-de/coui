/// BottomActionBar 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="bottom-action-bar/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`bottom_action_bar_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'bottom_action_bar_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _bottomActionBar;

/// 장면 이름(`bottom-action-bar/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'bottom-action-bar/anatomy': () => _sized(_sample()),
  'bottom-action-bar/related-dock': () => const SizedBox(
    width: 180,
    child: Dock(
      items: [
        CoreDockItemData<Widget>(icon: Icon(LucideIcons.house), label: '홈', isActive: true),
        CoreDockItemData<Widget>(icon: Icon(LucideIcons.user), label: '내 정보'),
      ],
    ),
  ),
  'bottom-action-bar/related-button': () =>
      Button(onPressed: () {}, child: const Text(page.bottomActionBarDemoPrimary)),
  'bottom-action-bar/related-page-header': () => const SizedBox(
    width: 180,
    child: PageHeader(headingLevel: 3, title: Text('설정')),
  ),
};

Widget _bottomActionBar(Map<String, String> props, String? label) => _sized(
  _sample(
    layout: page.bottomActionBarDemoLayout(props),
    description: previewFlag(props, 'description'),
    secondary: previewFlag(props, 'secondary'),
    divider: previewFlag(props, 'divider'),
    primaryLabel: label,
  ),
);

Widget _sample({
  CoreBottomActionBarLayout layout = CoreBottomActionBarLayout.vertical,
  bool description = true,
  bool secondary = true,
  bool divider = true,
  String? primaryLabel,
}) {
  final summary = page.bottomActionBarHasSummary(layout);

  return BottomActionBar(
    layout: layout,
    showDivider: divider,
    description: description ? const Text(page.bottomActionBarDemoNote) : null,
    summaryLabel: summary ? const Text(page.bottomActionBarDemoSummaryLabel) : null,
    summaryValue: summary ? const Text(page.bottomActionBarDemoSummaryValue) : null,
    primaryAction: Button(
      size: layout == CoreBottomActionBarLayout.summaryCompact ? CoreComponentSize.lg : CoreComponentSize.xl,
      onPressed: () {},
      child: Text(primaryLabel ?? (summary ? page.bottomActionBarDemoPay : page.bottomActionBarDemoPrimary)),
    ),
    secondaryAction: !summary && secondary ? _secondary(layout) : null,
  );
}

Widget _secondary(CoreBottomActionBarLayout layout) => layout == CoreBottomActionBarLayout.icon
    ? Semantics(
        label: page.bottomActionBarDemoIconName,
        child: Button(
          variant: CoreButtonVariant.secondary,
          shape: CoreButtonShape.square,
          size: CoreComponentSize.xl,
          onPressed: () {},
          child: const Icon(LucideIcons.heart),
        ),
      )
    : Button(
        variant: _secondaryVariant(layout),
        size: layout == CoreBottomActionBarLayout.vertical ? CoreComponentSize.lg : CoreComponentSize.xl,
        onPressed: () {},
        child: const Text(page.bottomActionBarDemoSecondary),
      );

CoreButtonVariant _secondaryVariant(CoreBottomActionBarLayout layout) =>
    layout == CoreBottomActionBarLayout.vertical ? CoreButtonVariant.ghost : CoreButtonVariant.secondary;

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.bottomActionBarDemoWidth, child: child);
