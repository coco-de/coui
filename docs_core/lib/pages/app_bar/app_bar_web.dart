/// AppBar 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="app-bar/...">` 가 읽는다. 같은 이름의 Flutter 파일(`app_bar_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'app_bar_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _appBar;

/// 장면 이름(`app-bar/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'app-bar/anatomy': () => _anatomySized(_sample(marked: true)),
  'app-bar/centered': () => _sized(
    AppBar(
      centerTitle: true,
      leading: [_back()],
      title: Text('주문 상세'),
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
      title: Text('대시보드'),
      subtitle: const Text('오늘 업데이트').bodySmall.onSurfaceVariant,
    ),
  ),
  'app-bar/glass': () => _sized(
    AppBar(
      leading: [_back()],
      title: Text('보관함'),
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
      div(
        styles: Styles(
          raw: {'display': 'flex', 'align-items': 'flex-start', 'gap': spaceCss(CoreSpace.space8)},
        ),
        [
          div(
            styles: Styles(raw: {'flex': '1', 'min-width': '0'}),
            [
              AppBar(
                actionsAxis: CoreAxis.vertical,
                leading: leading,
                title: Text('제목'),
                trailing: trailing,
              ),
            ],
          ),
          ToolbarGroup(ariaLabel: '페이지 동작', direction: CoreAxis.vertical, children: [...leading, ...trailing]),
        ],
      ),
    );
  },
  'app-bar/related-navigation-bar': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(220)})'}),
    [
      NavigationBar(
        selectedIndex: 0,
        onSelected: (_) {},
        items: [
          CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
          CoreNavigationBarItem.destination(icon: Icon(LucideIcons.user), label: '내 정보'),
        ],
      ),
    ],
  ),
  'app-bar/related-toolbar-group': () => ToolbarGroup(
    ariaLabel: '도구',
    children: [_icon(LucideIcons.search, '검색'), _settings()],
  ),
  'app-bar/related-bottom-action-bar': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(220)})'}),
    [
      BottomActionBar(
        primaryAction: Button(onPressed: () {}, child: Text('저장')),
      ),
    ],
  ),
};

Component _appBar(Map<String, String> props, String? label) => _sized(
  _sample(
    variant: page.appBarDemoVariant(props),
    center: previewFlag(props, 'center'),
    divider: previewFlag(props, 'divider'),
    elevated: previewFlag(props, 'elevated'),
    title: label,
  ),
);

Component _sample({
  CoreAppBarVariant variant = CoreAppBarVariant.standard,
  bool center = false,
  bool divider = true,
  bool elevated = false,
  String? title,
  bool marked = false,
}) {
  final prominent = variant == CoreAppBarVariant.prominent;
  final size = variant == CoreAppBarVariant.dense ? CoreComponentSize.sm : CoreComponentSize.md;
  final text = Text(title ?? page.appBarDemoTitle(variant));

  return AppBar(
    variant: variant,
    centerTitle: center,
    showDivider: divider,
    elevated: elevated,
    leading: prominent ? const [] : [_back(size: size)],
    title: marked
        ? span(
            attributes: {'data-docs-part': 'title'},
            // 가운데 칸의 폭까지 늘어나지 않게 글자 폭만 차지한다.
            styles: Styles(raw: {'align-self': 'flex-start'}),
            [text],
          )
        : text,
    trailing: [if (prominent) _quietAction(page.appBarDemoTextAction) else _settings(size: size)],
  );
}

Component _back({CoreComponentSize size = CoreComponentSize.md}) =>
    _icon(LucideIcons.arrowLeft, page.appBarDemoBackName, size: size);

Component _settings({CoreComponentSize size = CoreComponentSize.md}) =>
    _icon(LucideIcons.settings, page.appBarDemoSettingsName, size: size);

/// 아이콘 버튼 — 이름은 `aria-label` 로 붙인다.
Component _icon(IconName icon, String name, {CoreComponentSize size = CoreComponentSize.md}) => Button(
  variant: CoreButtonVariant.plain,
  size: size,
  onPressed: () {},
  attributes: {'aria-label': name},
  child: Icon(icon),
);

Component _textAction(String text, {CoreComponentSize size = CoreComponentSize.sm}) =>
    Button(variant: CoreButtonVariant.ghost, size: size, onPressed: () {}, child: Text(text));

/// 글자색을 한 단계 옅게 한 글자 행동.
Component _quietAction(String text) => Button(
  variant: CoreButtonVariant.ghost,
  buttonStyle: const CoreButtonStyle(foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant)),
  onPressed: () {},
  child: Text(text),
);

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.appBarDemoWidth)})'}),
  [child],
);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'width': 'min(${pinnedLengthCss(page.appBarDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);
