# CarouselBanner

Promotional strip for a banner carousel

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/carousel-banner
- Related: [Carousel](carousel.md), [Card](card.md), [Banner](banner.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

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
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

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
}
```

### `md`

```dart
import 'package:coui_web/coui_web.dart';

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
}
```
