// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `carousel-banner`, by variant.
String carouselBannerWebCode(String? variant) {
  return switch (variant) {
    'chain' => _carouselBannerChainExample,
    'md' => _carouselBannerMdExample,
    _ => _carouselBannerDefaultExample,
  };
}

// carousel_banner/carousel_banner_chain_example.dart
const _carouselBannerChainExample = '''
class CarouselBannerChainExample extends StatelessComponent {
  const CarouselBannerChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return CarouselBanner(
      thumbnail: const Icon(LucideIcons.image),
      title: Text('회원 할인'),
      description: Text('묶음 상품 20% 할인'),
    ).withStyle(
      const CoreCarouselBannerStyle(
        backgroundColor: CoreColor.token(CoreColors.secondaryContainer),
        thumbnailBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
      ),
    );
  }
}''';

// carousel_banner/carousel_banner_md_example.dart
const _carouselBannerMdExample = '''
class CarouselBannerMdExample extends StatelessComponent {
  const CarouselBannerMdExample({super.key});

  @override
  Component build(BuildContext context) {
    return CarouselBanner(
      size: CoreCarouselBannerSize.md,
      thumbnail: const Icon(LucideIcons.image),
      title: Text('회원 할인'),
      description: Text('4월 말까지 묶음 상품 20% 할인'),
    );
  }
}''';

// carousel_banner/carousel_banner_default_example.dart
const _carouselBannerDefaultExample = '''
class CarouselBannerDefaultExample extends StatelessComponent {
  const CarouselBannerDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return CarouselBanner(
      thumbnail: const Icon(LucideIcons.image),
      title: Text('겨울 시즌 할인'),
      description: Text('12월 31일까지 전 상품 20% 할인'),
    );
  }
}''';
