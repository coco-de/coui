// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `progress`, by variant.
String progressCode(String? variant) {
  return switch (variant) {
    'chain' => _progressChainExample,
    'indeterminate' => _progressIndeterminateExample,
    'radial' => _progressRadialExample,
    'tone' => _progressToneExample,
    'labelled' => _progressLabelledExample,
    'segments' => _progressSegmentsExample,
    _ => _progressDefaultExample,
  };
}

// progress/progress_chain_example.dart
const _progressChainExample = '''
class ProgressChainExample extends StatefulComponent {
  const ProgressChainExample({super.key});

  @override
  State<ProgressChainExample> createState() => _ProgressChainExampleState();
}

class _ProgressChainExampleState extends State<ProgressChainExample> {
  @override
  Component build(BuildContext context) {
    return div(
      [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        Progress(value: 0.65).radius16.fillColor(.primary),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(minHeight)까지 한 번에.
        Progress(value: 0.65).withStyle(
          const CoreProgressStyle(
            color: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            minHeight: CoreSpace.space16,
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}''';

// progress/progress_indeterminate_example.dart
const _progressIndeterminateExample = '''
class ProgressIndeterminateExample extends StatelessComponent {
  const ProgressIndeterminateExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress();
  }
}''';

// progress/progress_radial_example.dart
const _progressRadialExample = '''
class ProgressRadialExample extends StatefulComponent {
  const ProgressRadialExample({super.key});

  @override
  State<ProgressRadialExample> createState() => _ProgressRadialExampleState();
}

class _ProgressRadialExampleState extends State<ProgressRadialExample> {
  @override
  Component build(BuildContext context) {
    return const RadialProgress(
      value: 75,
      showValueText: true,
      radialProgressStyle: CoreRadialProgressStyle(size: 64),
    );
  }
}''';

// progress/progress_tone_example.dart
const _progressToneExample = '''
class ProgressToneExample extends StatelessComponent {
  const ProgressToneExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const Progress(value: 0.65),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.success),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.warning),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.destructive),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}''';

// progress/progress_labelled_example.dart
const _progressLabelledExample = '''
class ProgressLabelledExample extends StatelessComponent {
  const ProgressLabelledExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress(
      value: 0.62,
      label: Text('팀 요금제'),
      valueLabel: Text('62%'),
      caption: Text('AI 사용량 · 18일 남음'),
    );
  }
}''';

// progress/progress_segments_example.dart
const _progressSegmentsExample = '''
class ProgressSegmentsExample extends StatelessComponent {
  const ProgressSegmentsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress(
      value: 1,
      max: 2,
      segments: 2,
      size: CoreProgressSize.xs,
      label: Text('1 / 2단계'),
      progressStyle: CoreProgressStyle(
        labelStyle: CoreTextStyle(
          color: CoreColor.token(CoreColors.primary),
        ),
      ),
    );
  }
}''';

// progress/progress_default_example.dart
const _progressDefaultExample = '''
class ProgressDefaultExample extends StatefulComponent {
  const ProgressDefaultExample({super.key});

  @override
  State<ProgressDefaultExample> createState() => _ProgressDefaultExampleState();
}

class _ProgressDefaultExampleState extends State<ProgressDefaultExample> {
  @override
  Component build(BuildContext context) {
    return Progress(value: 0.65);
  }
}''';
