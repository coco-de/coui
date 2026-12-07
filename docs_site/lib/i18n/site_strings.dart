import 'package:docs_core/shared/docs_locale.dart';
import 'translations.g.dart';

/// Client islands hydrate independently of the page's server-side context.
Translations get siteStrings => (docsLanguageCode == 'en' ? DocsLocale.en : DocsLocale.ko).translations;
