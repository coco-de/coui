/// Scaffold 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `scaffold_web.dart` · `scaffold_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// Scaffold 는 화면 하나를 채우는 골격이라 모든 미리보기가 폭과 높이를 정한
/// 상자 안에 그린다. 상자의 선은 문서가 경계를 보이려고 그린 것이다 —
/// Scaffold 의 기본 배경은 무대 바탕과 같은 `surface` 다.
///
/// 헤더 아래 선은 `AppBar` 디바이더 하나만 쓴다. 미리보기와 코드는 Scaffold 의
/// 헤더 경계선을 투명하게 둔다(체인 장면은 체인 예제의 값을 그대로 쓴다).
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/scaffold.md`.
const String slug = 'scaffold';

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'floatingActionButton': 'true', 'floatingActionButtonLocation': 'endFloat', 'loadingProgress': 'off'},
  controls: [
    DocsPlaygroundFlag(label: 'sidebar', on: {'sidebar': 'true'}),
    DocsPlaygroundFlag(label: 'footers', on: {'footers': 'true'}),
    DocsPlaygroundFlag(label: 'floatingActionButton', on: {'floatingActionButton': 'true'}),
    DocsPlaygroundChoice(
      label: 'FAB 위치',
      prop: 'floatingActionButtonLocation',
      options: ['startFloat', 'centerFloat', 'endFloat'],
    ),
    DocsPlaygroundChoice(label: '로딩', prop: 'loadingProgress', options: ['off', '0.6', 'indeterminate']),
  ],
  code: _scaffoldCode,
  webCode: _scaffoldWebCode,
);

/// 크기 표. Scaffold 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `floatingActionButtonLocation` → FAB 위치. 없거나 모르는 값은 기본값.
CoreScaffoldFabLocation scaffoldPreviewFabLocation(Map<String, String> props) => previewEnum(
  CoreScaffoldFabLocation.values,
  props['floatingActionButtonLocation'],
  CoreScaffoldFabLocation.defaultLocation,
);

/// 속성의 `loadingProgress` → 진행 값. `0`–`1` 의 숫자가 아니면 `null`.
double? scaffoldPreviewLoadingProgress(Map<String, String> props) {
  final value = double.tryParse(props['loadingProgress'] ?? '');

  return value != null && value >= 0 && value <= 1 ? value : null;
}

/// 속성의 `loadingProgress` 가 `indeterminate` 인가 — 무한 로딩 막대.
bool scaffoldPreviewIndeterminate(Map<String, String> props) => props['loadingProgress'] == 'indeterminate';

/// 미리보기 상자의 최대 폭.
const double kScaffoldSceneWidth = CoreLayout.layout320;

/// 플레이그라운드와 구조 장면의 높이.
const double kScaffoldScreenHeight = CoreLayout.layout320;

/// 사이드바 · 체인 장면의 높이.
const double kScaffoldShortScreenHeight = CoreLayout.layout240;

/// 로딩 장면의 높이.
const double kScaffoldLoadingScreenHeight = CoreLayout.layout160;

/// 정지한 장면의 로딩 진행 값.
const double kScaffoldSceneProgress = 0.6;

/// 사이드바 자리의 폭.
const double kScaffoldSidebarWidth = CoreSpace.space96;

/// 구조 장면의 FAB 둘레 여백 — 아래를 키워 FAB 이 푸터에 겹치지 않게 한다.
const CoreEdgeInsets kScaffoldAnatomyFabPadding = CoreEdgeInsets.only(
  right: CoreSpace.space16,
  bottom: CoreSpace.space64,
);

/// 헤더 `AppBar` 의 제목.
const String kScaffoldTitle = '대시보드';

/// 푸터 `AppBar` 의 글자.
const String kScaffoldStatus = '준비됨';

/// 본문의 글자.
const String kScaffoldBody = '본문 영역';

/// 사이드바의 항목.
const List<String> kScaffoldSidebarItems = ['홈', '보관함', '설정'];

/// 사이드바의 내비게이션 랜드마크 이름.
const String kScaffoldSidebarLabel = '주 메뉴';

/// 관련 컴포넌트 카드의 폭.
const double kScaffoldRelatedWidth = CoreSpace.space192;

/// 관련 컴포넌트 Card 의 제목.
const String kScaffoldRelatedCardTitle = '이번 주 요약';

/// 관련 컴포넌트 Card 의 본문.
const String kScaffoldRelatedCardBody = '새 항목 3개';

/// 관련 컴포넌트 BottomActionBar 의 행동.
const String kScaffoldRelatedAction = '저장하기';

String _scaffoldCode(Map<String, String> props, String? label) => _code(props, const [
  "  child: Center(child: Text('$kScaffoldBody').bodyMedium.onSurfaceVariant),",
]);

String _scaffoldWebCode(Map<String, String> props, String? label) => _code(props, const [
  '  child: div(',
  "    [Text('$kScaffoldBody').bodyMedium.onSurfaceVariant],",
  "    classes: 'flex flex-1 items-center justify-center',",
  '  ),',
]);

/// 두 플랫폼의 코드는 본문([body])만 다르다.
String _code(Map<String, String> props, List<String> body) {
  final progress = scaffoldPreviewLoadingProgress(props);

  return [
    'Scaffold(',
    '  scaffoldStyle: CoreScaffoldStyle(headerBorderColor: CoreColor.transparent),',
    '  headers: [',
    '    AppBar(',
    '      variant: CoreAppBarVariant.compact,',
    "      title: Text('$kScaffoldTitle'),",
    '      trailing: [Icon(LucideIcons.settings)],',
    '    ),',
    '  ],',
    if (previewFlag(props, 'sidebar')) ...[
      '  sidebar: Frame(',
      '    width: CoreSpace.space96,',
      '    padding: CoreEdgeInsets.all(CoreSpace.space12),',
      '    backgroundColor: CoreColor.token(CoreColors.surfaceContainer),',
      '    direction: CoreFrameDirection.column,',
      '    gap: CoreSpace.space12,',
      "    a11y: CoreFrameA11y(role: CoreSemanticRole.navigation, label: '$kScaffoldSidebarLabel'),",
      '    children: [',
      for (final item in kScaffoldSidebarItems) "      Text('$item').labelMedium.onSurface,",
      '    ],',
      '  ),',
    ],
    if (previewFlag(props, 'footers')) ...[
      '  footers: [',
      '    Divider(),',
      '    AppBar(',
      '      variant: CoreAppBarVariant.dense,',
      "      title: Text('$kScaffoldStatus').bodySmall.onSurfaceVariant,",
      '      showDivider: false,',
      '    ),',
      '  ],',
    ],
    if (previewFlag(props, 'floatingActionButton')) ...[
      '  floatingActionButtonLocation: CoreScaffoldFabLocation.${scaffoldPreviewFabLocation(props).name},',
      '  floatingActionButton: Fab(trigger: Icon(LucideIcons.plus), onPressed: () {}),',
    ],
    if (scaffoldPreviewIndeterminate(props))
      '  loadingProgressIndeterminate: true,'
    else if (progress != null)
      '  loadingProgress: $progress,',
    ...body,
    ')',
  ].join('\n');
}
