// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `card`, by variant.
String cardCode(String? variant) {
  return switch (variant) {
    'chain' => _cardChainExample,
    'filled' => _cardFilledExample,
    'elevated' => _cardElevatedExample,
    _ => _cardDefaultExample,
  };
}

// card/card_chain_example.dart
const _cardChainExample = '''
class CardChainExample extends StatelessWidget {
  const CardChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        Card(
          header: const Text('프로젝트 요약'),
          body: const Text('이번 주 진행 상황을 확인해 보세요.'),
          footer: Button(
            variant: CoreButtonVariant.primary,
            onPressed: () {},
            child: const Text('자세히 보기'),
          ),
        ).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // 여러 속성을 한 스타일로 지정합니다.
        Card(
          header: const Text('프로젝트 요약'),
          body: const Text('이번 주 진행 상황을 확인해 보세요.'),
          footer: Button(
            variant: CoreButtonVariant.primary,
            onPressed: () {},
            child: const Text('자세히 보기'),
          ),
        ).withStyle(
          const CoreCardStyle(
            padding: CoreEdgeInsets.all(CoreSpace.space24),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
            backgroundColor: .surfaceContainerHighest,
            borderColor: .tertiary,
          ),
        ),
      ],
    );
  }
}''';

// card/card_filled_example.dart
const _cardFilledExample = '''
class CardFilledExample extends StatelessWidget {
  const CardFilledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      variant: CoreCardVariant.filled,
      header: Text('채운 카드'),
      body: Text('서피스 컨테이너 색으로 채운 카드예요.'),
    );
  }
}''';

// card/card_elevated_example.dart
const _cardElevatedExample = '''
class CardElevatedExample extends StatelessWidget {
  const CardElevatedExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      cardStyle: CoreCardStyle(elevation: CoreCardElevation.medium),
      header: Text('띄운 카드'),
      body: Text('중간 높이의 그림자를 드리운 카드예요.'),
    );
  }
}''';

// card/card_default_example.dart
const _cardDefaultExample = '''
class CardDefaultExample extends StatelessWidget {
  const CardDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      header: const Text('프로젝트 요약'),
      body: const Text('이번 주 진행 상황을 확인해 보세요.'),
      footer: Button(
        variant: CoreButtonVariant.primary,
        onPressed: () {},
        child: const Text('자세히 보기'),
      ),
    );
  }
}''';
