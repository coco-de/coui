// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `app-bar`, by variant.
String appBarCode(String? variant) {
  return switch (variant) {
    'foldable' => _appBarFoldableExample,
    'glass' => _appBarFoldableExample,
    'centered' => _appBarCenteredExample,
    'chain' => _appBarChainExample,
    'compact' => _appBarCompactExample,
    'dense' => _appBarDenseExample,
    'medium' => _appBarMediumExample,
    'prominent' => _appBarProminentExample,
    'text' => _appBarTextExample,
    _ => _appBarDefaultExample,
  };
}

// app_bar/app_bar_foldable_example.dart
const _appBarFoldableExample = '''
class AppBarFoldableExample extends StatelessComponent {
  const AppBarFoldableExample({this.controlRail = true, super.key});
  final bool controlRail;

  @override
  Component build(BuildContext context) => div(styles: const Styles(raw: {'height': '384px'}), [
    Scaffold(
      adaptiveAppBarActions: true,
      // A device preview supplies physical safe-area geometry. Apps omit it.
      appBarControlInsets: controlRail ? const CoreEdgeInsets.only(right: 84, bottom: 34) : CoreEdgeInsets.zero,
      scaffoldStyle: const CoreScaffoldStyle(headerBorderWidth: 0),
      headers: [
        AppBar(
          centerTitle: true,
          showDivider: false,
          appBarStyle: const CoreAppBarStyle(surfaceStyle: .liquidGlass),
          title: const Text('보관함'),
          leading: [
            Button(
              variant: .ghost,
              shape: .square,
              attributes: const {'aria-label': '이전'},
              onPressed: () {},
              child: const Icon(LucideIcons.chevronLeft),
            ),
          ],
          trailing: [
            Button(
              variant: .ghost,
              shape: .square,
              attributes: const {'aria-label': '공유'},
              onPressed: () {},
              child: const Icon(LucideIcons.share),
            ),
            BarAction(
              axisBehavior: .horizontalOnly,
              child: Button(variant: .ghost, onPressed: () {}, child: const Text('편집')),
            ),
          ],
        ),
      ],
      child: const Text('본문 · 아이콘은 우측 레일'),
    ),
  ]);
}''';

// app_bar/app_bar_centered_example.dart
const _appBarCenteredExample = '''
class AppBarCenteredExample extends StatelessComponent {
  const AppBarCenteredExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      leading: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.arrowLeft),
        ),
      ],
      title: const Text('주문 상세'),
      trailing: [
        Button(
          variant: CoreButtonVariant.ghost,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Text('공유'),
        ),
        Button(
          variant: CoreButtonVariant.ghost,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Text('편집'),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_chain_example.dart
const _appBarChainExample = '''
class AppBarChainExample extends StatelessComponent {
  const AppBarChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
          leading: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.arrowLeft),
            ),
          ],
          title: const Text('대시보드'),
          trailing: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.settings),
            ),
          ],
        )
        .withStyle(
          const CoreAppBarStyle(
            dividerColor: CoreColor.token(CoreColors.outline),
            dividerWidth: CoreStrokeWidth.stroke2,
          ),
        )
        .surfaceContainer;
  }
}''';

// app_bar/app_bar_compact_example.dart
const _appBarCompactExample = '''
class AppBarCompactExample extends StatelessComponent {
  const AppBarCompactExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      variant: CoreAppBarVariant.compact,
      leading: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.arrowLeft),
        ),
      ],
      title: const Text('알림'),
      trailing: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.check),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_dense_example.dart
const _appBarDenseExample = '''
class AppBarDenseExample extends StatelessComponent {
  const AppBarDenseExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      variant: CoreAppBarVariant.dense,
      leading: [
        Button(
          variant: CoreButtonVariant.plain,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Icon(LucideIcons.panelLeft),
        ),
      ],
      title: const Text('워크스페이스'),
      trailing: [
        Button(
          variant: CoreButtonVariant.plain,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Icon(LucideIcons.search),
        ),
        Button(
          variant: CoreButtonVariant.plain,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Icon(LucideIcons.settings),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_medium_example.dart
const _appBarMediumExample = '''
class AppBarMediumExample extends StatelessComponent {
  const AppBarMediumExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      variant: CoreAppBarVariant.medium,
      leading: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.arrowLeft),
        ),
      ],
      title: const Text('받은편지함'),
      trailing: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.ellipsisVertical),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_prominent_example.dart
const _appBarProminentExample = '''
class AppBarProminentExample extends StatelessComponent {
  const AppBarProminentExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      variant: CoreAppBarVariant.prominent,
      title: const Text('지도'),
      trailing: [
        Button(
          variant: CoreButtonVariant.ghost,
          buttonStyle: const CoreButtonStyle(
            foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant),
          ),
          onPressed: () {},
          child: const Text('목록으로'),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_text_example.dart
const _appBarTextExample = '''
class AppBarTextExample extends StatelessComponent {
  const AppBarTextExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      leading: [
        Button(
          variant: CoreButtonVariant.ghost,
          onPressed: () {},
          child: const Text('뒤로'),
        ),
      ],
      trailing: [
        Button(
          variant: CoreButtonVariant.ghost,
          buttonStyle: const CoreButtonStyle(
            foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant),
          ),
          onPressed: () {},
          child: const Text('목록으로'),
        ),
      ],
    );
  }
}''';

// app_bar/app_bar_default_example.dart
const _appBarDefaultExample = '''
class AppBarDefaultExample extends StatelessComponent {
  const AppBarDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
      leading: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.arrowLeft),
        ),
      ],
      title: const Text('대시보드'),
      trailing: [
        Button(
          variant: CoreButtonVariant.plain,
          onPressed: () {},
          child: const Icon(LucideIcons.settings),
        ),
      ],
    );
  }
}''';
