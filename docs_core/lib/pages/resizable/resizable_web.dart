/// Resizable 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="resizable/...">` · `<Anatomy>` · `<Card demo>` 가 읽는다.
/// 같은 이름의 Flutter 파일(`resizable_flutter.dart`)과 컴포넌트 · 속성 · 장면
/// 이름이 같아야 한다.
///
/// Web 의 Resizable 은 부모의 폭과 높이를 채우므로, 모든 장면은 크기를 정한
/// 상자 안에 둔다. 패널의 `data-docs-part` 는 구조 번호가 패널을 찾는
/// 표지다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'resizable_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _preview;

/// 장면 이름(`resizable/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 무대의 대상 상자는 내용 폭을 따르므로 `100%` 로는 좁아지지 않는다 —
  // 좁은 화면에서는 화면 폭에서 문서 여백을 뺀 값이 상한이다.
  'resizable/anatomy': () => _frame(
    _split(page.basicPanes, showDragHandle: true),
    width: 'min(${pinnedLengthCss(page.sceneWidth)}, calc(100vw - 8rem))',
    height: page.sceneAnatomyHeight,
  ),
  'resizable/drag-handle': () => _frame(_split(page.basicPanes, showDragHandle: true)),
  'resizable/three-panes': () => _frame(_split(page.threePanes)),
  'resizable/optional-divider': () => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'gap': spaceCss(CoreSpace.space8),
        'width': pinnedLengthCss(page.sceneWidth),
        'max-width': '100%',
      },
    ),
    [
      for (final (caption, optionalDivider) in page.optionalDividerRows) ...[
        Text(caption).labelSmall.onSurfaceVariant,
        _frame(_split(page.basicPanes, optionalDivider: optionalDivider), height: page.smallSceneHeight),
      ],
    ],
  ),
  'resizable/split-in-split': () => _frame(
    Resizable(
      panes: [
        _paneData(page.splitSidebarPane),
        CoreResizablePaneData<Component>(
          content: _split(page.splitStackPanes, direction: CoreResizableDirection.vertical),
          initialSize: page.splitMainSize,
        ),
      ],
    ),
    height: page.splitInSplitHeight,
  ),
  'resizable/do-min-size': () => _frame(_split(page.minSizePanes)),
  'resizable/dont-many-panes': () => _frame(_split(page.manyPanes)),
};

/// 플레이그라운드 · Variant 행.
Component _preview(Map<String, String> props, String? label) => _frame(
  _split(
    page.basicPanes,
    direction: page.previewDirection(props),
    showDragHandle: page.previewShowDragHandle(props),
    optionalDivider: page.previewOptionalDivider(props),
  ),
);

/// 이름 · 비율이 [panes] 인 Resizable.
Component _split(
  List<page.ResizableScenePane> panes, {
  CoreResizableDirection direction = CoreResizableDirection.horizontal,
  bool showDragHandle = CoreResizableContract.defaultShowDragHandle,
  bool optionalDivider = CoreResizableContract.defaultOptionalDivider,
}) => Resizable(
  direction: direction,
  showDragHandle: showDragHandle,
  optionalDivider: optionalDivider,
  panes: [for (final pane in panes) _paneData(pane)],
);

CoreResizablePaneData<Component> _paneData(page.ResizableScenePane pane) => CoreResizablePaneData<Component>(
  content: div(
    styles: const Styles(
      raw: {'display': 'flex', 'height': '100%', 'align-items': 'center', 'justify-content': 'center'},
    ),
    attributes: const {'data-docs-part': 'resizable-pane'},
    [Text(pane.label).labelMedium.onSurfaceVariant],
  ),
  initialSize: pane.initialSize,
  minSize: pane.minSize,
);

/// 크기를 정한 테두리 상자. 테두리로 Resizable 의 범위를 보인다. 좁은
/// 화면에서는 폭이 부모만큼 줄어든다.
Component _frame(Component child, {double height = page.sceneHeight, String? width}) => div(
  styles: Styles(
    raw: {'width': width ?? pinnedLengthCss(page.sceneWidth), 'max-width': '100%', 'height': pinnedLengthCss(height)},
  ),
  [
    OutlinedContainer(
      css: const Styles(raw: {'height': '100%'}),
      child: child,
    ),
  ],
);
