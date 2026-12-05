// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `hidden`, by variant.
String hiddenCode(String? variant) => _hiddenDefaultExample;

// hidden/hidden_default_example.dart
const _hiddenDefaultExample = r'''
class HiddenDefaultExample extends StatefulComponent {
  const HiddenDefaultExample({super.key});

  @override
  State<HiddenDefaultExample> createState() => _HiddenDefaultExampleState();
}

class _HiddenDefaultExampleState extends State<HiddenDefaultExample> {
  bool _hidden = false;

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return div(
      [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () => setState(() => _hidden = !_hidden),
          child: Text(_hidden ? '보기' : '숨기기'),
        ),
        Gap.space12(),
        Hidden(
          hidden: _hidden,
          child: div(
            [
              div(
                [Text('켜고 끌 수 있는 내용')],
                classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}',
              ),
            ],
            classes: 'bg-${cs.surfaceContainer} rounded-${CoreRadius.scale.radius16} p-${CoreSpace.scale.space16}',
          ),
        ),
      ],
      classes: 'inline-flex flex-col items-start',
    );
  }
}''';
