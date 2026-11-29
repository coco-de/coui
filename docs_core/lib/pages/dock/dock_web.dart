/// Dock 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="dock/...">` 가 읽는다. 같은 이름의 Flutter 파일(`dock_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'dock_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _dock;

/// 장면 이름(`dock/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'dock/anatomy': () => _anatomySized(_bar(selected: 0, marked: true)),
  'dock/sizes': () => _sized(
    div(
      styles: Styles(
        raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space16)},
      ),
      [
        for (final size in CoreDockSize.values)
          div(
            styles: Styles(
              raw: {
                'display': 'flex',
                'flex-direction': 'column',
                'align-items': 'stretch',
                'gap': spaceCss(CoreSpace.space4),
              },
            ),
            [Text(size.name).labelSmall.onSurfaceVariant, _bar(selected: 0, size: size)],
          ),
      ],
    ),
  ),
  'dock/states': () => _sized(
    Dock(
      items: [
        CoreDockItemData<Component>(icon: Icon(LucideIcons.house), label: '선택됨', isActive: true, onPressed: () {}),
        CoreDockItemData<Component>(icon: Icon(LucideIcons.search), label: '선택 안 됨', onPressed: () {}),
        CoreDockItemData<Component>(icon: Icon(LucideIcons.user), label: '못 누름'),
      ],
    ),
  ),
  'dock/related-navigation-bar': () => _narrow(
    NavigationBar(
      selectedIndex: 0,
      onSelected: (_) {},
      items: [
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.user), label: '내 정보'),
      ],
    ),
  ),
  'dock/related-bottom-action-bar': () => _narrow(
    BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: Text('저장')),
    ),
  ),
};

Component _dock(Map<String, String> props, String? label) =>
    _sized(_DockPreview(size: page.dockDemoSize(props), labelled: previewFlag(props, 'label', fallback: true)));

const List<IconName> _icons = [LucideIcons.house, LucideIcons.search, LucideIcons.user];

Component _bar({
  required int selected,
  CoreDockSize size = CoreDockSize.md,
  bool labelled = true,
  void Function(int index)? onSelect,
  bool marked = false,
}) => Dock(
  size: size,
  items: [
    for (var i = 0; i < page.dockDemoLabels.length; i++)
      CoreDockItemData<Component>(
        icon: marked && i < 2
            ? span(attributes: {'data-docs-part': i == 0 ? 'active-icon' : 'icon'}, [Icon(_icons[i])])
            : Icon(_icons[i]),
        label: labelled ? page.dockDemoLabels[i] : null,
        isActive: i == selected,
        onPressed: onSelect == null ? () {} : () => onSelect(i),
      ),
  ],
);

/// 누른 항목이 선택되는 미리보기 — 선택 표시가 옮겨 가는 모습을 보여 준다.
class _DockPreview extends StatefulComponent {
  const _DockPreview({required this.size, required this.labelled});

  final CoreDockSize size;
  final bool labelled;

  @override
  State<_DockPreview> createState() => _DockPreviewState();
}

class _DockPreviewState extends State<_DockPreview> {
  int _selected = 0;

  @override
  Component build(BuildContext context) => _bar(
    selected: _selected,
    size: component.size,
    labelled: component.labelled,
    onSelect: (index) => setState(() => _selected = index),
  );
}

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.dockDemoWidth)})'}),
  [child],
);

/// 관련 컴포넌트 카드의 좁은 상자.
Component _narrow(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(220)})'}),
  [child],
);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {'width': 'min(${pinnedLengthCss(page.dockDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))'},
  ),
  [child],
);
