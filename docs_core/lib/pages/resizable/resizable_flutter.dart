/// Resizable 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<VariantRow>` · 플레이그라운드가, 장면은
/// `<Preview demo="resizable/...">` · `<Anatomy>` · `<Card demo>` 가 읽는다.
/// 같은 이름의 Web 파일(`resizable_web.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// Resizable 은 `LayoutBuilder` 로 부모의 크기를 재므로, 모든 장면은 폭과
/// 높이를 함께 정한 `SizedBox` 안에 둔다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'resizable_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _preview;

/// 장면 이름(`resizable/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'resizable/anatomy': () => _frame(_split(page.basicPanes, showDragHandle: true), height: page.sceneAnatomyHeight),
  'resizable/drag-handle': () => _frame(_split(page.basicPanes, showDragHandle: true)),
  'resizable/three-panes': () => _frame(_split(page.threePanes)),
  'resizable/optional-divider': () => SizedBox(
    width: page.sceneWidth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CoreSpace.space8,
      children: [
        for (final (caption, optionalDivider) in page.optionalDividerRows) ...[
          Text(caption).labelSmall.onSurfaceVariant,
          _frame(_split(page.basicPanes, optionalDivider: optionalDivider), height: page.smallSceneHeight),
        ],
      ],
    ),
  ),
  'resizable/split-in-split': () => _frame(
    Resizable(
      panes: [
        _paneData(page.splitSidebarPane),
        CoreResizablePaneData<Widget>(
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
Widget _preview(Map<String, String> props, String? label) => _frame(
  _split(
    page.basicPanes,
    direction: page.previewDirection(props),
    showDragHandle: page.previewShowDragHandle(props),
    optionalDivider: page.previewOptionalDivider(props),
  ),
);

/// 이름 · 비율이 [panes] 인 Resizable.
Widget _split(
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

CoreResizablePaneData<Widget> _paneData(page.ResizableScenePane pane) => CoreResizablePaneData<Widget>(
  content: Center(child: Text(pane.label).labelMedium.onSurfaceVariant),
  initialSize: pane.initialSize,
  minSize: pane.minSize,
);

/// 크기를 정한 테두리 상자. 테두리로 Resizable 의 범위를 보인다.
Widget _frame(Widget child, {double height = page.sceneHeight}) => SizedBox(
  width: page.sceneWidth,
  height: height,
  child: OutlinedContainer(child: child),
);
