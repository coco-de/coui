// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `scaffold`, by variant.
String scaffoldCode(String? variant) {
  return switch (variant) {
    'chain' => _scaffoldChainExample,
    _ => _scaffoldDefaultExample,
  };
}

// scaffold/scaffold_chain_example.dart
const _scaffoldChainExample = '''
class ScaffoldChainExample extends StatelessWidget {
  const ScaffoldChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          headers: [
            AppBar(
              title: const Text('대시보드').titleMedium,
              trailing: const [Icon(LucideIcons.settings)],
            ),
          ],
          footers: [
            AppBar(
              title: const Text('준비됨').bodySmall.onSurfaceVariant,
            ),
          ],
          child: const Center(child: Text('본문 영역')),
        )
        .withStyle(
          const CoreScaffoldStyle(
            headerBorderColor: CoreColor.token(CoreColors.outline),
            headerBorderWidth: CoreStrokeWidth.stroke2,
          ),
        )
        .surfaceContainer;
  }
}''';

// scaffold/scaffold_default_example.dart
const _scaffoldDefaultExample = '''
class ScaffoldDefaultExample extends StatelessWidget {
  const ScaffoldDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Fixed-height frame, like the Web twin's: a `Scaffold` lays its body
    // out with `Expanded`, so it needs a height to fill. 384 is the 400px
    // docs stage less its 8px inset on each side — anything taller overflows.
    return SizedBox(
      height: 384,
      child: Scaffold(
        headers: [
          AppBar(
            title: const Text('대시보드').titleMedium,
            trailing: const [Icon(LucideIcons.settings)],
          ),
        ],
        footers: [
          AppBar(
            title: const Text('준비됨').bodySmall.onSurfaceVariant,
          ),
        ],
        child: const Center(child: Text('본문 영역')),
      ),
    );
  }
}''';
