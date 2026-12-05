// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `gap`, by variant.
String gapCode(String? variant) {
  return switch (variant) {
    'chain' => _gapChainExample,
    'max' => _gapMaxExample,
    'sliver' => _gapSliverExample,
    _ => _gapDefaultExample,
  };
}

// gap/gap_chain_example.dart
const _gapChainExample = '''
class GapChainExample extends StatelessComponent {
  const GapChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        const Gap.space16().withStyle(
          const CoreGapStyle(
            size: CoreSpace.space64,
            crossAxisExtent: CoreSpace.space24,
            color: CoreColor.token(CoreColors.primary),
          ),
        ),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'inline-flex flex-row items-center',
    );
  }
}''';

// gap/gap_max_example.dart
const _gapMaxExample = '''
class GapMaxExample extends StatelessComponent {
  const GapMaxExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        MaxGap.space64(),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'flex flex-row items-center w-full',
    );
  }
}''';

// gap/gap_sliver_example.dart
const _gapSliverExample = r'''
class GapSliverExample extends StatelessComponent {
  const GapSliverExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    final textClass = 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    return div(
      [
        div([Text('위 항목')], classes: textClass),
        SliverGap.space24(),
        div([Text('가운데 항목')], classes: textClass),
        SliverGap.space24(),
        div([Text('아래 항목')], classes: textClass),
      ],
      // `w-full` mirrors Flutter's `CustomScrollView`, which always
      // stretches to the cross-axis extent — without it the column
      // shrinks to fit and the preview centres it while Flutter's list
      // sits at the left edge.
      classes: 'flex flex-col items-start w-full',
      styles: Styles(raw: {'height': '${160 / 16}rem'}),
    );
  }
}''';

// gap/gap_default_example.dart
const _gapDefaultExample = '''
class GapDefaultExample extends StatelessComponent {
  const GapDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('A'),
        ),
        Gap.space16(),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('B'),
        ),
      ],
      classes: 'inline-flex flex-row items-center',
    );
  }
}''';
