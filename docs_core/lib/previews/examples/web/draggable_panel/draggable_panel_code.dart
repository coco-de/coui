// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `draggable-panel`, by variant.
String draggablePanelCode(String? variant) {
  return switch (variant) {
    'chain' => _draggablePanelChainExample,
    'outside' => _draggablePanelOutsideExample,
    _ => _draggablePanelDefaultExample,
  };
}

// draggable_panel/draggable_panel_chain_example.dart
const _draggablePanelChainExample = r'''
class DraggablePanelChainExample extends StatefulComponent {
  const DraggablePanelChainExample({super.key});

  @override
  State<DraggablePanelChainExample> createState() => _DraggablePanelChainExampleState();
}

class _DraggablePanelChainExampleState extends State<DraggablePanelChainExample> {
  final CoreDraggablePanelController _controller = CoreDraggablePanelController(initiallyOpen: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(
      [
        DraggablePanel(
          controller: _controller,
          panel: div(
            [
              const Text('펜').bodyMedium,
              const Text('지우개').bodyMedium,
              const Text('색상').bodyMedium,
            ],
            classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          ),
          child: div(
            [const Text('캔버스').bodyMedium],
            classes: 'flex items-center justify-center w-full h-full bg-surface-container-low',
          ),
        ).withStyle(
          const CoreDraggablePanelStyle(
            panelBackgroundColor: CoreColor.token(
              CoreColors.surfaceContainerHighest,
            ),
            panelBorderColor: CoreColor.token(CoreColors.primary),
            panelBorderWidth: CoreStrokeWidth.stroke2,
            panelBorderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            handleBorderRadius: CoreBorderRadius.all(CoreRadius.radius4),
            handleBackgroundColor: CoreColor.token(
              CoreColors.primaryContainer,
            ),
            handleIconStyle: CoreIconStyle(
              size: CoreIconSize.size24,
              color: CoreColor.token(CoreColors.onPrimaryContainer),
            ),
          ),
        ),
      ],
      styles: Styles(
        raw: const {'width': '${360 / 16}rem', 'height': '${360 / 16}rem'},
      ),
    );
  }
}''';

// draggable_panel/draggable_panel_outside_example.dart
const _draggablePanelOutsideExample = r'''
class DraggablePanelOutsideExample extends StatelessComponent {
  const DraggablePanelOutsideExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        DraggablePanel(
          dockType: CoreDraggablePanelDockType.outside,
          panel: div(
            [
              const Text('펜').bodyMedium,
              const Text('지우개').bodyMedium,
              const Text('색상').bodyMedium,
            ],
            classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          ),
          child: div(
            [const Text('캔버스').bodyMedium],
            classes: 'flex items-center justify-center w-full h-full bg-surface-container-low',
          ),
        ),
      ],
      styles: Styles(
        raw: const {'width': '${360 / 16}rem', 'height': '${360 / 16}rem'},
      ),
    );
  }
}''';

// draggable_panel/draggable_panel_default_example.dart
const _draggablePanelDefaultExample = r'''
class DraggablePanelDefaultExample extends StatefulComponent {
  const DraggablePanelDefaultExample({super.key});

  @override
  State<DraggablePanelDefaultExample> createState() => _DraggablePanelDefaultExampleState();
}

class _DraggablePanelDefaultExampleState extends State<DraggablePanelDefaultExample> {
  final CoreDraggablePanelController _controller = CoreDraggablePanelController(initiallyOpen: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(
      [
        DraggablePanel(
          controller: _controller,
          panel: div(
            [
              const Text('펜').bodyMedium,
              const Text('지우개').bodyMedium,
              const Text('색상').bodyMedium,
            ],
            classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          ),
          child: div(
            [const Text('캔버스').bodyMedium],
            classes: 'flex items-center justify-center w-full h-full bg-surface-container-low',
          ),
        ),
      ],
      styles: Styles(
        raw: const {'width': '${360 / 16}rem', 'height': '${360 / 16}rem'},
      ),
    );
  }
}''';
