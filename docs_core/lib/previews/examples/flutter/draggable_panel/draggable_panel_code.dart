// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `draggable-panel`, by variant.
String draggablePanelCode(String? variant) {
  return switch (variant) {
    'chain' => _draggablePanelChainExample,
    'outside' => _draggablePanelOutsideExample,
    _ => _draggablePanelDefaultExample,
  };
}

// draggable_panel/draggable_panel_chain_example.dart
const _draggablePanelChainExample = '''
class DraggablePanelChainExample extends StatefulWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 360,
      height: 360,
      child:
          DraggablePanel(
            controller: _controller,
            panel: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Theme.of(context).geometry.space(CoreSpace.space8),
              children: [
                const Text('펜').bodyMedium,
                const Text('지우개').bodyMedium,
                const Text('색상').bodyMedium,
              ],
            ),
            child: ColoredBox(
              color: theme.colorScheme.surfaceContainerLow.toValue(),
              child: Center(child: const Text('캔버스').bodyMedium),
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
    );
  }
}''';

// draggable_panel/draggable_panel_outside_example.dart
const _draggablePanelOutsideExample = '''
class DraggablePanelOutsideExample extends StatelessWidget {
  const DraggablePanelOutsideExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 360,
      height: 360,
      child: DraggablePanel(
        dockType: CoreDraggablePanelDockType.outside,
        panel: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Theme.of(context).geometry.space(CoreSpace.space8),
          children: [
            const Text('펜').bodyMedium,
            const Text('지우개').bodyMedium,
            const Text('색상').bodyMedium,
          ],
        ),
        child: ColoredBox(
          color: theme.colorScheme.surfaceContainerLow.toValue(),
          child: Center(child: const Text('캔버스').bodyMedium),
        ),
      ),
    );
  }
}''';

// draggable_panel/draggable_panel_default_example.dart
const _draggablePanelDefaultExample = '''
class DraggablePanelDefaultExample extends StatefulWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 360,
      height: 360,
      child: DraggablePanel(
        controller: _controller,
        panel: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Theme.of(context).geometry.space(CoreSpace.space8),
          children: [
            const Text('펜').bodyMedium,
            const Text('지우개').bodyMedium,
            const Text('색상').bodyMedium,
          ],
        ),
        child: ColoredBox(
          color: theme.colorScheme.surfaceContainerLow.toValue(),
          child: Center(child: const Text('캔버스').bodyMedium),
        ),
      ),
    );
  }
}''';
