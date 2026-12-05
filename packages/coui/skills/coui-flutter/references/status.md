# Status

Status indicator

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/status
- Related: [Avatar](avatar.md), [Badge](badge.md), [ValidationBadge](validation-badge.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StatusDefaultExample extends StatefulWidget {
  const StatusDefaultExample({super.key});

  @override
  State<StatusDefaultExample> createState() => _StatusDefaultExampleState();
}

class _StatusDefaultExampleState extends State<StatusDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const Status(
      color: CoreStatusColor.primary,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StatusChainExample extends StatefulWidget {
  const StatusChainExample({super.key});

  @override
  State<StatusChainExample> createState() => _StatusChainExampleState();
}

class _StatusChainExampleState extends State<StatusChainExample> {
  @override
  Widget build(BuildContext context) {
    return const Status(
          color: CoreStatusColor.primary,
          size: CoreStatusSize.lg,
        )
        .withStyle(
          const CoreStatusStyle(
            size: CoreSize.size24,
            color: CoreColor.token(CoreColors.tertiary),
          ),
        )
        .radius16;
  }
}
```

### `success`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StatusSuccessExample extends StatefulWidget {
  const StatusSuccessExample({super.key});

  @override
  State<StatusSuccessExample> createState() => _StatusSuccessExampleState();
}

class _StatusSuccessExampleState extends State<StatusSuccessExample> {
  @override
  Widget build(BuildContext context) {
    return const Status(
      color: CoreStatusColor.success,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `warning`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StatusWarningExample extends StatefulWidget {
  const StatusWarningExample({super.key});

  @override
  State<StatusWarningExample> createState() => _StatusWarningExampleState();
}

class _StatusWarningExampleState extends State<StatusWarningExample> {
  @override
  Widget build(BuildContext context) {
    return const Status(
      color: CoreStatusColor.warning,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `error`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StatusErrorExample extends StatefulWidget {
  const StatusErrorExample({super.key});

  @override
  State<StatusErrorExample> createState() => _StatusErrorExampleState();
}

class _StatusErrorExampleState extends State<StatusErrorExample> {
  @override
  Widget build(BuildContext context) {
    return const Status(
      color: CoreStatusColor.error,
      size: CoreStatusSize.lg,
    );
  }
}
```
