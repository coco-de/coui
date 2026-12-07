import 'dart:convert';

import 'package:coui_web/coui_web.dart';
import 'package:docs_core/shared/docs_language_listener.dart';
import 'package:docs_core/shared/docs_locale.dart';

import '../i18n/site_strings.dart';
import 'site_palette.dart';
import 'site_theme_dom.dart';

/// The trigger shows one decorative controller swatch. The popover uses the
/// same component to handle selection, focus and keyboard activation.
@client
class SitePresetSwatches extends StatefulComponent {
  const SitePresetSwatches({this.compact = false, this.showName = false, super.key});

  final bool compact;
  final bool showName;

  @override
  State<SitePresetSwatches> createState() => _SitePresetSwatchesState();
}

class _SitePresetSwatchesState extends State<SitePresetSwatches> with DocsLanguageListener<SitePresetSwatches> {
  late Map<String, List<String>> colors;
  bool dark = false;
  String selected = 'coui-light';
  bool expandedOnce = false;
  void Function()? stop;

  @override
  void initState() {
    super.initState();
    readState();
    if (kIsWeb) stop = observeSitePreset(() => setState(readState));
  }

  void readState() {
    final catalog = readSiteAppearance('data-swatches');
    colors = catalog == null
        ? {...siteQuickSwatches, 'coui-light': sitePaletteSwatches['coui-light']!['swatches']! as List<String>}
        : (jsonDecode(catalog) as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as List).cast<String>()),
          );
    selected = readSiteAppearance('data-selected') ?? 'coui-light';
    expandedOnce = readSiteAppearance('data-picker-used') != null;
    dark = readDarkTheme();
  }

  @override
  void dispose() {
    stop?.call();
    super.dispose();
  }

  String label(String id) {
    final quick = siteStrings.quickThemes[id];
    if (quick != null) return quick;
    if (id.endsWith('-light') || id.endsWith('-dark')) {
      return id.split('-').map((v) => v == 'coui' ? 'CoUI' : '${v[0].toUpperCase()}${v.substring(1)}').join(' ');
    }
    return id.split('-').map((v) => v[0].toUpperCase() + v.substring(1)).join(' ');
  }

  CoreColor parseColor(String hex) => CoreColor(0xff000000 | int.parse(hex.substring(1), radix: 16));

  Component controller(Iterable<String> ids, String classes) {
    final names = {for (final id in ids) label(id): id};
    return ThemeController(
      classes: classes,
      selectedTheme: label(selected),
      onThemeChanged: (name) {
        if (!component.compact) selectSitePreset(names[name]!);
      },
      size: CoreThemeControllerSize.sm,
      themes: [
        for (final entry in names.entries)
          CoreThemeOption(
            name: entry.key,
            primaryColor: parseColor(colors[entry.value]![0]),
            secondaryColor: parseColor(colors[entry.value]![1]),
            accentColor: parseColor(colors[entry.value]![2]),
            neutralColor: parseColor(colors[entry.value]![3]),
          ),
      ],
    );
  }

  @override
  Component build(BuildContext context) {
    return CoUIWeb(
      theme: ThemeData.coui,
      locale: Locale(docsLanguageCode),
      child: component.compact
          ? Component.fragment([
              if (kIsWeb && !component.showName)
                Document.html(attributes: {kSiteThemeAttribute: dark ? 'dark' : 'light'}),
              controller([colors.containsKey(selected) ? selected : 'coui-light'], 'site-current-swatch'),
              if (component.showName) span(attributes: {'data-current-preset': ''}, [Component.text(label(selected))]),
            ])
          : div(classes: 'site-preset-groups', [
              controller(siteQuickSwatches.keys, 'site-quick-swatches'),
              if (expandedOnce)
                controller(colors.keys.where((id) => !siteQuickSwatches.containsKey(id)), 'site-all-swatches'),
            ]),
    );
  }
}
