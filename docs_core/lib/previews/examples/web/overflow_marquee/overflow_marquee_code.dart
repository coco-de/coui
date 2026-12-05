// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `overflow-marquee`, by variant.
String overflowMarqueeCode(String? variant) {
  return switch (variant) {
    'chain' => _overflowMarqueeChainExample,
    _ => _overflowMarqueeDefaultExample,
  };
}

// overflow_marquee/overflow_marquee_chain_example.dart
const _overflowMarqueeChainExample = r'''
class OverflowMarqueeChainExample extends StatelessComponent {
  const OverflowMarqueeChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      styles: Styles(raw: {'width': '${CoreSpace.space240}px'}),
      [
        OverflowMarquee(
          pauseOnHover: true,
          child: const Text(
            '상자 폭을 넘는 긴 제목은 옆으로 흘러가며 끝까지 보여요.',
          ).bodyMedium.onSurface,
        ).withStyle(
          const CoreOverflowMarqueeStyle(
            duration: Duration(milliseconds: CoreDuration.ms5000),
            delayDuration: Duration(milliseconds: CoreDuration.slow),
            fadePortion: CoreSpace.space48,
          ),
        ),
      ],
    );
  }
}''';

// overflow_marquee/overflow_marquee_default_example.dart
const _overflowMarqueeDefaultExample = r'''
class OverflowMarqueeDefaultExample extends StatelessComponent {
  const OverflowMarqueeDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return div(
      styles: Styles(raw: {'width': '${CoreSpace.space240}px'}),
      [
        OverflowMarquee(
          pauseOnHover: true,
          child: div(
            classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}',
            [
              Text(
                '상자 폭을 넘는 긴 제목은 옆으로 흘러가며 끝까지 보여요.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}''';
