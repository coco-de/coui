// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `accordion`, by variant.
String accordionCode(String? variant) {
  return switch (variant) {
    'chain' => _accordionChainExample,
    _ => _accordionDefaultExample,
  };
}

// accordion/accordion_chain_example.dart
const _accordionChainExample = '''
class AccordionChainExample extends StatelessWidget {
  const AccordionChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        const Accordion(
          items: [
            AccordionItem(
              title: '환불 정책은 어떻게 되나요?',
              content: Text('구매 후 30일 안에 전액 환불을 요청할 수 있어요.'),
              expanded: true,
            ),
            AccordionItem(
              title: '요금제는 어떻게 해지하나요?',
              content: Text(
                '설정의 결제 메뉴에서 언제든 해지할 수 있어요.',
              ),
            ),
            AccordionItem(
              title: '이메일을 바꿀 수 있나요?',
              content: Text(
                '계정 설정에서 언제든 새 이메일로 바꿀 수 있어요.',
              ),
            ),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor/borderWidth)까지.
        const Accordion(
          items: [
            AccordionItem(
              title: '환불 정책은 어떻게 되나요?',
              content: Text('구매 후 30일 안에 전액 환불을 요청할 수 있어요.'),
              expanded: true,
            ),
            AccordionItem(
              title: '요금제는 어떻게 해지하나요?',
              content: Text(
                '설정의 결제 메뉴에서 언제든 해지할 수 있어요.',
              ),
            ),
            AccordionItem(
              title: '이메일을 바꿀 수 있나요?',
              content: Text(
                '계정 설정에서 언제든 새 이메일로 바꿀 수 있어요.',
              ),
            ),
          ],
        ).withStyle(
          const CoreAccordionStyle(
            backgroundColor: CoreColor.token(
              CoreColors.surfaceContainerHighest,
            ),
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderWidth: CoreStrokeWidth.stroke2,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
          ),
        ),
      ],
    );
  }
}''';

// accordion/accordion_default_example.dart
const _accordionDefaultExample = '''
class AccordionDefaultExample extends StatelessWidget {
  const AccordionDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Accordion(
      items: [
        AccordionItem(
          title: '환불 정책은 어떻게 되나요?',
          content: Text('구매 후 30일 안에 전액 환불을 요청할 수 있어요.'),
          expanded: true,
        ),
        AccordionItem(
          title: '요금제는 어떻게 해지하나요?',
          content: Text(
            '설정의 결제 메뉴에서 언제든 해지할 수 있어요.',
          ),
        ),
        AccordionItem(
          title: '이메일을 바꿀 수 있나요?',
          content: Text(
            '계정 설정에서 언제든 새 이메일로 바꿀 수 있어요.',
          ),
        ),
      ],
    );
  }
}''';
