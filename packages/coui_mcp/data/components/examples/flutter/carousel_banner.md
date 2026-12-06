# CarouselBanner examples for Flutter

Promotional strip for a banner carousel

- Package: `coui_flutter`
- Class: `CarouselBanner`
- Documentation: https://coui.cocode.im/components/carousel-banner

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CarouselBannerDefaultExample extends StatelessWidget {
  const CarouselBannerDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CarouselBanner(
      thumbnail: const Icon(LucideIcons.image),
      title: Text('겨울 시즌 할인'),
      description: Text('12월 31일까지 전 상품 20% 할인'),
    );
  }
}
```

## `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CarouselBannerChainExample extends StatelessWidget {
  const CarouselBannerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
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

## `md`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CarouselBannerMdExample extends StatelessWidget {
  const CarouselBannerMdExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CarouselBanner(
      size: CoreCarouselBannerSize.md,
      thumbnail: const Icon(LucideIcons.image),
      title: Text('회원 할인'),
      description: Text('4월 말까지 묶음 상품 20% 할인'),
    );
  }
}
```
