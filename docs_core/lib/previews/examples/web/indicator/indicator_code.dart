// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `indicator`, by variant.
String indicatorCode(String? variant) {
  return switch (variant) {
    'chain' => _indicatorChainExample,
    'bottom-start' => _indicatorBottomStartExample,
    _ => _indicatorDefaultExample,
  };
}

// indicator/indicator_chain_example.dart
const _indicatorChainExample = '''
class IndicatorChainExample extends StatelessComponent {
  const IndicatorChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Indicator(
      item: Status(
        color: CoreStatusColor.success,
        size: CoreStatusSize.lg,
      ),
      child: Avatar(initials: 'C'),
    ).withStyle(
      const CoreIndicatorStyle(offset: CoreSpace.space8),
    );
  }
}''';

// indicator/indicator_bottom_start_example.dart
const _indicatorBottomStartExample = '''
class IndicatorBottomStartExample extends StatelessComponent {
  const IndicatorBottomStartExample({super.key});

  @override
  Component build(BuildContext context) {
    return Indicator(
      horizontalPosition: CoreIndicatorHorizontalPosition.start,
      verticalPosition: CoreIndicatorVerticalPosition.bottom,
      item: Status(
        color: CoreStatusColor.warning,
        size: CoreStatusSize.lg,
      ),
      child: Avatar(initials: 'C'),
    );
  }
}''';

// indicator/indicator_default_example.dart
const _indicatorDefaultExample = '''
class IndicatorDefaultExample extends StatelessComponent {
  const IndicatorDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Indicator(
      item: Status(
        color: CoreStatusColor.success,
        size: CoreStatusSize.lg,
      ),
      child: Avatar(initials: 'C'),
    );
  }
}''';
