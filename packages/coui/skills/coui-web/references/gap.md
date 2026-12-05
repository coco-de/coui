# Gap

Spacing utility

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/gap
- Related: [Join](join.md), [Divider](divider.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class GapDefaultExample extends StatelessComponent {
  const GapDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        Gap.space16(),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'inline-flex flex-row items-center',
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class GapChainExample extends StatelessComponent {
  const GapChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        const Gap.space16().withStyle(
          const CoreGapStyle(
            size: CoreSpace.space64,
            crossAxisExtent: CoreSpace.space24,
            color: CoreColor.token(CoreColors.primary),
          ),
        ),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'inline-flex flex-row items-center',
    );
  }
}
```

### `max`

```dart
import 'package:coui_web/coui_web.dart';

class GapMaxExample extends StatelessComponent {
  const GapMaxExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        MaxGap.space64(),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'flex flex-row items-center w-full',
    );
  }
}
```

### `sliver`

```dart
import 'package:coui_web/coui_web.dart';

class GapSliverExample extends StatelessComponent {
  const GapSliverExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    final textClass = 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    return div(
      [
        div([Text('위 항목')], classes: textClass),
        SliverGap.space24(),
        div([Text('가운데 항목')], classes: textClass),
        SliverGap.space24(),
        div([Text('아래 항목')], classes: textClass),
      ],
      // `w-full` mirrors Flutter's `CustomScrollView`, which always
      // stretches to the cross-axis extent — without it the column
      // shrinks to fit and the preview centres it while Flutter's list
      // sits at the left edge.
      classes: 'flex flex-col items-start w-full',
      styles: Styles(raw: {'height': '${160 / 16}rem'}),
    );
  }
}
```
