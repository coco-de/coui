// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `overflow-marquee`, by variant.
String overflowMarqueeCode(String? variant) {
  return switch (variant) {
    'chain' => _overflowMarqueeChainExample,
    _ => _overflowMarqueeDefaultExample,
  };
}

// overflow_marquee/overflow_marquee_chain_example.dart
const _overflowMarqueeChainExample = '''
class OverflowMarqueeChainExample extends StatelessWidget {
  const OverflowMarqueeChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space240,
      child:
          OverflowMarquee(
            pauseOnHover: true,
            child: Text(
              '상자 폭을 넘는 긴 제목은 옆으로 흘러가며 끝까지 보여요.',
            ).bodyMedium.onSurface,
          ).withStyle(
            const CoreOverflowMarqueeStyle(
              duration: Duration(milliseconds: CoreDuration.ms5000),
              delayDuration: Duration(milliseconds: CoreDuration.slow),
              fadePortion: CoreSpace.space48,
            ),
          ),
    );
  }
}''';

// overflow_marquee/overflow_marquee_default_example.dart
const _overflowMarqueeDefaultExample = '''
class OverflowMarqueeDefaultExample extends StatelessWidget {
  const OverflowMarqueeDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ts = theme.typography;
    return SizedBox(
      width: CoreSpace.space240,
      child: OverflowMarquee(
        pauseOnHover: true,
        child: DefaultTextStyle.merge(
          style: ts.bodyMedium.toValue(theme: Theme.of(context)).copyWith(color: cs.onSurface.toValue()),
          child: const Text(
            '상자 폭을 넘는 긴 제목은 옆으로 흘러가며 끝까지 보여요.',
          ),
        ),
      ),
    );
  }
}''';
