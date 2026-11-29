/// DraggablePanel 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="draggable-panel/...">` 가 읽는다. 같은 이름의 Flutter 파일(`draggable_panel_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'draggable_panel_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _draggablePanel;

/// 장면 이름(`draggable-panel/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'draggable-panel/outside': () => const _PanelDemo(dockType: CoreDraggablePanelDockType.outside),
  'draggable-panel/related-fab': () => Fab(trigger: const Icon(LucideIcons.plus), onPressed: () {}),
};

Component _draggablePanel(Map<String, String> props, String? label) {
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
class _PanelDemo extends StatefulComponent {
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
  late final _controller = CoreDraggablePanelController(initiallyOpen: component.initiallyOpen);

  @override
  Component build(BuildContext context) => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.draggablePanelDemoWidth)})'}),
    [
      Frame(
        height: page.draggablePanelDemoHeight,
        borderColor: const CoreColor.token(CoreColors.outlineVariant),
        borderRadius: const CoreBorderRadius.all(CoreRadius.radius8),
        child: DraggablePanel(
          controller: _controller,
          dockType: component.dockType,
          closeOnTapOutside: component.closeOnTapOutside,
          draggablePanelStyle: const CoreDraggablePanelStyle(panelWidth: page.draggablePanelDemoPanelWidth),
          panel: div(
            styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
            [for (final tool in page.draggablePanelDemoTools) Text(tool).bodyMedium.onSurface],
          ),
          child: div(
            styles: Styles(
              raw: {'display': 'flex', 'align-items': 'center', 'justify-content': 'center', 'height': '100%'},
            ),
            [Text(page.draggablePanelDemoCanvas).bodySmall.onSurfaceVariant],
          ),
        ),
      ),
    ],
  );
}
