# TextBlock

Semantic prose text block

- Package: `coui_web`
- Group: Text
- Documentation: https://coui.cocode.im/components/text-block
- Related: [Text](text.md), [Selectable Text](selectable-text.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class TextBlockDefaultExample extends StatelessComponent {
  const TextBlockDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      styles: Styles(raw: {'width': '360px'}),
      [
        div(
          classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          [
            TextBlock(text: '문서 제목', element: CoreTextBlockElement.h3),
            TextBlock(
              text: '본문은 paragraph 역할로 렌더됩니다. element 가 시맨틱 타이포 역할을 고릅니다.',
            ),
          ],
        ),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class TextBlockChainExample extends StatelessComponent {
  const TextBlockChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      styles: Styles(raw: {'width': '360px'}),
      [
        div(
          classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          [
            TextBlock(text: '문서 제목', element: CoreTextBlockElement.h3),
            TextBlock(
              text: '본문은 paragraph 역할로 렌더됩니다. element 가 시맨틱 타이포 역할을 고릅니다.',
            ),
            TextBlock(
              text: 'blockquote 는 왼쪽에 강조 테두리를 가진다.',
              element: CoreTextBlockElement.blockquote,
            ).withStyle(
              const CoreTextBlockStyle(
                blockQuoteBorderColor: CoreColor.token(CoreColors.primary),
                blockQuoteBorderWidth: CoreStrokeWidth.stroke4,
                blockQuotePadding: CoreEdgeInsets.directional(
                  start: CoreSpace.space16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
```
