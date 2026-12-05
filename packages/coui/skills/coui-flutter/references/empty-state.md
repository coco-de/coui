# EmptyState

Empty placeholder

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/empty-state
- Related: [Alert](alert.md), [Skeleton](skeleton.md), [Loading](loading.md), [Banner](banner.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateDefaultExample extends StatefulWidget {
  const EmptyStateDefaultExample({super.key});

  @override
  State<EmptyStateDefaultExample> createState() => _EmptyStateDefaultExampleState();
}

class _EmptyStateDefaultExampleState extends State<EmptyStateDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: Text('결과가 없어요'),
      description: Text('검색어나 필터를 바꿔 보세요.'),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateChainExample extends StatefulWidget {
  const EmptyStateChainExample({super.key});

  @override
  State<EmptyStateChainExample> createState() => _EmptyStateChainExampleState();
}

class _EmptyStateChainExampleState extends State<EmptyStateChainExample> {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: Text('결과가 없어요'),
      description: Text('검색어나 필터를 바꿔 보세요.'),
    ).withStyle(
      const CoreEmptyStateStyle(
        minHeight: 200,
        padding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space24,
          vertical: CoreSpace.space8,
        ),
      ),
    );
  }
}
```

### `normal`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateNormalExample extends StatefulWidget {
  const EmptyStateNormalExample({super.key});

  @override
  State<EmptyStateNormalExample> createState() => _EmptyStateNormalExampleState();
}

class _EmptyStateNormalExampleState extends State<EmptyStateNormalExample> {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      variant: CoreEmptyStateVariant.normal,
      title: Text('결과가 없어요'),
      description: Text('검색어나 필터를 바꿔 보세요.'),
    );
  }
}
```

### `failure`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateFailureExample extends StatefulWidget {
  const EmptyStateFailureExample({super.key});

  @override
  State<EmptyStateFailureExample> createState() => _EmptyStateFailureExampleState();
}

class _EmptyStateFailureExampleState extends State<EmptyStateFailureExample> {
  @override
  Widget build(BuildContext context) {
    return EmptyState(
      tone: CoreEmptyStateTone.failure,
      icon: const Icon(LucideIcons.circleAlert),
      title: const Text('결과를 불러오지 못했어요'),
      description: const Text('연결을 확인하고 다시 시도해 주세요.'),
      action: Button(
        variant: CoreButtonVariant.outline,
        onPressed: () {},
        child: const Text('다시 시도'),
      ),
    );
  }
}
```

### `large`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateLargeExample extends StatefulWidget {
  const EmptyStateLargeExample({super.key});

  @override
  State<EmptyStateLargeExample> createState() => _EmptyStateLargeExampleState();
}

class _EmptyStateLargeExampleState extends State<EmptyStateLargeExample> {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      variant: CoreEmptyStateVariant.large,
      icon: Icon(LucideIcons.inbox),
      title: Text('아직 항목이 없어요'),
      description: Text('첫 항목을 추가해 시작해 보세요.'),
    );
  }
}
```

### `success`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class EmptyStateSuccessExample extends StatefulWidget {
  const EmptyStateSuccessExample({super.key});

  @override
  State<EmptyStateSuccessExample> createState() => _EmptyStateSuccessExampleState();
}

class _EmptyStateSuccessExampleState extends State<EmptyStateSuccessExample> {
  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      tone: CoreEmptyStateTone.success,
      icon: Icon(LucideIcons.circleCheck),
      title: Text('모두 끝났어요'),
      description: Text('모든 항목을 처리했어요.'),
    );
  }
}
```
