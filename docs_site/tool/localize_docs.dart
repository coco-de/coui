import 'dart:convert';
import 'dart:io';

import 'package:docs_site/i18n/translations.g.dart';
import 'package:html/dom.dart';

import 'i18n/messages.dart';

/// Only the neutral URLs negotiate. A shared /en/ or /ko/ link always opens
/// in that language, even when storage is unavailable or prefers the other.
const _negotiate = '''
(function () {
  var preferred;
  try { preferred = localStorage.getItem('coui-docs:language'); } catch (_) {}
  if (preferred !== 'ko' && preferred !== 'en') {
    preferred = (navigator.languages || [navigator.language])
      .map(function (value) { return value.toLowerCase().split('-')[0]; })
      .find(function (value) { return value === 'ko' || value === 'en'; }) || 'ko';
  }
  location.replace('/' + preferred + location.pathname + location.search + location.hash);
})();
''';

String routeOf(File file, Directory build) =>
    file.path.substring(build.path.length).replaceFirst(RegExp(r'index\.html$'), '');

String normalize(String path) => path.endsWith('/') ? path : '$path/';

void main() {
  final build = Directory('build/jaspr');
  final pages = pageFiles(build).toList();
  if (pages.isEmpty) throw StateError('Run jaspr build in docs_site first.');
  final routes = {for (final page in pages) routeOf(page, build)};
  // Slang loads the document catalog once in the publisher process. The
  // browser downloads static HTML, never a site-wide translation bundle.
  final english = AppLocaleUtils.buildWithOverridesFromMapSync(
    locale: DocsLocale.en,
    isFlatMap: false,
    map: jsonDecode(File('i18n/docs_en.i18n.json').readAsStringSync()) as Map,
  );
  final messages = english.messages;
  final missing = <String>{};
  final ui = DocsLocale.ko.translations;
  final uiCopy = {
    ui.language: english.language,
    ui.appearance: english.appearance,
    ui.themePresets: english.themePresets,
    for (final key in ui.previewGallery.keys) ui.previewGallery[key]!: english.previewGallery[key]!,
    for (final name in ui.quickThemes.keys) ui.quickThemes[name]!: english.quickThemes[name]!,
    ui.surfaceStyle: english.surfaceStyle,
    for (final key in ui.palettes.keys) ui.palettes[key]!: english.palettes[key]!,
    ui.repository: english.repository,
    '${ui.repository} · ${ui.stars}': '${english.repository} · ${english.stars}',
    ui.search: english.search,
    ui.darkMode: english.darkMode,
    ui.contrast: english.contrast,
    ui.reduceMotion: english.reduceMotion,
    ui.previewNote: english.previewNote,
    ui.systemNote: english.systemNote,
    ui.lightTheme: english.lightTheme,
    ui.darkTheme: english.darkTheme,
    ui.variants: english.variants,
    ui.styleCombination: english.styleCombination,
    ui.viewCode: english.viewCode,
    ui.codePlatform: english.codePlatform,
  };

  for (final page in pages) {
    final route = routeOf(page, build);
    final source = readPage(page);
    final states = <String, Map<String, Object?>>{};
    final localized = <String, Document>{};
    var nextId = 0;
    visitMessages(
      source.documentElement!,
      (value) => value,
      mark: (element) => element.attributes.putIfAbsent('data-lang-node', () => '${nextId++}'),
    );
    for (final locale in DocsLocale.values) {
      final lang = locale.languageCode;
      final doc = source.clone(true);
      doc.documentElement!.attributes['lang'] = lang;
      if (locale == DocsLocale.en) {
        doc.querySelector('#docs-shell-messages')?.text = jsonEncode(english.shell).replaceAll('<', r'\u003c');
        visitMessages(doc.documentElement!, (text) {
          final value = uiCopy[text] ?? messages[messageId(text)];
          if (value != null) return value;
          missing.add(text);
          return text;
        });
      }
      for (final link in doc.querySelectorAll('a[href], iframe[src]')) {
        if (link.attributes['data-docs-language'] case final choice?) {
          if (choice == lang) {
            link.attributes['aria-current'] = 'true';
          } else {
            link.attributes.remove('aria-current');
          }
          continue;
        }
        final attr = link.localName == 'a' ? 'href' : 'src';
        final href = link.attributes[attr]!;
        final uri = Uri.tryParse(href);
        if (uri == null || uri.hasAuthority || uri.hasScheme || !href.startsWith('/')) continue;
        if (routes.contains(normalize(uri.path))) link.attributes[attr] = '/$lang$href';
      }
      final refresh = doc.head!.querySelector('meta[http-equiv="refresh"]');
      final destination = refresh?.attributes['content']?.split('0;url=').last;
      final redirected = destination != null && routes.contains(normalize(destination));
      if (redirected) {
        final href = '/$lang$destination';
        refresh!.attributes['content'] = '0;url=$href';
        for (final script in doc.head!.querySelectorAll('script')) {
          if (script.text == "location.replace('$destination')") {
            script.text = "location.replace('$href' + location.search + location.hash)";
          }
        }
      }
      setAlternates(doc, redirected ? normalize(destination) : route, lang);
      states[lang] = {
        'nodes': {
          for (final el in doc.querySelectorAll('[data-lang-node]'))
            el.attributes['data-lang-node']!: _languageNode(el),
        },
        'shell': locale.translations.shell,
      };
      localized[lang] = doc;
    }
    final hasPicker = source.querySelector('.site-language') != null;
    final catalog = hasPicker ? jsonEncode(states) : '';
    final catalogPath = '${route}languages.${messageId(catalog)}.json';
    if (hasPicker) File('${build.path}$catalogPath').writeAsStringSync(catalog);
    for (final entry in localized.entries) {
      entry.value.querySelector('.site-language')?.attributes['data-language-catalog'] = catalogPath;
      final target = File('${build.path}/${entry.key}${route}index.html');
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(entry.value.outerHtml);
    }
    setAlternates(source, route, 'ko');
    source.head!.nodes.insert(
      0,
      Element.tag('script')
        ..attributes['data-docs-negotiate'] = ''
        ..text = _negotiate,
    );
    page.writeAsStringSync(source.outerHtml);
  }
  if (missing.isNotEmpty) {
    stderr.writeln(
      'Missing ${missing.length} English messages. Run dart run tool/extract_messages.dart and translate the new keys.',
    );
    for (final text in missing.take(8)) {
      stderr.writeln(text);
    }
    exitCode = 1;
  }
  print('Rendered ${pages.length} pages in Korean and English.');
}

