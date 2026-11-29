/// DraggablePanel 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `draggable_panel_web.dart` · `draggable_panel_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreDraggablePanelDockType;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/draggable-panel.md`.
const String slug = 'draggable-panel';

/// 패널에 담는 도구 이름.
const List<String> draggablePanelDemoTools = ['펜', '지우개', '색상'];

/// 본문 자리의 글.
const String draggablePanelDemoCanvas = '캔버스';

/// 장면의 폭(logical px). 플레이그라운드의 두 칸 보기에도 들어가는 폭이다 — 상자가
/// 처음 그려진 뒤에 좁아지면 핸들이 가장자리를 따라오지 않아 상자 밖에 남는다.
const double draggablePanelDemoWidth = 200;

/// 장면의 패널 폭(logical px). 기본 폭은 좁은 상자를 다 덮는다.
const double draggablePanelDemoPanelWidth = 128;

/// 장면의 높이(logical px). DraggablePanel 은 높이가 정해진 부모가 필요하다.
const double draggablePanelDemoHeight = 240;

/// 속성에서 도킹 방식을 읽는다.
CoreDraggablePanelDockType draggablePanelDemoDockType(Map<String, String> props) =>
    previewEnum(CoreDraggablePanelDockType.values, props['dockType'], CoreDraggablePanelDockType.inside);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'dockType': 'inside'},
  controls: [
    DocsPlaygroundChoice(label: 'dockType', prop: 'dockType', options: ['inside', 'outside'], segmented: true),
    DocsPlaygroundFlag(label: '패널을 열고 시작', on: {'open': 'true'}),
    DocsPlaygroundFlag(label: '바깥 눌러 닫기 끄기', on: {'closeOnTapOutside': 'false'}),
  ],
  code: _draggablePanelCode,
);

/// 크기 표. DraggablePanel 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _draggablePanelCode(Map<String, String> props, String? label) {
  final dockType = draggablePanelDemoDockType(props);
  final open = previewFlag(props, 'open');

  return [
    if (open) ...[
      '// 컨트롤러는 build 밖(State)에서 한 번만 만듭니다.',
      'final controller = CoreDraggablePanelController(initiallyOpen: true);',
      '',
    ],
    'DraggablePanel(',
    if (open) '  controller: controller,',
    if (dockType != CoreDraggablePanelDockType.inside) '  dockType: CoreDraggablePanelDockType.${dockType.name},',
    if (!previewFlag(props, 'closeOnTapOutside', fallback: true)) '  closeOnTapOutside: false,',
    '  // 좁은 상자에 맞춰 패널 폭을 줄입니다.',
    '  draggablePanelStyle: CoreDraggablePanelStyle(panelWidth: ${draggablePanelDemoPanelWidth.toInt()}),',
    '  panel: toolList,',
    '  child: canvas,',
    ')',
  ].join('\n');
}
