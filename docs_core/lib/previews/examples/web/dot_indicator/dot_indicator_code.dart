// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `dot-indicator`, by variant.
String dotIndicatorCode(String? variant) {
  return switch (variant) {
    'vertical' => _dotIndicatorVerticalExample,
    'passive' => _dotIndicatorPassiveExample,
    'chain' => _dotIndicatorChainExample,
    _ => _dotIndicatorDefaultExample,
  };
}

// dot_indicator/dot_indicator_vertical_example.dart
const _dotIndicatorVerticalExample = '''
class DotIndicatorVerticalExample extends StatefulComponent {
  const DotIndicatorVerticalExample({super.key});

  @override
  State<DotIndicatorVerticalExample> createState() => _DotIndicatorVerticalExampleState();
}

class _DotIndicatorVerticalExampleState extends State<DotIndicatorVerticalExample> {
  int _index = 2;

  @override
  Component build(BuildContext context) {
    return DotIndicator(
      index: _index,
      length: 3,
      direction: CoreAxis.vertical,
      onChanged: (v) => setState(() => _index = v),
    );
  }
}''';

// dot_indicator/dot_indicator_passive_example.dart
const _dotIndicatorPassiveExample = '''
class DotIndicatorPassiveExample extends StatelessComponent {
  const DotIndicatorPassiveExample({super.key});

  @override
  Component build(BuildContext context) => DotIndicator(index: 1, length: 3);
}''';

// dot_indicator/dot_indicator_chain_example.dart
const _dotIndicatorChainExample = '''
class DotIndicatorChainExample extends StatefulComponent {
  const DotIndicatorChainExample({super.key});

  @override
  State<DotIndicatorChainExample> createState() => _DotIndicatorChainExampleState();
}

class _DotIndicatorChainExampleState extends State<DotIndicatorChainExample> {
  int _index = 2;

  @override
  Component build(BuildContext context) {
    return DotIndicator(
          index: _index,
          length: 5,
          onChanged: (v) => setState(() => _index = v),
        )
        .withStyle(
          const CoreDotIndicatorStyle(
            activeColor: CoreColor.token(CoreColors.tertiary),
            dotSize: CoreSpace.space16,
            spacing: CoreSpace.space12,
          ),
        )
        .radius16;
  }
}''';

// dot_indicator/dot_indicator_default_example.dart
const _dotIndicatorDefaultExample = '''
class DotIndicatorDefaultExample extends StatefulComponent {
  const DotIndicatorDefaultExample({super.key});

  @override
  State<DotIndicatorDefaultExample> createState() => _DotIndicatorDefaultExampleState();
}

class _DotIndicatorDefaultExampleState extends State<DotIndicatorDefaultExample> {
  int _index = 2;

  @override
  Component build(BuildContext context) {
    return DotIndicator(
      index: _index,
      length: 5,
      onChanged: (v) => setState(() => _index = v),
    );
  }
}''';
