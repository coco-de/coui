// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `toolbar-group`, by variant.
String toolbarGroupCode(String? variant) {
  return switch (variant) {
    'vertical' => _toolbarGroupVerticalExample,
    _ => _toolbarGroupDefaultExample,
  };
}

// toolbar_group/toolbar_group_vertical_example.dart
const _toolbarGroupVerticalExample = r'''
class ToolbarGroupVerticalExample extends StatefulComponent {
  const ToolbarGroupVerticalExample({super.key});

  @override
  State<ToolbarGroupVerticalExample> createState() => _ToolbarGroupVerticalExampleState();
}

class _ToolbarGroupVerticalExampleState extends State<ToolbarGroupVerticalExample> {
  int _zoom = 100;

  void _handleZoomOut() => setState(() => _zoom = (_zoom - 10).clamp(50, 200));
  void _handleZoomIn() => setState(() => _zoom = (_zoom + 10).clamp(50, 200));

  @override
  Component build(BuildContext context) {
    return div(
      [
        Text('배율: $_zoom%'),
        const Gap(gapStyle: CoreGapStyle(size: CoreSpace.space16)),
        ToolbarGroup(
          ariaLabel: '배율 조절',
          direction: CoreAxis.vertical,
          popupStyle: const CorePopupStyle(surfaceStyle: .liquidGlass),
          children: [
            Button(
              variant: .ghost,
              shape: .square,
              onPressed: _zoom < 200 ? _handleZoomIn : null,
              attributes: const {'aria-label': '확대'},
              child: const Icon(LucideIcons.plus),
            ),
            Button(
              variant: .ghost,
              shape: .square,
              onPressed: _zoom > 50 ? _handleZoomOut : null,
              attributes: const {'aria-label': '축소'},
              child: const Icon(LucideIcons.minus),
            ),
          ],
        ),
      ],
      classes: 'flex flex-row items-center',
    );
  }
}''';

// toolbar_group/toolbar_group_default_example.dart
const _toolbarGroupDefaultExample = r'''
class ToolbarGroupDefaultExample extends StatefulComponent {
  const ToolbarGroupDefaultExample({super.key});

  @override
  State<ToolbarGroupDefaultExample> createState() => _ToolbarGroupExampleState();
}

class _ToolbarGroupExampleState extends State<ToolbarGroupDefaultExample> {
  int _zoom = 100;

  void _handleZoomOut() => setState(() => _zoom = (_zoom - 10).clamp(50, 200));
  void _handleZoomIn() => setState(() => _zoom = (_zoom + 10).clamp(50, 200));

  @override
  Component build(BuildContext context) {
    return div(
      [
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
      classes: 'flex flex-col items-center',
    );
  }
}''';
