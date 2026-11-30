import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// Navigation 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kNavigationCatalogPreviews = {
  'app-bar': (context) => _appBar(),
  'dock': (context) => _dock(),
  'tabs': (context) => _tabs(),
  'navigation-bar': (context) => _navigationBar(),
  'sidebar': (context) => _sidebar(),
  'breadcrumb': (context) => _breadcrumb(),
  'pagination': (context) => _pagination(),
  'switcher': (context) => _switcher(),
};

/// 연출용 막대 — [width] · [height] 는 간격 스케일의 단계다.
Component _bar(int width, int height) => Skeleton(
  width: 'var(--coui-space-$width)',
  height: 'var(--coui-space-$height)',
);

/// 무대보다 넓은 구성 — 줄바꿈 없이 좌우로 똑같이 넘친다.
Component _overhang(Component child) => catalogWide(
  div(styles: const Styles(raw: {'flex': 'none', 'white-space': 'nowrap'}), [child]),
);

Component _appBar() => div(
  classes: 'flex flex-col w-full',
  styles: const Styles(
    raw: {
      'gap': 'var(--coui-space-16)',
      'padding-bottom': 'var(--coui-space-24)',
    },
  ),
  [
    const AppBar(
      variant: CoreAppBarVariant.dense,
      centerTitle: true,
      leading: [
        Icon(
          LucideIcons.arrowLeft,
          iconStyle: CoreIconStyle(size: CoreIconSize.size20),
        ),
      ],
      title: Text('알림'),
      trailing: [
        Icon(
          LucideIcons.ellipsis,
          iconStyle: CoreIconStyle(size: CoreIconSize.size20),
        ),
      ],
    ),
    div(
      classes: 'flex flex-col items-start',
      styles: const Styles(raw: {'gap': 'var(--coui-space-10)'}),
      [_bar(168, 6), _bar(128, 6)],
    ),
  ],
);

Component _dock() => const Dock(
  size: CoreDockSize.sm,
  // 디자인의 막대는 내용만큼의 폭 · 높이다.
  dockStyle: CoreDockStyle(height: CoreSize.size36),
  css: Styles(raw: {'width': 'max-content'}),
  items: [
    CoreDockItemData<Component>(icon: Icon(LucideIcons.house), isActive: true),
    CoreDockItemData<Component>(icon: Icon(LucideIcons.search)),
    CoreDockItemData<Component>(icon: Icon(LucideIcons.inbox)),
    CoreDockItemData<Component>(icon: Icon(LucideIcons.calendar)),
    CoreDockItemData<Component>(icon: Icon(LucideIcons.image)),
  ],
);

Component _tabs() => div(classes: 'w-full', [
  Tabs(
    variant: CoreTabVariant.underline,
    size: CoreTabsSize.sm,
    expand: true,
    swipeable: false,
    selectedIndex: 0,
    // 핸들러가 없으면 킷이 탭을 비활성 색으로 그린다.
    onChanged: (_) {},
    tabsStyle: const CoreTabsStyle(
      contentTextStyle: CoreTextStyle.token(CoreTextStyles.labelMedium),
    ),
    tabs: const [
      CoreTabItem(label: '개요'),
      CoreTabItem(label: '사용법'),
      CoreTabItem(label: 'API'),
    ],
  ),
]);

/// 축소(85%)가 루트 전체에 걸리므로 연출 막대는 축소 전 단계로 적는다.
Component _navigationBar() => div(classes: 'flex flex-col w-full', [
  div(
    classes: 'flex flex-col items-start',
    styles: const Styles(
      raw: {
        'gap': 'var(--coui-space-12)',
        'padding': 'var(--coui-space-20) var(--coui-space-24)',
      },
    ),
    [_bar(184, 8), _bar(144, 8), _bar(168, 8), _bar(120, 8)],
  ),
  const NavigationBar(
    selectedIndex: 0,
    labelMode: CoreNavigationLabelMode.all,
    items: [
      CoreNavigationBarItem.destination(
        icon: Icon(LucideIcons.house),
        label: '홈',
      ),
      CoreNavigationBarItem.destination(
        icon: Icon(LucideIcons.search),
        label: '검색',
      ),
      CoreNavigationBarItem.destination(
        icon: Icon(LucideIcons.bell),
        label: '알림',
      ),
      CoreNavigationBarItem.destination(
        icon: Icon(LucideIcons.heart),
        label: '내 정보',
      ),
    ],
  ),
]);

