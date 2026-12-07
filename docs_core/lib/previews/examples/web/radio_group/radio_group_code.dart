// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `radio-group`, by variant.
String radioGroupCode(String? variant) {
  return switch (variant) {
    'chain' => _radioGroupChainExample,
    'card' => _radioGroupCardExample,
    _ => _radioGroupDefaultExample,
  };
}

// radio_group/radio_group_chain_example.dart
const _radioGroupChainExample = '''
class RadioGroupChainExample extends StatefulComponent {
  const RadioGroupChainExample({super.key});

  @override
  State<RadioGroupChainExample> createState() => _RadioGroupChainExampleState();
}

class _RadioGroupChainExampleState extends State<RadioGroupChainExample> {
  String? _selected = 'option1';

  @override
  Component build(BuildContext context) {
    return RadioGroup(
      value: _selected,
      onChanged: (v) => setState(() => _selected = v),
      options: const [
        (value: 'option1', label: '옵션 1'),
        (value: 'option2', label: '옵션 2'),
        (value: 'option3', label: '옵션 3'),
      ],
    ).withStyle(
      const CoreRadioGroupStyle(
        indicatorActiveColor: CoreColor.token(CoreColors.tertiary),
        indicatorBorderColor: CoreColor.token(CoreColors.tertiary),
        indicatorBorderWidth: CoreStrokeWidth.stroke3,
        selectedIndicatorBorderWidth: CoreStrokeWidth.stroke6,
        indicatorSize: CoreSize.size24,
        itemSpacing: CoreSpace.space16,
      ),
    );
  }
}''';

// radio_group/radio_group_card_example.dart
const _radioGroupCardExample = r'''
class RadioGroupCardExample extends StatefulComponent {
  const RadioGroupCardExample({super.key});

  @override
  State<RadioGroupCardExample> createState() => _RadioGroupCardExampleState();
}

class _RadioGroupCardExampleState extends State<RadioGroupCardExample> {
  static const _plans = [
    (value: 'basic', label: 'Basic', description: '개인 프로젝트에 알맞아요'),
    (value: 'pro', label: 'Pro', description: '성장하는 팀에 알맞아요'),
    (value: 'enterprise', label: 'Enterprise', description: '고급 보안과 지원을 제공해요'),
  ];

  String? _selected = 'pro';

  @override
  Component build(BuildContext context) {
    // 설명이 붙은 선택지 — 타일마다 인디케이터 · 제목 · 설명을 담는다.
    return div(
      [
        RadioGroup(
          value: _selected,
          onChanged: (v) => setState(() => _selected = v),
          variant: CoreRadioGroupVariant.card,
          child: div(
            [
              for (final plan in _plans)
                Radio(
                  value: plan.value,
                  label: plan.label,
                  description: plan.description,
                ),
            ],
            classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
          ),
        ),
      ],
      // 타일 열이 Flutter 처럼 프리뷰 너비를 채운다.
      classes: 'w-full',
    );
  }
}''';

// radio_group/radio_group_default_example.dart
const _radioGroupDefaultExample = '''
class RadioGroupDefaultExample extends StatefulComponent {
  const RadioGroupDefaultExample({super.key});

  @override
  State<RadioGroupDefaultExample> createState() => _RadioGroupDefaultExampleState();
}

class _RadioGroupDefaultExampleState extends State<RadioGroupDefaultExample> {
  String? _selected = 'option1';

  @override
  Component build(BuildContext context) {
    return RadioGroup(
      value: _selected,
      onChanged: (v) => setState(() => _selected = v),
      options: const [
        (value: 'option1', label: '옵션 1'),
        (value: 'option2', label: '옵션 2'),
        (value: 'option3', label: '옵션 3'),
      ],
    );
  }
}''';
