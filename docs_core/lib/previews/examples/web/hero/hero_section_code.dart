// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `hero`, by variant.
String heroSectionCode(String? variant) {
  return switch (variant) {
    'split' => _heroSectionSplitExample,
    'appear' => _heroSectionAppearExample,
    'chain' => _heroSectionChainExample,
    _ => _heroSectionDefaultExample,
  };
}

// hero/hero_section_split_example.dart
const _heroSectionSplitExample = r'''
class HeroSectionSplitExample extends StatelessComponent {
  const HeroSectionSplitExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return div(
      [
        Hero(
          layout: CoreHeroLayout.split,
          heroStyle: const CoreHeroStyle(minHeight: 280),
          media: div(
            [Text('미디어')],
            classes:
                'flex items-center justify-center h-44 bg-${cs.surfaceContainerHigh} text-${CoreTextStyles.titleMedium.name} text-${cs.onSurface}',
          ),
          child: div(
            [
              div(
                [Text('제품을 출시해 보세요')],
                classes: 'text-${CoreTextStyles.headlineSmall.name} text-${cs.onSurface}',
              ),
              const Gap.space12(),
              div(
                [
                  Text(
                    '글은 앞쪽에 놓여요. 미디어는 넓은 화면에서는 뒤에, 좁은 화면에서는 아래에 쌓여요.',
                  ),
                ],
                classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurfaceVariant}',
              ),
            ],
            classes: 'flex flex-col items-start',
          ),
        ),
      ],
      classes: 'w-full',
      styles: const Styles(raw: {'height': '280px'}),
    );
  }
}''';

// hero/hero_section_appear_example.dart
const _heroSectionAppearExample = '''
class HeroSectionAppearExample extends StatelessComponent {
  const HeroSectionAppearExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Hero(
          appear: true,
          semanticLabel: 'CoUI 소개',
          heroStyle: const CoreHeroStyle(minHeight: 280),
          child: div(
            [
              Text('CoUI에 오신 것을 환영해요').titleLarge.semiBold.onSurface,
              const Gap.space12(),
              Text(
                'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
                textAlign: .center,
              ).bodyMedium.onSurfaceVariant,
            ],
            classes: 'flex flex-col items-center',
          ),
        ),
      ],
      classes: 'w-full',
      styles: const Styles(raw: {'height': '280px'}),
    );
  }
}''';

// hero/hero_chain_example.dart
const _heroSectionChainExample = r'''
class HeroSectionChainExample extends StatelessComponent {
  const HeroSectionChainExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return div(
      [
        Hero(
              child: div(
                [
                  div(
                    [Text('CoUI에 오신 것을 환영해요')],
                    classes:
                        'text-${CoreTextStyles.titleLarge.name} font-${CoreFontWeight.scale.semibold} text-${cs.onSurface}',
                  ),
                  const Gap.space12(),
                  div(
                    [
                      Text(
                        'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
                      ),
                    ],
                    classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurfaceVariant} text-center',
                  ),
                ],
                classes: 'flex flex-col items-center',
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
      ],
      // w-full 은 클래스로 — docs 의 폭 부여 룰(:has(.w-full))이
      // 클래스만 매칭해서 inline width 로는 래퍼가 content-size 로 남는다.
      classes: 'w-full',
      styles: const Styles(raw: {'height': '280px'}),
    );
  }
}''';

// hero/hero_section_default_example.dart
const _heroSectionDefaultExample = r'''
class HeroSectionDefaultExample extends StatelessComponent {
  const HeroSectionDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return div(
      [
        Hero(
          heroStyle: const CoreHeroStyle(minHeight: 280),
          child: div(
            [
              div(
                [Text('CoUI에 오신 것을 환영해요')],
                classes:
                    'text-${CoreTextStyles.titleLarge.name} font-${CoreFontWeight.scale.semibold} text-${cs.onSurface}',
              ),
              const Gap.space12(),
              div(
                [
                  Text(
                    'Flutter와 Jaspr를 위한 크로스 플랫폼 디자인 시스템이에요.',
                  ),
                ],
                classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurfaceVariant} text-center',
              ),
            ],
            classes: 'flex flex-col items-center',
          ),
        ),
      ],
      // w-full 은 클래스로 — docs 의 폭 부여 룰(:has(.w-full))이
      // 클래스만 매칭해서 inline width 로는 래퍼가 content-size 로 남는다.
      classes: 'w-full',
      styles: const Styles(raw: {'height': '280px'}),
    );
  }
}''';
