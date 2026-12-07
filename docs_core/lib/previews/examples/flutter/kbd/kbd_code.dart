// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `kbd`, by variant.
String kbdCode(String? variant) {
  return switch (variant) {
    'chain' => _kbdChainExample,
    'combo' => _kbdComboExample,
    'single' => _kbdSingleExample,
    'four' => _kbdFourExample,
    _ => _kbdDefaultExample,
  };
}

// kbd/kbd_chain_example.dart
const _kbdChainExample = '''
class KbdChainExample extends StatelessWidget {
  const KbdChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'C']).withStyle(
      const CoreKbdStyle(
        keyRadius: CoreBorderRadius.all(CoreRadius.radius9999),
        keyBackgroundColor: CoreColor.token(CoreColors.primaryContainer),
        keyBorderColor: CoreColor.token(CoreColors.primary),
        keyBorderWidth: CoreStrokeWidth.stroke2,
        keyPadding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space12,
          vertical: CoreSpace.space6,
        ),
        keyTextStyle: CoreTextStyle.token(
          CoreTextStyles.labelMedium,
          color: CoreColor.token(CoreColors.onPrimaryContainer),
        ),
      ),
    );
  }
}''';

// kbd/kbd_combo_example.dart
const _kbdComboExample = '''
class KbdComboExample extends StatelessWidget {
  const KbdComboExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'Shift', 'P']);
  }
}''';

// kbd/kbd_single_example.dart
const _kbdSingleExample = '''
class KbdSingleExample extends StatelessWidget {
  const KbdSingleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Esc']);
  }
}''';

// kbd/kbd_four_example.dart
const _kbdFourExample = '''
class KbdFourExample extends StatelessWidget {
  const KbdFourExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['⌃', '⇧', '⌘', '4']);
  }
}''';

// kbd/kbd_default_example.dart
const _kbdDefaultExample = '''
class KbdDefaultExample extends StatelessWidget {
  const KbdDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'C']);
  }
}''';
