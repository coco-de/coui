# DisclosureBadge

Static badge stating whether a source can be opened now

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/disclosure-badge
- Related: [Link](link.md), [Badge](badge.md), [Chip](chip.md), [ValidationBadge](validation-badge.md), [Status](status.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureBadgeDefaultExample extends StatelessWidget {
  const DisclosureBadgeDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.open,
      label: '근거 공개',
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureBadgeChainExample extends StatelessWidget {
  const DisclosureBadgeChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.commitment,
      label: '킥오프 시 제공',
    ).withStyle(
      const CoreDisclosureBadgeStyle(
        foregroundColor: CoreColor.token(CoreColors.primary),
        borderColor: CoreColor.token(CoreColors.primary),
        borderWidth: CoreStrokeWidth.stroke2,
        borderRadius: CoreBorderRadius.all(CoreRadius.radius8),
        padding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space8,
          vertical: CoreSpace.space4,
        ),
        labelStyle: CoreTextStyle.token(CoreTextStyles.labelMedium),
        markerSize: CoreSize.size6,
        markerSpacing: CoreSpace.space6,
      ),
    );
  }
}
```

### `commitment`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureBadgeCommitmentExample extends StatelessWidget {
  const DisclosureBadgeCommitmentExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.commitment,
      label: '계약 시 제공',
    );
  }
}
```

### `private`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureBadgePrivateExample extends StatelessWidget {
  const DisclosureBadgePrivateExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.private,
      label: '비공개 · NDA',
    );
  }
}
```
