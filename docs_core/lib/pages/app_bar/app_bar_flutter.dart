/// AppBar 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="app-bar/...">` 가 읽는다. 같은 이름의 Web 파일(`app_bar_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'app_bar_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _appBar;

/// 장면 이름(`app-bar/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'app-bar/anatomy': () => _sized(_sample()),
  'app-bar/centered': () => _sized(
    AppBar(
      centerTitle: true,
      leading: [_back()],
      title: const Text('주문 상세'),
      trailing: [_textAction('공유'), _textAction('편집')],
    ),
  ),
  'app-bar/text-actions': () => _sized(
    AppBar(
      leading: [_textAction('뒤로', size: CoreComponentSize.md)],
      trailing: [_quietAction(page.appBarDemoTextAction)],
    ),
  ),
  'app-bar/title-column': () => _sized(
    AppBar(
      leading: [_back()],
      title: const Text('대시보드'),
      subtitle: const Text('오늘 업데이트').bodySmall.onSurfaceVariant,
    ),
  ),
  'app-bar/glass': () => _sized(
    AppBar(
      leading: [_back()],
      title: const Text('보관함'),
      trailing: [_icon(LucideIcons.search, '검색'), _settings()],
      appBarStyle: const CoreAppBarStyle(surfaceStyle: CoreSurfaceStyleId.liquidGlass),
    ),
  ),
  'app-bar/actions-axis': () {
    final leading = [_back()];
    final trailing = [
      _icon(LucideIcons.share2, '공유'),
      BarAction(axisBehavior: CoreBarActionAxisBehavior.horizontalOnly, child: _textAction('편집')),
    ];
    return _sized(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CoreSpace.space8,
        children: [
          Expanded(
            child: AppBar(
              actionsAxis: CoreAxis.vertical,
              leading: leading,
              title: const Text('제목'),
              trailing: trailing,
            ),
          ),
          ToolbarGroup(ariaLabel: '페이지 동작', direction: CoreAxis.vertical, children: [...leading, ...trailing]),
        ],
      ),
    );
  },
  'app-bar/related-navigation-bar': () => SizedBox(
    width: 220,
    child: NavigationBar(
      selectedIndex: 0,
      onSelected: (_) {},
      items: const [
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.user), label: '내 정보'),
      ],
    ),
  ),
  'app-bar/related-toolbar-group': () => ToolbarGroup(
    ariaLabel: '도구',
    children: [_icon(LucideIcons.search, '검색'), _settings()],
  ),
  'app-bar/related-bottom-action-bar': () => SizedBox(
    width: 220,
    child: BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: const Text('저장')),
    ),
  ),
};

Widget _appBar(Map<String, String> props, String? label) => _sized(
  _sample(
    variant: page.appBarDemoVariant(props),
    center: previewFlag(props, 'center'),
    divider: previewFlag(props, 'divider'),
    elevated: previewFlag(props, 'elevated'),
    title: label,
  ),
);

Widget _sample({
  CoreAppBarVariant variant = CoreAppBarVariant.standard,
  bool center = false,
  bool divider = true,
  bool elevated = false,
  String? title,
}) {
  final prominent = variant == CoreAppBarVariant.prominent;
  final size = variant == CoreAppBarVariant.dense ? CoreComponentSize.sm : CoreComponentSize.md;

  return AppBar(
    variant: variant,
    centerTitle: center,
    showDivider: divider,
    elevated: elevated,
    leading: prominent ? const [] : [_back(size: size)],
    title: Text(title ?? page.appBarDemoTitle(variant)),
    trailing: [if (prominent) _quietAction(page.appBarDemoTextAction) else _settings(size: size)],
  );
}

Widget _back({CoreComponentSize size = CoreComponentSize.md}) =>
    _icon(LucideIcons.arrowLeft, page.appBarDemoBackName, size: size);

Widget _settings({CoreComponentSize size = CoreComponentSize.md}) =>
    _icon(LucideIcons.settings, page.appBarDemoSettingsName, size: size);

/// 아이콘 버튼 — 이름은 `Semantics` 로 붙인다.
Widget _icon(IconName icon, String name, {CoreComponentSize size = CoreComponentSize.md}) => Semantics(
  label: name,
  child: Button(variant: CoreButtonVariant.plain, size: size, onPressed: () {}, child: Icon(icon)),
);

Widget _textAction(String text, {CoreComponentSize size = CoreComponentSize.sm}) =>
    Button(variant: CoreButtonVariant.ghost, size: size, onPressed: () {}, child: Text(text));

/// 글자색을 한 단계 옅게 한 글자 행동.
Widget _quietAction(String text) => Button(
  variant: CoreButtonVariant.ghost,
  buttonStyle: const CoreButtonStyle(foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant)),
  onPressed: () {},
  child: Text(text),
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.appBarDemoWidth, child: child);
