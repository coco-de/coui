// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `hero`, by variant.
String heroSectionCode(String? variant) {
  return switch (variant) {
    'split' => _heroSectionSplitExample,
    'appear' => _heroSectionAppearExample,
    'chain' => _heroSectionChainExample,
    _ => _heroSectionDefaultExample,
  };
}

// hero/hero_section_split_example.dart
const _heroSectionSplitExample = '''
class HeroSectionSplitExample extends StatelessWidget {
  const HeroSectionSplitExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 280,
      child: Hero(
        layout: CoreHeroLayout.split,
        heroStyle: CoreHeroStyle(minHeight: 280),
        media: _HeroExampleMedia(),
        child: _HeroExampleCopy(),
      ),
    );
  }
}

class _HeroExampleCopy extends StatelessWidget {
  const _HeroExampleCopy();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('제품을 출시해 보세요').headlineSmall.onSurface,
        const Gap(gapStyle: CoreGapStyle(size: CoreSpace.space12)),
        Text(
          '글은 앞쪽에 놓여요. 미디어는 넓은 화면에서는 뒤에, 좁은 화면에서는 아래에 쌓여요.',
        ).bodyMedium.onSurfaceVariant,
      ],
    );
  }
}

class _HeroExampleMedia extends StatelessWidget {
  const _HeroExampleMedia();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 180,
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHigh.toValue(),
        child: Center(child: Text('미디어').titleMedium.onSurface),
      ),
    );
  }
}''';

// hero/hero_section_appear_example.dart
const _heroSectionAppearExample = '''
class HeroSectionAppearExample extends StatelessWidget {
  const HeroSectionAppearExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Hero(
        appear: true,
        semanticLabel: 'CoUI 소개',
        heroStyle: const CoreHeroStyle(minHeight: 280),
        child: Column(
          mainAxisSize: .min,
          children: [
            Text('CoUI에 오신 것을 환영해요').titleLarge.semiBold.onSurface,
            const Gap.space12(),
            Text(
              'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
              textAlign: .center,
            ).bodyMedium.onSurfaceVariant,
          ],
        ),
      ),
    );
  }
}''';

// hero/hero_chain_example.dart
const _heroSectionChainExample = '''
class HeroSectionChainExample extends StatelessWidget {
  const HeroSectionChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 280,
      child:
          Hero(
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      'CoUI에 오신 것을 환영해요',
                      style: theme.typography.titleLarge
                          .toValue(theme: theme)
                          .copyWith(
                            color: theme.colorScheme.onSurface.toValue(),
                            fontWeight: FontWeight.values.firstWhere(
                              (w) => w.value == CoreFontWeight.semiBold,
                              orElse: () => .w600,
                            ),
                          ),
                    ),
                    const Gap.space12(),
                    Text(
                      'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
                      textAlign: .center,
                      style: theme.typography.bodyMedium
                          .toValue(theme: theme)
                          .copyWith(
                            color: theme.colorScheme.onSurfaceVariant.toValue(),
                          ),
                    ),
                  ],
                ),
              )
              .withStyle(
                const CoreHeroStyle(
                  overlayColor: CoreColor.token(
                    CoreColors.primary,
                    opacity: CoreOpacity.opacity10,
                  ),
                  minHeight: 280,
                  padding: CoreEdgeInsets.all(CoreSpace.space48),
                ),
              )
              .surfaceContainer,
    );
  }
}''';

// hero/hero_section_default_example.dart
const _heroSectionDefaultExample = '''
class HeroSectionDefaultExample extends StatelessWidget {
  const HeroSectionDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 280,
      child: Hero(
        heroStyle: const CoreHeroStyle(minHeight: 280),
        child: Column(
          mainAxisSize: .min,
          children: [
            Text(
              'CoUI에 오신 것을 환영해요',
              style: theme.typography.titleLarge
                  .toValue(theme: theme)
                  .copyWith(
                    color: theme.colorScheme.onSurface.toValue(),
                    fontWeight: FontWeight.values.firstWhere(
                      (w) => w.value == CoreFontWeight.semiBold,
                      orElse: () => .w600,
                    ),
                  ),
            ),
            const Gap.space12(),
            Text(
              'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
              textAlign: .center,
              style: theme.typography.bodyMedium
                  .toValue(theme: theme)
                  .copyWith(
                    color: theme.colorScheme.onSurfaceVariant.toValue(),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}''';
