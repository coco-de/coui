/// Dock 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="dock/...">` 가 읽는다. 같은 이름의 Web 파일(`dock_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'dock_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _dock;

/// 장면 이름(`dock/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'dock/anatomy': () => _sized(_bar(selected: 0)),
  'dock/sizes': () => _sized(
    Column(
      mainAxisSize: MainAxisSize.min,
      spacing: CoreSpace.space16,
      children: [
        for (final size in CoreDockSize.values)
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: CoreSpace.space4,
            children: [
              Text(size.name).labelSmall.onSurfaceVariant,
              _bar(selected: 0, size: size),
            ],
          ),
      ],
    ),
  ),
  'dock/states': () => _sized(
    Dock(
      items: [
        CoreDockItemData<Widget>(icon: const Icon(LucideIcons.house), label: '선택됨', isActive: true, onPressed: () {}),
        CoreDockItemData<Widget>(icon: const Icon(LucideIcons.search), label: '선택 안 됨', onPressed: () {}),
        const CoreDockItemData<Widget>(icon: Icon(LucideIcons.user), label: '못 누름'),
      ],
    ),
  ),
  'dock/related-navigation-bar': () => SizedBox(
    width: 220,
    child: NavigationBar(
      selectedIndex: 0,
      onSelected: (_) {},
      items: const [
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.house), label: '홈'),
        CoreNavigationBarItem.destination(icon: Icon(LucideIcons.user), label: '내 정보'),
      ],
    ),
  ),
  'dock/related-bottom-action-bar': () => SizedBox(
    width: 220,
    child: BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: const Text('저장')),
    ),
  ),
};

Widget _dock(Map<String, String> props, String? label) =>
    _sized(_DockPreview(size: page.dockDemoSize(props), labelled: previewFlag(props, 'label', fallback: true)));

const List<IconName> _icons = [LucideIcons.house, LucideIcons.search, LucideIcons.user];

Widget _bar({
  required int selected,
  CoreDockSize size = CoreDockSize.md,
  bool labelled = true,
  void Function(int index)? onSelect,
}) => Dock(
  size: size,
  items: [
    for (var i = 0; i < page.dockDemoLabels.length; i++)
      CoreDockItemData<Widget>(
        icon: Icon(_icons[i]),
        label: labelled ? page.dockDemoLabels[i] : null,
        isActive: i == selected,
        onPressed: onSelect == null ? () {} : () => onSelect(i),
      ),
  ],
);

/// 누른 항목이 선택되는 미리보기 — 선택 표시가 옮겨 가는 모습을 보여 준다.
class _DockPreview extends StatefulWidget {
  const _DockPreview({required this.size, required this.labelled});

  final CoreDockSize size;
  final bool labelled;

  @override
  State<_DockPreview> createState() => _DockPreviewState();
}

class _DockPreviewState extends State<_DockPreview> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => _bar(
    selected: _selected,
    size: widget.size,
    labelled: widget.labelled,
    onSelect: (index) => setState(() => _selected = index),
  );
}

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.dockDemoWidth, child: child);
