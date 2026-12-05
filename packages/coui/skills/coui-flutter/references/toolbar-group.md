# ToolbarGroup

Related toolbar controls on one shared surface

- Package: `coui_flutter`
- Group: Menu
- Documentation: https://coui.cocode.im/components/toolbar-group
- Related: [Button](button.md), [Menubar](menubar.md), [DropdownMenu](dropdown-menu.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ToolbarGroupDefaultExample extends StatefulWidget {
  const ToolbarGroupDefaultExample({super.key});

  @override
  State<ToolbarGroupDefaultExample> createState() => _ToolbarGroupExampleState();
}

class _ToolbarGroupExampleState extends State<ToolbarGroupDefaultExample> {
  int _zoom = 100;

  void _handleZoomOut() => setState(() => _zoom = (_zoom - 10).clamp(50, 200));
  void _handleZoomIn() => setState(() => _zoom = (_zoom + 10).clamp(50, 200));

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('배율: $_zoom%'),
        ToolbarGroup(
          ariaLabel: '배율 조절',
          popupStyle: const CorePopupStyle(surfaceStyle: .liquidGlass),
          children: [
            Button(variant: .ghost, onPressed: _zoom > 50 ? _handleZoomOut : null, child: const Text('축소')),
            Button(variant: .ghost, onPressed: _zoom < 200 ? _handleZoomIn : null, child: const Text('확대')),
          ],
        ),
      ],
    );
  }
}
```

### `vertical`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ToolbarGroupVerticalExample extends StatefulWidget {
  const ToolbarGroupVerticalExample({super.key});

  @override
  State<ToolbarGroupVerticalExample> createState() => _ToolbarGroupVerticalExampleState();
}

class _ToolbarGroupVerticalExampleState extends State<ToolbarGroupVerticalExample> {
  int _zoom = 100;

  void _handleZoomOut() => setState(() => _zoom = (_zoom - 10).clamp(50, 200));
  void _handleZoomIn() => setState(() => _zoom = (_zoom + 10).clamp(50, 200));

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('배율: $_zoom%'),
        const Gap(gapStyle: CoreGapStyle(size: CoreSpace.space16)),
        ToolbarGroup(
          ariaLabel: '배율 조절',
          direction: CoreAxis.vertical,
          popupStyle: const CorePopupStyle(surfaceStyle: .liquidGlass),
          children: [
            Semantics(
              label: '확대',
              child: Button(
                variant: .ghost,
                shape: .square,
                onPressed: _zoom < 200 ? _handleZoomIn : null,
                child: const Icon(LucideIcons.plus),
              ),
            ),
            Semantics(
              label: '축소',
              child: Button(
                variant: .ghost,
                shape: .square,
                onPressed: _zoom > 50 ? _handleZoomOut : null,
                child: const Icon(LucideIcons.minus),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
```
