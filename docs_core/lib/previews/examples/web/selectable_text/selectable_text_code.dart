// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `selectable-text`, by variant.
String selectableTextCode(String? variant) {
  return switch (variant) {
    'chain' => _selectableTextChainExample,
    'styled' => _selectableTextStyledExample,
    _ => _selectableTextDefaultExample,
  };
}

// selectable_text/selectable_text_chain_example.dart
const _selectableTextChainExample = '''
class SelectableTextChainExample extends StatelessComponent {
  const SelectableTextChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const SelectableText(
      '이 글자는 선택해서 복사할 수 있어요.',
    ).withStyle(
      const CoreSelectableTextStyle(
        textStyle: CoreTextStyle.token(
          CoreTextStyles.bodyLarge,
          color: CoreColor.token(CoreColors.primary),
        ),
        cursorColor: CoreColor.token(CoreColors.primary),
        cursorWidth: CoreStrokeWidth.stroke3,
        cursorRadius: CoreBorderRadius.all(CoreRadius.radius4),
        selectionColor: CoreColor.token(
          CoreColors.primary,
          opacity: CoreOpacity.opacity25,
        ),
      ),
    );
  }
}''';

// selectable_text/selectable_text_styled_example.dart
const _selectableTextStyledExample = '''
class SelectableTextStyledExample extends StatelessComponent {
  const SelectableTextStyledExample({super.key});

  @override
  Component build(BuildContext context) {
    return const SelectableText(
      '스타일을 바꾼 선택 가능한 글자예요.',
      selectableTextStyle: CoreSelectableTextStyle(
        textStyle: CoreTextStyle(
          fontSize: CoreFontSize.s18,
          fontWeight: CoreFontWeight.semiBold,
        ),
      ),
    );
  }
}''';

// selectable_text/selectable_text_default_example.dart
const _selectableTextDefaultExample = '''
class SelectableTextDefaultExample extends StatelessComponent {
  const SelectableTextDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const SelectableText('이 글자는 선택해서 복사할 수 있어요.');
  }
}''';
