// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `link`, by variant.
String linkCode(String? variant) {
  return switch (variant) {
    'chain' => _linkChainExample,
    'external' => _linkExternalExample,
    'icons' => _linkIconsExample,
    'muted' => _linkMutedExample,
    'underline' => _linkUnderlineExample,
    _ => _linkDefaultExample,
  };
}

// link/link_chain_example.dart
const _linkChainExample = '''
class LinkChainExample extends StatelessComponent {
  const LinkChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      child: const Text('자세히 보기'),
    ).withStyle(
      const CoreLinkStyle(
        color: CoreColor.token(CoreColors.secondary),
        underlineColor: CoreColor.token(CoreColors.tertiary),
      ),
    );
  }
}''';

// link/link_external_example.dart
const _linkExternalExample = '''
class LinkExternalExample extends StatelessComponent {
  const LinkExternalExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: 'https://example.com',
      external: true,
      child: const Text('외부 링크'),
    );
  }
}''';

// link/link_icons_example.dart
const _linkIconsExample = '''
class LinkIconsExample extends StatelessComponent {
  const LinkIconsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Link(
      href: 'https://github.com/coco-de/coui',
      external: true,
      trailing: Icon(LucideIcons.externalLink),
      child: Text('GitHub에서 보기'),
    );
  }
}''';

// link/link_muted_example.dart
const _linkMutedExample = '''
class LinkMutedExample extends StatelessComponent {
  const LinkMutedExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      variant: CoreLinkVariant.muted,
      child: const Text('이용약관'),
    );
  }
}''';

// link/link_underline_example.dart
const _linkUnderlineExample = '''
class LinkUnderlineExample extends StatelessComponent {
  const LinkUnderlineExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      underline: true,
      child: const Text('항상 밑줄 표시'),
    );
  }
}''';

// link/link_default_example.dart
const _linkDefaultExample = '''
class LinkDefaultExample extends StatelessComponent {
  const LinkDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      child: const Text('자세히 보기'),
    );
  }
}''';
