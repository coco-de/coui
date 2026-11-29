/// Scaffold 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="scaffold/...">` 가 읽는다. 같은 이름의 Flutter 파일
/// (`scaffold_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// Web 의 `Scaffold` 는 부모 높이를 최소 높이로 삼으므로 모든 화면을 폭과
/// 높이를 정한 상자에 그린다. 장면의 Scaffold 는 문서 페이지 안의 그림이라
/// `mainLandmark: false` 로 둔다. 구조 번호는 `data-docs-part` 표지와 진행
/// 막대의 역할을 가리킨다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'scaffold_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _scaffold;

/// 장면 이름(`scaffold/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'scaffold/anatomy': _anatomy,
  'scaffold/loading': _loading,
  'scaffold/sidebar': _withSidebar,
  'scaffold/chain': _chain,
  'scaffold/related-navigation-bar': () => _related(
    NavigationBar(
      mode: CoreNavigationBarMode.bar,
      selectedIndex: 0,
      onSelected: (_) {},
      labelMode: CoreNavigationLabelMode.all,
      items: [
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.search), label: '검색'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.settings), label: '설정'),
      ],
    ),
  ),
  'scaffold/related-card': () => _related(
    Card(header: Text(page.kScaffoldRelatedCardTitle), body: Text(page.kScaffoldRelatedCardBody)),
  ),
  'scaffold/related-bottom-action-bar': () => _related(
    BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: const Text(page.kScaffoldRelatedAction)),
    ),
  ),
};

Component _scaffold(Map<String, String> props, String? label) => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(headerBorderColor: CoreColor.transparent),
    headers: [_header()],
    sidebar: previewFlag(props, 'sidebar') ? _sideMenu() : null,
    footers: previewFlag(props, 'footers') ? _footers() : const [],
    floatingActionButtonLocation: page.scaffoldPreviewFabLocation(props),
    floatingActionButton: previewFlag(props, 'floatingActionButton') ? _fab() : null,
    loadingProgress: page.scaffoldPreviewLoadingProgress(props),
    loadingProgressIndeterminate: page.scaffoldPreviewIndeterminate(props),
    child: _body(),
  ),
  height: page.kScaffoldScreenHeight,
);

Component _anatomy() => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(
      headerBorderColor: CoreColor.transparent,
      fabPadding: page.kScaffoldAnatomyFabPadding,
    ),
    headers: [_header(attributes: _part('header'))],
    sidebar: _sideMenu(attributes: _part('sidebar')),
    footers: _footers(attributes: _part('footer')),
    floatingActionButton: div(attributes: _part('fab'), [_fab()]),
    loadingProgress: page.kScaffoldSceneProgress,
    child: _body(attributes: _part('body')),
  ),
  height: page.kScaffoldScreenHeight,
  // 구조 무대의 대상 상자는 내용 폭을 따르므로 `100%` 로는 폭이 정해지지 않는다 —
  // 좁은 화면에서는 화면 폭에서 문서 여백을 뺀 값이 상한이다.
  width: 'min(${pinnedLengthCss(page.kScaffoldSceneWidth)}, calc(100vw - 8rem))',
);

Component _loading() => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(headerBorderColor: CoreColor.transparent),
    headers: [_header()],
    loadingProgress: page.kScaffoldSceneProgress,
    child: _body(),
  ),
  height: page.kScaffoldLoadingScreenHeight,
);

Component _withSidebar() => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(headerBorderColor: CoreColor.transparent),
    headers: [_header()],
    sidebar: _sideMenu(),
    child: _body(),
  ),
  height: page.kScaffoldShortScreenHeight,
);

/// 체인 예제와 같은 구성 — 문서의 체인 코드가 그리는 화면을 높이를 정한 상자에
/// 그린다.
Component _chain() => _screen(
  Scaffold(
        mainLandmark: false,
        headers: [
          AppBar(
            title: const Text(page.kScaffoldTitle).titleMedium,
            trailing: const [Icon(LucideIcons.settings)],
          ),
        ],
        footers: [
          AppBar(
            title: const Text(page.kScaffoldStatus).bodySmall.onSurfaceVariant,
          ),
        ],
        child: div(
          classes: 'flex items-center justify-center flex-1',
          [const Text(page.kScaffoldBody)],
        ),
      )
      .withStyle(
        const CoreScaffoldStyle(
          headerBorderColor: CoreColor.token(CoreColors.outline),
          headerBorderWidth: CoreStrokeWidth.stroke2,
        ),
      )
      .surfaceContainer,
  height: page.kScaffoldShortScreenHeight,
);

/// 화면 하나 — 폭은 최대 [page.kScaffoldSceneWidth] 로 줄어들고 높이는
/// [height] 다. 선은 문서가 상자의 경계를 보이려고 그린다.
Component _screen(Component child, {required double height, String? width}) => div(
  styles: Styles(
    raw: {
      'width': width ?? 'min(100%, ${pinnedLengthCss(page.kScaffoldSceneWidth)})',
      'height': pinnedLengthCss(height),
      'overflow': 'hidden',
      'border': 'var(--coui-stroke-width-1) solid ${const CoreColor.token(CoreColors.outlineVariant).toValue()}',
      'border-radius': radiusCss(CoreRadius.radius12),
    },
  ),
  [child],
);

/// 관련 컴포넌트 카드의 폭을 정하는 상자.
Component _related(Component child) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(page.kScaffoldRelatedWidth), 'max-width': '100%'}),
  [child],
);

/// 구조 번호가 가리키는 표지.
Map<String, String> _part(String name) => {'data-docs-part': name};

Component _header({Map<String, String>? attributes}) => AppBar(
  attributes: attributes,
  variant: CoreAppBarVariant.compact,
  title: const Text(page.kScaffoldTitle),
  trailing: const [Icon(LucideIcons.settings)],
);

/// 푸터 두 칸 — 푸터에는 경계선 필드가 없어 `Divider` 를 한 칸으로 쌓는다.
List<Component> _footers({Map<String, String>? attributes}) => [
  const Divider(),
  AppBar(
    attributes: attributes,
    variant: CoreAppBarVariant.dense,
    title: const Text(page.kScaffoldStatus).bodySmall.onSurfaceVariant,
    showDivider: false,
  ),
];

Component _sideMenu({Map<String, String>? attributes}) => Frame(
  attributes: attributes,
  width: page.kScaffoldSidebarWidth,
  padding: const CoreEdgeInsets.all(CoreSpace.space12),
  backgroundColor: const CoreColor.token(CoreColors.surfaceContainer),
  direction: CoreFrameDirection.column,
  gap: CoreSpace.space12,
  a11y: const CoreFrameA11y(role: CoreSemanticRole.navigation, label: page.kScaffoldSidebarLabel),
  children: [for (final item in page.kScaffoldSidebarItems) Text(item).labelMedium.onSurface],
);

Component _fab() => Fab(trigger: const Icon(LucideIcons.plus), onPressed: () {});

/// 본문 — `flex: 1` 로 Scaffold 본문 칸의 남은 높이를 채운다.
Component _body({Map<String, String>? attributes}) => div(
  attributes: attributes,
  styles: const Styles(
    raw: {'flex': '1', 'display': 'flex', 'align-items': 'center', 'justify-content': 'center'},
  ),
  [const Text(page.kScaffoldBody).bodyMedium.onSurfaceVariant],
);
