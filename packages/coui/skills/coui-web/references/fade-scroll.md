# FadeScroll

Scroll edge fade wrapper

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/fade-scroll
- Related: [ChipGroup](chip-group.md), [ScrollArea](scroll-area.md), [OverflowMarquee](overflow-marquee.md), [ScrollableClient](scrollable-client.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class FadeScrollDefaultExample extends StatelessComponent {
  const FadeScrollDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        FadeScroll(
          child: div([
            for (var i = 0; i < 20; i += 1)
              div(
                [Text('항목 ${i + 1}').bodyMedium.onSurface],
                classes: 'py-${CoreSpace.scale.space8} px-${CoreSpace.scale.space16}',
              ),
          ]),
        ),
      ],
      classes: 'inline-flex',
      styles: Styles(raw: {'height': '${CoreSpace.space200}px'}),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class FadeScrollChainExample extends StatelessComponent {
  const FadeScrollChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        FadeScroll(
          child: div([
            for (var i = 0; i < 20; i += 1)
              div(
                [Text('항목 ${i + 1}').bodyMedium.onSurface],
                classes: 'py-${CoreSpace.scale.space8} px-${CoreSpace.scale.space16}',
              ),
          ]),
        ).withStyle(
          const CoreFadeScrollStyle(
            startOffset: CoreSpace.space80,
            endOffset: CoreSpace.space80,
            gradient: [
              CoreColor.token(CoreColors.primary),
              CoreColor.transparent,
            ],
          ),
        ),
      ],
      classes: 'inline-flex',
      styles: Styles(raw: {'height': '${CoreSpace.space200}px'}),
    );
  }
}
```

### `horizontal`

```dart
import 'package:coui_web/coui_web.dart';

class FadeScrollHorizontalExample extends StatelessComponent {
  const FadeScrollHorizontalExample({super.key});

  @override
  Component build(BuildContext context) {
    return FadeScroll(
      direction: .horizontal,
      showScrollbar: true,
      child: div(
        [
          for (var i = 0; i < 20; i += 1)
            div(
              [Text('항목 ${i + 1}').bodyMedium.onSurface],
              classes:
                  'flex items-center px-${CoreSpace.scale.space12} '
                  'whitespace-nowrap',
            ),
        ],
        classes: 'flex',
        styles: Styles(raw: {'width': 'max-content'}),
      ),
    );
  }
}
```

### `with-scrollbar`

```dart
import 'package:coui_web/coui_web.dart';

class FadeScrollWithScrollbarExample extends StatelessComponent {
  const FadeScrollWithScrollbarExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        FadeScroll(
          showScrollbar: true,
          child: div([
            for (var i = 0; i < 20; i += 1)
              div(
                [Text('항목 ${i + 1}').bodyMedium.onSurface],
                classes: 'py-${CoreSpace.scale.space8} px-${CoreSpace.scale.space16}',
              ),
          ]),
        ),
      ],
      classes: 'inline-flex',
      styles: Styles(raw: {'height': '${CoreSpace.space200}px'}),
    );
  }
}
```
