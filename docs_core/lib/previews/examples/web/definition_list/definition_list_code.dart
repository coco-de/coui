// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `definition-list`, by variant.
String definitionListCode(String? variant) {
  return switch (variant) {
    'chain' => _definitionListChainExample,
    'columns' => _definitionListColumnsExample,
    'inline' => _definitionListInlineExample,
    _ => _definitionListDefaultExample,
  };
}

// definition_list/definition_list_chain_example.dart
const _definitionListChainExample = '''
class DefinitionListChainExample extends StatelessComponent {
  const DefinitionListChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DefinitionList(
      items: [
        CoreDefinitionEntry(term: '상호', description: '주식회사 코코드'),
        CoreDefinitionEntry(term: '대표', description: '한동우'),
        CoreDefinitionEntry(term: '사업자등록번호', description: '000-00-00000'),
      ],
      layout: CoreDefinitionLayout.columns,
      numeric: true,
    ).withStyle(
      const CoreDefinitionListStyle(
        entrySpacing: CoreSpace.space24,
        pairSpacing: CoreSpace.space16,
        termTextStyle: CoreTextStyle.token(
          CoreTextStyles.labelMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        descriptionTextStyle: CoreTextStyle.token(
          CoreTextStyles.bodyLarge,
          color: CoreColor.token(CoreColors.onSurface),
        ),
      ),
    );
  }
}''';

// definition_list/definition_list_columns_example.dart
const _definitionListColumnsExample = '''
class DefinitionListColumnsExample extends StatelessComponent {
  const DefinitionListColumnsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DefinitionList(
      items: [
        CoreDefinitionEntry(term: '상호', description: '주식회사 코코드'),
        CoreDefinitionEntry(term: '대표', description: '한동우'),
        CoreDefinitionEntry(term: '사업자등록번호', description: '000-00-00000'),
      ],
      layout: CoreDefinitionLayout.columns,
      numeric: true,
    );
  }
}''';

// definition_list/definition_list_inline_example.dart
const _definitionListInlineExample = '''
class DefinitionListInlineExample extends StatelessComponent {
  const DefinitionListInlineExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DefinitionList(
      items: [
        CoreDefinitionEntry(term: '상호', description: '주식회사 코코드'),
        CoreDefinitionEntry(term: '대표', description: '한동우'),
        CoreDefinitionEntry(term: '사업자등록번호', description: '000-00-00000'),
      ],
      layout: CoreDefinitionLayout.inline,
    );
  }
}''';

// definition_list/definition_list_default_example.dart
const _definitionListDefaultExample = '''
class DefinitionListDefaultExample extends StatelessComponent {
  const DefinitionListDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DefinitionList(
      items: [
        CoreDefinitionEntry(term: '상호', description: '주식회사 코코드'),
        CoreDefinitionEntry(term: '대표', description: '한동우'),
        CoreDefinitionEntry(term: '사업자등록번호', description: '000-00-00000'),
      ],
    );
  }
}''';