/// 앱 창(연출) 안의 사이드바와 본문 자리 막대. 무대 밖으로 잘리는 행은 싣지 않는다.
Component _sidebar() => _overhang(
  div(
    classes:
        'flex overflow-hidden border border-outline-subtle bg-surface '
        'rounded-${CoreRadius.scale.radius16}',
    styles: const Styles(
      raw: {'height': 'var(--coui-space-160)', 'width': 'calc(var(--coui-space-256) + var(--coui-space-56))'},
    ),
    [
      const Sidebar(
        // 창 높이에 네 행이 스크롤 없이 들어가도록 아래 여백만 뺀다.
        sidebarStyle: CoreSidebarStyle(
          bodyPadding: CoreEdgeInsets.only(
            left: CoreSpace.space16,
            top: CoreSpace.space4,
            right: CoreSpace.space16,
          ),
        ),
        children: [
          SidebarItem(
            leading: Icon(LucideIcons.layoutDashboard),
            label: Text('대시보드'),
            selected: true,
            enabled: true,
          ),
          SidebarItem(
            leading: Icon(LucideIcons.inbox),
            label: Text('받은 함'),
            count: Badge(form: CoreBadgeForm.count, child: Text('3')),
            enabled: true,
          ),
          SidebarItem(
            leading: Icon(LucideIcons.kanban),
            label: Text('작업 보드'),
            enabled: true,
          ),
          SidebarItem(
            leading: Icon(LucideIcons.bell),
            label: Text('알림'),
            dot: true,
            enabled: true,
          ),
        ],
      ),
      div(
        classes: 'flex flex-col items-start shrink-0',
        styles: const Styles(
          raw: {
            'width': 'var(--coui-size-64)',
            'gap': 'var(--coui-space-16)',
            'padding': 'var(--coui-space-18) var(--coui-space-14) 0',
          },
        ),
        [
          _bar(32, 12),
          div(
            classes: 'flex flex-col items-start',
            styles: const Styles(raw: {'gap': 'var(--coui-space-10)'}),
            [_bar(36, 8), _bar(32, 8), _bar(36, 8), _bar(24, 8)],
          ),
          _bar(36, 20),
        ],
      ),
    ],
  ),
);

Component _breadcrumb() => _overhang(
  const Breadcrumb(
    enabled: true,
    items: [
      CoreBreadcrumbItem(label: 'Home'),
      CoreBreadcrumbItem(label: 'Components'),
      CoreBreadcrumbItem(label: 'Button'),
    ],
  ),
);

Component _pagination() => _overhang(
  Pagination(page: 5, totalPages: 10, onPageChanged: (_) {}),
);

/// 디자인의 Switcher 는 카드 안에 보기와 점 표시를 함께 그린다 — 킷의 `Switcher` 는
/// 보기만 그리므로 카드와 점은 `OutlinedContainer` · `DotIndicator` 로 합성한다.
Component _switcher() => OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    borderColor: CoreColor.token(CoreColors.outlineSubtle),
    borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
    padding: CoreEdgeInsets.all(CoreSpace.space18),
  ),
  classes: 'flex flex-col items-center shrink-0',
  css: const Styles(
    raw: {'width': 'var(--coui-space-240)', 'gap': 'var(--coui-space-14)'},
  ),
  child: Component.fragment([
    div(
      classes: 'w-full',
      styles: const Styles(raw: {'height': 'var(--coui-size-80)'}),
      [
        Switcher(
          index: 1,
          gestureEnabled: false,
          items: [
            for (final label in const ['1', '2', '3']) _pane(label),
          ],
        ),
      ],
    ),
    DotIndicator(
      index: 1,
      length: 3,
      size: CoreDotIndicatorSize.sm,
      dotIndicatorStyle: const CoreDotIndicatorStyle(
        padding: CoreEdgeInsets.zero,
        spacing: CoreSpace.space8,
      ),
    ),
  ]),
);

Component _pane(String label) => div(
  classes:
      'flex h-full items-center justify-center bg-surface-container '
      'text-on-surface-subtle rounded-${CoreRadius.scale.radius8}',
  [Text(label).titleLarge],
);
