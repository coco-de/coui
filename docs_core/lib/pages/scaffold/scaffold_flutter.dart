/// Scaffold 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="scaffold/...">` 가 읽는다. 같은 이름의 Web 파일
/// (`scaffold_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// Flutter 의 `Scaffold` 는 높이가 정해진 부모가 필요하므로 모든 화면을 폭과
/// 높이를 정한 상자에 그린다. 장면의 Scaffold 는 문서 화면 안의 그림이라
/// `mainLandmark: false` 로 둔다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'scaffold_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _scaffold;

/// 장면 이름(`scaffold/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'scaffold/anatomy': _anatomy,
  'scaffold/loading': _loading,
  'scaffold/sidebar': _withSidebar,
  'scaffold/chain': _chain,
  'scaffold/related-navigation-bar': () => SizedBox(
    width: page.kScaffoldRelatedWidth,
    child: NavigationBar(
      mode: CoreNavigationBarMode.bar,
      selectedIndex: 0,
      onSelected: (_) {},
      labelMode: CoreNavigationLabelMode.all,
      items: const [
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.search), label: '검색'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.settings), label: '설정'),
      ],
    ),
  ),
  'scaffold/related-card': () => const SizedBox(
    width: page.kScaffoldRelatedWidth,
    child: Card(header: Text(page.kScaffoldRelatedCardTitle), body: Text(page.kScaffoldRelatedCardBody)),
  ),
  'scaffold/related-bottom-action-bar': () => SizedBox(
    width: page.kScaffoldRelatedWidth,
    child: BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: const Text(page.kScaffoldRelatedAction)),
    ),
  ),
};

Widget _scaffold(Map<String, String> props, String? label) => _screen(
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

Widget _anatomy() => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(
      headerBorderColor: CoreColor.transparent,
      fabPadding: page.kScaffoldAnatomyFabPadding,
    ),
    headers: [_header()],
    sidebar: _sideMenu(),
    footers: _footers(),
    floatingActionButton: _fab(),
    loadingProgress: page.kScaffoldSceneProgress,
    child: _body(),
  ),
  height: page.kScaffoldScreenHeight,
);

Widget _loading() => _screen(
  Scaffold(
    mainLandmark: false,
    scaffoldStyle: const CoreScaffoldStyle(headerBorderColor: CoreColor.transparent),
    headers: [_header()],
    loadingProgress: page.kScaffoldSceneProgress,
    child: _body(),
  ),
  height: page.kScaffoldLoadingScreenHeight,
);

Widget _withSidebar() => _screen(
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
Widget _chain() => _screen(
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
        child: const Center(child: Text(page.kScaffoldBody)),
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
Widget _screen(Widget child, {required double height}) => Builder(
  builder: (context) {
    const radius = BorderRadius.all(Radius.circular(CoreRadius.radius12));
    final line = Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: page.kScaffoldSceneWidth),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: radius,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: SizedBox(height: height, child: child),
        ),
      ),
    );
  },
);

Widget _header() => const AppBar(
  variant: CoreAppBarVariant.compact,
  title: Text(page.kScaffoldTitle),
  trailing: [Icon(LucideIcons.settings)],
);

/// 푸터 두 칸 — 푸터에는 경계선 필드가 없어 `Divider` 를 한 칸으로 쌓는다.
List<Widget> _footers() => [
  const Divider(),
  AppBar(
    variant: CoreAppBarVariant.dense,
    title: const Text(page.kScaffoldStatus).bodySmall.onSurfaceVariant,
    showDivider: false,
  ),
];

Widget _sideMenu() => Frame(
  width: page.kScaffoldSidebarWidth,
  padding: const CoreEdgeInsets.all(CoreSpace.space12),
  backgroundColor: const CoreColor.token(CoreColors.surfaceContainer),
  direction: CoreFrameDirection.column,
  gap: CoreSpace.space12,
  a11y: const CoreFrameA11y(role: CoreSemanticRole.navigation, label: page.kScaffoldSidebarLabel),
  children: [for (final item in page.kScaffoldSidebarItems) Text(item).labelMedium.onSurface],
);

Widget _fab() => Fab(trigger: const Icon(LucideIcons.plus), onPressed: () {});

Widget _body() => Center(child: const Text(page.kScaffoldBody).bodyMedium.onSurfaceVariant);
