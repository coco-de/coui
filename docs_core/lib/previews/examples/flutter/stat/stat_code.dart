// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `stat`, by variant.
String statCode(String? variant) {
  return switch (variant) {
    'outlined' => _statOutlinedExample,
    'empty' => _statEmptyExample,
    'chain' => _statChainExample,
    _ => _statDefaultExample,
  };
}

// stat/stat_outlined_example.dart
const _statOutlinedExample = '''
class StatOutlinedExample extends StatefulWidget {
  const StatOutlinedExample({super.key});

  @override
  State<StatOutlinedExample> createState() => _StatOutlinedExampleState();
}

class _StatOutlinedExampleState extends State<StatOutlinedExample> {
  @override
  Widget build(BuildContext context) {
    return const Stat(
      label: '총매출',
      value: '4,523만',
      unit: '원',
      variant: CoreStatVariant.outlined,
      change: '+20.1%',
      changeType: CoreStatChangeType.positive,
      description: '환불 전 금액',
    );
  }
}''';

// stat/stat_empty_example.dart
const _statEmptyExample = '''
class StatEmptyExample extends StatefulWidget {
  const StatEmptyExample({super.key});

  @override
  State<StatEmptyExample> createState() => _StatEmptyExampleState();
}

class _StatEmptyExampleState extends State<StatEmptyExample> {
  @override
  Widget build(BuildContext context) {
    return const Stat(
      label: '총매출',
      unit: '원',
      description: '아직 집계 전이에요',
    );
  }
}''';

// stat/stat_chain_example.dart
const _statChainExample = '''
class StatChainExample extends StatefulWidget {
  const StatChainExample({super.key});

  @override
  State<StatChainExample> createState() => _StatChainExampleState();
}

class _StatChainExampleState extends State<StatChainExample> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        const Stat(
          label: '총매출',
          value: '4,523만 원',
          change: '+20.1%',
          changeType: CoreStatChangeType.positive,
        ).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(padding)까지 한 번에.
        const Stat(
          label: '총매출',
          value: '4,523만 원',
          change: '+20.1%',
          changeType: CoreStatChangeType.positive,
        ).withStyle(
          const CoreStatStyle(
            backgroundColor: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
    );
  }
}''';

// stat/stat_default_example.dart
const _statDefaultExample = '''
class StatDefaultExample extends StatefulWidget {
  const StatDefaultExample({super.key});

  @override
  State<StatDefaultExample> createState() => _StatDefaultExampleState();
}

class _StatDefaultExampleState extends State<StatDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const Stat(
      label: '총매출',
      value: '4,523만',
      unit: '원',
      change: '+20.1%',
      changeType: CoreStatChangeType.positive,
      description: '환불 전 금액',
    );
  }
}''';
