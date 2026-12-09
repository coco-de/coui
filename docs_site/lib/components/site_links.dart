import 'dart:io';

import 'package:coui_web/coui_web.dart' hide Document, Style, css;
import '../i18n/translations.g.dart';

/// The static site renders Korean first. The publishing step renders the
/// localized URLs and labels for the same document from the Slang catalogs.
Component siteLanguagePicker(String path) {
  final labels = DocsLocale.ko.translations;
  return details(classes: 'site-language version-switcher', [
    summary(
      attributes: {'aria-label': labels.language, 'title': labels.language},
      [
        const Icon(LucideIcons.globe, attributes: {'aria-hidden': 'true'}),
        const Icon(
          LucideIcons.chevronDown,
          classes: 'site-tool-chevron',
          iconStyle: CoreIconStyle(size: CoreIconSize.size16),
          attributes: {'aria-hidden': 'true'},
        ),
      ],
    ),
    div(
      attributes: {'role': 'group', 'aria-label': labels.language},
      [
        for (final locale in DocsLocale.values)
          a(
            href: '/${locale.languageCode}$path',
            classes: 'version-switcher-item',
            attributes: {
              'data-docs-language': locale.languageCode,
              'lang': locale.languageCode,
              'hreflang': locale.languageCode,
              'translate': 'no',
              if (locale == DocsLocale.ko) 'aria-current': 'true',
            },
            [Component.text(locale == DocsLocale.ko ? '한국어' : 'English')],
          ),
      ],
    ),
  ]);
}

Component siteRepositoryLink() {
  final labels = DocsLocale.ko.translations;
  final stars = int.tryParse(Platform.environment['DOCS_REPOSITORY_STARS'] ?? '');
  return a(
    href: 'https://github.com/coco-de/coui',
    classes: 'site-repository',
    attributes: {'title': labels.repository},
    [
      const Icon(BootstrapIcons.github, attributes: {'aria-hidden': 'true'}),
      span(classes: 'site-sr-only', [Component.text('${labels.repository} · ${labels.stars}')]),
      span(attributes: const {'data-repository-stars': ''}, [Component.text(stars?.toString() ?? 'GitHub')]),
    ],
  );
}
