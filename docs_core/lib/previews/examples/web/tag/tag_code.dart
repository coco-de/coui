// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `tag`, by variant.
String tagCode(String? variant) {
  return switch (variant) {
    'colors' => _tagColorsExample,
    'bold' => _tagBoldExample,
    'sizes' => _tagSizesExample,
    'chain' => _tagChainExample,
    _ => _tagDefaultExample,
  };
}

// tag/tag_colors_example.dart
const _tagColorsExample = r'''
class TagColorsExample extends StatelessComponent {
  const TagColorsExample({super.key});

  @override
  Component build(BuildContext context) {
    // One category hue per tag — the same subtle label in each.
    return div([
      Tag(color: CoreCategoryColor.red, child: Text('빨강')),
      Tag(color: CoreCategoryColor.orange, child: Text('주황')),
      Tag(color: CoreCategoryColor.yellow, child: Text('노랑')),
      Tag(color: CoreCategoryColor.green, child: Text('초록')),
      Tag(color: CoreCategoryColor.blue, child: Text('파랑')),
      Tag(color: CoreCategoryColor.purple, child: Text('보라')),
      Tag(color: CoreCategoryColor.pink, child: Text('분홍')),
      Tag(color: CoreCategoryColor.brown, child: Text('갈색')),
      Tag(child: Text('회색')),
    ], classes: 'flex flex-wrap items-center gap-${CoreSpace.scale.space8}');
  }
}''';

// tag/tag_bold_example.dart
const _tagBoldExample = r'''
class TagBoldExample extends StatelessComponent {
  const TagBoldExample({super.key});

  @override
  Component build(BuildContext context) {
    // The bold emphasis — the hue's solid fill, no line, the label at 600.
    return div([
      Tag(
        color: CoreCategoryColor.red,
        emphasis: CoreTagEmphasis.bold,
        child: Text('빨강'),
      ),
      Tag(
        color: CoreCategoryColor.orange,
        emphasis: CoreTagEmphasis.bold,
        child: Text('주황'),
      ),
      Tag(
        color: CoreCategoryColor.yellow,
        emphasis: CoreTagEmphasis.bold,
        child: Text('노랑'),
      ),
      Tag(
        color: CoreCategoryColor.green,
        emphasis: CoreTagEmphasis.bold,
        child: Text('초록'),
      ),
      Tag(
        color: CoreCategoryColor.blue,
        emphasis: CoreTagEmphasis.bold,
        child: Text('파랑'),
      ),
      Tag(
        color: CoreCategoryColor.purple,
        emphasis: CoreTagEmphasis.bold,
        child: Text('보라'),
      ),
      Tag(
        color: CoreCategoryColor.pink,
        emphasis: CoreTagEmphasis.bold,
        child: Text('분홍'),
      ),
      Tag(
        color: CoreCategoryColor.brown,
        emphasis: CoreTagEmphasis.bold,
        child: Text('갈색'),
      ),
      Tag(emphasis: CoreTagEmphasis.bold, child: Text('회색')),
    ], classes: 'flex flex-wrap items-center gap-${CoreSpace.scale.space8}');
  }
}''';

// tag/tag_sizes_example.dart
const _tagSizesExample = r'''
class TagSizesExample extends StatelessComponent {
  const TagSizesExample({super.key});

  @override
  Component build(BuildContext context) {
    // The two steps — md (24) and sm (20), at each emphasis.
    return div([
      Tag(color: CoreCategoryColor.blue, child: Text('중간')),
      Tag(
        color: CoreCategoryColor.blue,
        size: CoreTagSize.sm,
        child: Text('작음'),
      ),
      Tag(
        color: CoreCategoryColor.blue,
        emphasis: CoreTagEmphasis.bold,
        child: Text('중간'),
      ),
      Tag(
        color: CoreCategoryColor.blue,
        emphasis: CoreTagEmphasis.bold,
        size: CoreTagSize.sm,
        child: Text('작음'),
      ),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space8}');
  }
}''';

// tag/tag_chain_example.dart
const _tagChainExample = '''
class TagChainExample extends StatelessComponent {
  const TagChainExample({super.key});

  @override
  Component build(BuildContext context) {
    // withStyle full-control — a tweak laid over the hue's colours.
    return Tag(
      color: CoreCategoryColor.purple,
      child: Text('둥근 모양'),
    ).withStyle(
      const CoreTagStyle(
        borderRadius: CoreBorderRadius.all(CoreRadius.radius9999),
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space12),
      ),
    );
  }
}''';

// tag/tag_default_example.dart
const _tagDefaultExample = '''
class TagDefaultExample extends StatelessComponent {
  const TagDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    // Every default — gray, subtle, md.
    return Tag(child: Text('디자인'));
  }
}''';
