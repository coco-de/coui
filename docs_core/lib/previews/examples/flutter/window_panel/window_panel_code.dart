// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `window-panel`, by variant.
String windowPanelCode(String? variant) {
  return switch (variant) {
    'chain' => _windowPanelChainExample,
    _ => _windowPanelDefaultExample,
  };
}

// window_panel/window_panel_chain_example.dart
const _windowPanelChainExample = '''
class WindowPanelChainExample extends StatefulWidget {
  const WindowPanelChainExample({super.key});

  @override
  State<WindowPanelChainExample> createState() => _WindowPanelChainExampleState();
}

class _WindowPanelChainExampleState extends State<WindowPanelChainExample> {
  bool _minimized = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child:
          WindowPanel(
                title: const Text('편집기'),
                minimizable: true,
                maximizable: true,
                isMinimized: _minimized,
                onMinimize: () => setState(() => _minimized = !_minimized),
                onMaximize: () => setState(() => _minimized = false),
                onClose: () => setState(() => _minimized = false),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('패널 내용'),
                ),
              )
              .withStyle(
                const CoreWindowPanelStyle(
                  titleBarColor: CoreColor.token(CoreColors.tertiaryContainer),
                  titleBarHeight: CoreSpace.space40,
                  contentPadding: CoreEdgeInsets.all(CoreSpace.space24),
                ),
              )
              .radius16,
    );
  }
}''';

// window_panel/window_panel_default_example.dart
const _windowPanelDefaultExample = '''
class WindowPanelDefaultExample extends StatefulWidget {
  const WindowPanelDefaultExample({super.key});

  @override
  State<WindowPanelDefaultExample> createState() => _WindowPanelDefaultExampleState();
}

class _WindowPanelDefaultExampleState extends State<WindowPanelDefaultExample> {
  bool _minimized = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: WindowPanel(
        title: const Text('편집기'),
        minimizable: true,
        maximizable: true,
        isMinimized: _minimized,
        onMinimize: () => setState(() => _minimized = !_minimized),
        onMaximize: () => setState(() => _minimized = false),
        onClose: () => setState(() => _minimized = false),
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Text('패널 내용'),
        ),
      ),
    );
  }
}''';
