# BottomActionBar

Bottom action bar — the primary and secondary actions at the foot of a screen

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/bottom-action-bar
- Related: [Scaffold](scaffold.md), [Button](button.md), [Dock](dock.md), [AppBar](app-bar.md), [PageHeader](page-header.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class BottomActionBarDefaultExample extends StatelessComponent {
  const BottomActionBarDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomActionBar(
      description: const Text('계속하면 이용약관에 동의한 것으로 봐요'),
      primaryAction: Button(
        variant: .primary,
        size: .xl,
        onPressed: () {},
        child: const Text('등록하기'),
      ),
      secondaryAction: Button(
        variant: .ghost,
        size: .lg,
        onPressed: () {},
        child: const Text('나중에 하기'),
      ),
    );
  }
}
```

### `horizontal`

```dart
import 'package:coui_web/coui_web.dart';

class BottomActionBarHorizontalExample extends StatelessComponent {
  const BottomActionBarHorizontalExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomActionBar(
      layout: .horizontal,
      primaryAction: Button(
        variant: .primary,
        size: .xl,
        onPressed: () {},
        child: const Text('등록하기'),
      ),
      secondaryAction: Button(
        variant: .ghost,
        size: .xl,
        onPressed: () {},
        child: const Text('나중에 하기'),
      ),
    );
  }
}
```

### `scaffold`

```dart
import 'package:coui_web/coui_web.dart';

class BottomActionBarScaffoldExample extends StatelessComponent {
  const BottomActionBarScaffoldExample({super.key});

  @override
  Component build(BuildContext context) {
    // Fixed-height frame (matches the Flutter preview canvas height)
    // so the scaffold's `min-h-full` has a definite parent to fill —
    // the Flutter twin fills its canvas constraints the same way.
    return div(
      [
        Scaffold(
          headers: [AppBar(title: const Text('새 항목 등록').titleMedium)],
          footers: [
            BottomActionBar(
              description: const Text('계속하면 이용약관에 동의한 것으로 봐요'),
              primaryAction: Button(
                variant: .primary,
                size: .xl,
                onPressed: () {},
                child: const Text('등록하기'),
              ),
              secondaryAction: Button(
                variant: .ghost,
                size: .lg,
                onPressed: () {},
                child: const Text('나중에 하기'),
              ),
            ),
          ],
          child: ScrollArea(
            scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: CoreSize.size128),
            child: div(
              [
                for (var i = 1; i <= 12; i += 1) Text('등록 정보 $i').bodyMedium,
              ],
              classes: 'flex flex-col p-${CoreSpace.scale.space20} gap-${CoreSpace.scale.space8}',
            ),
          ),
        ),
      ],
      classes: 'w-full',
      styles: Styles(raw: const {'height': '${384 / 16}rem'}),
    );
  }
}
```

### `summary-compact`

```dart
import 'package:coui_web/coui_web.dart';

class BottomActionBarSummaryCompactExample extends StatelessComponent {
  const BottomActionBarSummaryCompactExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomActionBar(
      layout: .summaryCompact,
      summaryLabel: const Text('총 금액'),
      summaryValue: const Text('64,000원'),
      primaryAction: Button(
        variant: .primary,
        size: .lg,
        onPressed: () {},
        child: const Text('결제하기'),
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class BottomActionBarChainExample extends StatelessComponent {
  const BottomActionBarChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomActionBar(
      description: const Text('계속하면 이용약관에 동의한 것으로 봐요'),
      primaryAction: Button(
        variant: .primary,
        size: .xl,
        onPressed: () {},
        child: const Text('등록하기'),
      ),
    ).withStyle(
      const CoreBottomActionBarStyle(
        backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
        descriptionTextAlign: .start,
        spacing: CoreSpace.space12,
      ),
    );
  }
}
```
