// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `status`, by variant.
String statusCode(String? variant) {
  return switch (variant) {
    'chain' => _statusChainExample,
    'success' => _statusSuccessExample,
    'warning' => _statusWarningExample,
    'error' => _statusErrorExample,
    _ => _statusDefaultExample,
  };
}

// status/status_chain_example.dart
const _statusChainExample = '''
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
}''';

// status/status_success_example.dart
const _statusSuccessExample = '''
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
}''';

// status/status_warning_example.dart
const _statusWarningExample = '''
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
}''';

// status/status_error_example.dart
const _statusErrorExample = '''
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
}''';

// status/status_default_example.dart
const _statusDefaultExample = '''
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
}''';