void setAlternates(Document doc, String route, String lang) {
  final head = doc.head!;
  for (final old in head.querySelectorAll('link[rel="canonical"], link[hreflang], script[data-docs-negotiate]')) {
    old.remove();
  }
  const origin = 'https://coui.cocode.im';
  final url = '$origin/$lang$route';
  head.append(Element.tag('link')..attributes.addAll({'rel': 'canonical', 'href': url}));
  head.querySelector('meta[property="og:url"]')?.attributes['content'] = url;
  head.querySelector('meta[property="og:locale"]')?.attributes['content'] = lang == 'ko' ? 'ko_KR' : 'en_US';
  for (final code in ['ko', 'en', 'x-default']) {
    head.append(
      Element.tag('link')
        ..attributes.addAll({
          'rel': 'alternate',
          'hreflang': code,
          'href': code == 'x-default' ? '$origin$route' : '$origin/$code$route',
        }),
    );
  }
}

/// Describe only translated DOM fields. The reader keeps the original DOM
/// nodes for inline links and code, including their listeners and state.
Map<String, Object> _languageNode(Element el) {
  final inline = el.attributes.containsKey('data-lang-inline');
  final attributes = {
    for (final key in [...attributesToTranslate, if (el.localName == 'meta') 'content'])
      if (el.attributes.containsKey(key)) key: el.attributes[key]!,
  };
  final parts = [
    for (final node in el.nodes)
      if (node is Text && (inline || node.data.trim().isNotEmpty))
        node.data
      else if (inline && node is Element)
        int.parse(node.attributes['data-lang-slot']!),
  ];
  return {
    if (attributes.isNotEmpty) 'attributes': attributes,
    if (parts.isNotEmpty) 'parts': parts,
  };
}
