// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `progress`, by variant.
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
class ProgressChainExample extends StatefulWidget {
  const ProgressChainExample({super.key});

  @override
  State<ProgressChainExample> createState() => _ProgressChainExampleState();
}

class _ProgressChainExampleState extends State<ProgressChainExample> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        SizedBox(
          width: double.infinity,
          child: const Progress(value: 0.65).radius16.fillColor(.primary),
        ),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(minHeight)까지 한 번에.
        SizedBox(
          width: double.infinity,
          child: const Progress(value: 0.65).withStyle(
            const CoreProgressStyle(
              color: .tertiary,
              borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
              minHeight: CoreSpace.space16,
            ),
          ),
        ),
      ],
    );
  }
}''';

// progress/progress_indeterminate_example.dart
const _progressIndeterminateExample = '''
class ProgressIndeterminateExample extends StatelessWidget {
  const ProgressIndeterminateExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      child: Progress(),
    );
  }
}''';

// progress/progress_radial_example.dart
const _progressRadialExample = '''
class ProgressRadialExample extends StatefulWidget {
  const ProgressRadialExample({super.key});

  @override
  State<ProgressRadialExample> createState() => _ProgressRadialExampleState();
}

class _ProgressRadialExampleState extends State<ProgressRadialExample> {
  @override
  Widget build(BuildContext context) {
    return const RadialProgress(
      value: 75,
      showValueText: true,
      radialProgressStyle: CoreRadialProgressStyle(size: 64),
    );
  }
}''';

// progress/progress_tone_example.dart
const _progressToneExample = '''
class ProgressToneExample extends StatelessWidget {
  const ProgressToneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Progress(value: 0.65),
        Gap.space8(),
        Progress(value: 0.65, tone: CoreProgressTone.success),
        Gap.space8(),
        Progress(value: 0.65, tone: CoreProgressTone.warning),
        Gap.space8(),
        Progress(value: 0.65, tone: CoreProgressTone.destructive),
      ],
    );
  }
}''';

// progress/progress_labelled_example.dart
const _progressLabelledExample = '''
class ProgressLabelledExample extends StatelessWidget {
  const ProgressLabelledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      child: Progress(
        value: 0.62,
        label: Text('팀 요금제'),
        valueLabel: Text('62%'),
        caption: Text('AI 사용량 · 18일 남음'),
      ),
    );
  }
}''';

// progress/progress_segments_example.dart
const _progressSegmentsExample = '''
class ProgressSegmentsExample extends StatelessWidget {
  const ProgressSegmentsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      child: Progress(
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
      ),
    );
  }
}''';

// progress/progress_default_example.dart
const _progressDefaultExample = '''
class ProgressDefaultExample extends StatefulWidget {
  const ProgressDefaultExample({super.key});

  @override
  State<ProgressDefaultExample> createState() => _ProgressDefaultExampleState();
}

class _ProgressDefaultExampleState extends State<ProgressDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      child: Progress(value: 0.65),
    );
  }
}''';
