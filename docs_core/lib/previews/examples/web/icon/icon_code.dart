// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `icon`, by variant.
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
class IconChainExample extends StatelessComponent {
  const IconChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
class IconSearchExample extends StatelessComponent {
  const IconSearchExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Icon(LucideIcons.search, iconStyle: CoreIconStyle(size: 28));
  }
}''';

// icon/icon_favorite_example.dart
const _iconFavoriteExample = '''
class IconFavoriteExample extends StatelessComponent {
  const IconFavoriteExample({super.key});

  @override
  Component build(BuildContext context) {
    return Icon(
      LucideIcons.heart,
      iconStyle: const CoreIconStyle(
        size: 28,
        color: CoreColor.token(CoreColors.tertiary),
      ),
    );
  }
}''';

// icon/icon_default_example.dart
const _iconDefaultExample = '''
class IconDefaultExample extends StatelessComponent {
  const IconDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Icon(LucideIcons.house, iconStyle: CoreIconStyle(size: 28));
  }
}''';
