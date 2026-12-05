// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `icon`, by variant.
String iconCode(String? variant) {
  return switch (variant) {
    'chain' => _iconChainExample,
    'search' => _iconSearchExample,
    'favorite' => _iconFavoriteExample,
    _ => _iconDefaultExample,
  };
}

// icon/icon_chain_example.dart
const _iconChainExample = '''
class IconChainExample extends StatelessWidget {
  const IconChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(
      LucideIcons.house,
      iconStyle: CoreIconStyle(size: 28),
    ).withStyle(
      const CoreIconStyle(
        size: CoreIconSize.size32,
        color: CoreColor.token(CoreColors.primary),
      ),
    );
  }
}''';

// icon/icon_search_example.dart
const _iconSearchExample = '''
class IconSearchExample extends StatelessWidget {
  const IconSearchExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(LucideIcons.search, iconStyle: CoreIconStyle(size: 28));
  }
}''';

// icon/icon_favorite_example.dart
const _iconFavoriteExample = '''
class IconFavoriteExample extends StatelessWidget {
  const IconFavoriteExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons.heart,
      iconStyle: CoreIconStyle(
        size: 28,
        color: context.theme.colorScheme.tertiary,
      ),
    );
  }
}''';

// icon/icon_default_example.dart
const _iconDefaultExample = '''
class IconDefaultExample extends StatelessWidget {
  const IconDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(LucideIcons.house, iconStyle: CoreIconStyle(size: 28));
  }
}''';
