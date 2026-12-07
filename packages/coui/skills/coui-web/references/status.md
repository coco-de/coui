# Status

Status indicator

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/status
- Related: [Avatar](avatar.md), [Badge](badge.md), [ValidationBadge](validation-badge.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class StatusDefaultExample extends StatefulComponent {
  const StatusDefaultExample({super.key});

  @override
  State<StatusDefaultExample> createState() => _StatusDefaultExampleState();
}

class _StatusDefaultExampleState extends State<StatusDefaultExample> {
  @override
  Component build(BuildContext context) {
    return Status(
      color: CoreStatusColor.primary,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class StatusChainExample extends StatefulComponent {
  const StatusChainExample({super.key});

  @override
  State<StatusChainExample> createState() => _StatusChainExampleState();
}

class _StatusChainExampleState extends State<StatusChainExample> {
  @override
  Component build(BuildContext context) {
    return Status(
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
import 'package:coui_web/coui_web.dart';

class StatusSuccessExample extends StatefulComponent {
  const StatusSuccessExample({super.key});

  @override
  State<StatusSuccessExample> createState() => _StatusSuccessExampleState();
}

class _StatusSuccessExampleState extends State<StatusSuccessExample> {
  @override
  Component build(BuildContext context) {
    return Status(
      color: CoreStatusColor.success,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `warning`

```dart
import 'package:coui_web/coui_web.dart';

class StatusWarningExample extends StatefulComponent {
  const StatusWarningExample({super.key});

  @override
  State<StatusWarningExample> createState() => _StatusWarningExampleState();
}

class _StatusWarningExampleState extends State<StatusWarningExample> {
  @override
  Component build(BuildContext context) {
    return Status(
      color: CoreStatusColor.warning,
      size: CoreStatusSize.lg,
    );
  }
}
```

### `error`

```dart
import 'package:coui_web/coui_web.dart';

class StatusErrorExample extends StatefulComponent {
  const StatusErrorExample({super.key});

  @override
  State<StatusErrorExample> createState() => _StatusErrorExampleState();
}

class _StatusErrorExampleState extends State<StatusErrorExample> {
  @override
  Component build(BuildContext context) {
    return Status(
      color: CoreStatusColor.error,
      size: CoreStatusSize.lg,
    );
  }
}
```
