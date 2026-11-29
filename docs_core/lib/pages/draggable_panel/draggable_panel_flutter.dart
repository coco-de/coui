/// DraggablePanel 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="draggable-panel/...">` 가 읽는다. 같은 이름의 Web 파일(`draggable_panel_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'draggable_panel_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _draggablePanel;

/// 장면 이름(`draggable-panel/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'draggable-panel/outside': () => const _PanelDemo(dockType: CoreDraggablePanelDockType.outside),
  'draggable-panel/related-fab': () => Fab(trigger: const Icon(LucideIcons.plus), onPressed: () {}),
};

Widget _draggablePanel(Map<String, String> props, String? label) {
  final dockType = page.draggablePanelDemoDockType(props);
  final open = previewFlag(props, 'open');
  final closeOnTapOutside = previewFlag(props, 'closeOnTapOutside', fallback: true);

  // 속성이 바뀌면 새로 만들어, 새 컨트롤러가 처음 자리부터 시작한다.
  return _PanelDemo(
    key: ValueKey('${dockType.name}-$open-$closeOnTapOutside'),
    dockType: dockType,
    initiallyOpen: open,
    closeOnTapOutside: closeOnTapOutside,
  );
}

/// 높이가 정해진 상자 안의 DraggablePanel. 컨트롤러는 State 가 한 번만 만든다.
class _PanelDemo extends StatefulWidget {
  const _PanelDemo({
    super.key,
    this.dockType = CoreDraggablePanelDockType.inside,
    this.initiallyOpen = false,
    this.closeOnTapOutside = true,
  });

  final CoreDraggablePanelDockType dockType;
  final bool initiallyOpen;
  final bool closeOnTapOutside;

  @override
  State<_PanelDemo> createState() => _PanelDemoState();
}

class _PanelDemoState extends State<_PanelDemo> {
  late final _controller = CoreDraggablePanelController(initiallyOpen: widget.initiallyOpen);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: page.draggablePanelDemoWidth,
    child: Frame(
      height: page.draggablePanelDemoHeight,
      borderColor: const CoreColor.token(CoreColors.outlineVariant),
      borderRadius: const CoreBorderRadius.all(CoreRadius.radius8),
      child: DraggablePanel(
        controller: _controller,
        dockType: widget.dockType,
        closeOnTapOutside: widget.closeOnTapOutside,
        draggablePanelStyle: const CoreDraggablePanelStyle(panelWidth: page.draggablePanelDemoPanelWidth),
        panel: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CoreSpace.space8,
          children: [for (final tool in page.draggablePanelDemoTools) Text(tool).bodyMedium.onSurface],
        ),
        child: Center(child: Text(page.draggablePanelDemoCanvas).bodySmall.onSurfaceVariant),
      ),
    ),
  );
}
