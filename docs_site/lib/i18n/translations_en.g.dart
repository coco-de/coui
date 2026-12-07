///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'package:slang/overrides.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsEn with BaseTranslations<DocsLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [DocsLocale.build] is preferred.
	/// [AppLocaleUtils.buildWithOverrides] is recommended for overriding.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<DocsLocale, Translations>? meta})
		: $meta = meta ?? TranslationMetadata(
		    locale: DocsLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<DocsLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsEn _root = this; // ignore: unused_field

	@override
	TranslationsEn $copyWith({TranslationMetadata<DocsLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override String get language => TranslationOverrides.string(_root.$meta, 'language', {}) ?? 'Choose language';
	@override String get repository => TranslationOverrides.string(_root.$meta, 'repository', {}) ?? 'CoUI GitHub repository';
	@override String get stars => TranslationOverrides.string(_root.$meta, 'stars', {}) ?? 'GitHub stars';
	@override String get search => TranslationOverrides.string(_root.$meta, 'search', {}) ?? 'Search components and tokens';
	@override Map<String, String> get messages => TranslationOverrides.map(_root.$meta, 'messages') ?? {
		'example': 'Example',
	};
	@override String get darkMode => TranslationOverrides.string(_root.$meta, 'darkMode', {}) ?? 'Dark mode';
	@override String get contrast => TranslationOverrides.string(_root.$meta, 'contrast', {}) ?? 'High contrast';
	@override String get reduceMotion => TranslationOverrides.string(_root.$meta, 'reduceMotion', {}) ?? 'Reduce motion';
	@override String get previewNote => TranslationOverrides.string(_root.$meta, 'previewNote', {}) ?? 'Preview high contrast and reduced motion on this page. Apps follow the accessibility settings of the operating system.';
	@override String get systemNote => TranslationOverrides.string(_root.$meta, 'systemNote', {}) ?? 'Enabled in system accessibility settings.';
	@override String get lightTheme => TranslationOverrides.string(_root.$meta, 'lightTheme', {}) ?? 'Switch to light theme';
	@override String get darkTheme => TranslationOverrides.string(_root.$meta, 'darkTheme', {}) ?? 'Switch to dark theme';
	@override String get variants => TranslationOverrides.string(_root.$meta, 'variants', {}) ?? 'Example variants';
	@override String get styleCombination => TranslationOverrides.string(_root.$meta, 'styleCombination', {}) ?? 'Style combinations';
	@override String get viewCode => TranslationOverrides.string(_root.$meta, 'viewCode', {}) ?? 'View code';
	@override String get codePlatform => TranslationOverrides.string(_root.$meta, 'codePlatform', {}) ?? 'Code platform';
	@override Map<String, String> get shell => TranslationOverrides.map(_root.$meta, 'shell') ?? {
		'componentsCount': '# components',
		'clipboardDenied': 'Could not copy. Check your browser permissions or copy the code manually.',
		'themeCopied': 'Copied the configuration for the selected platform.',
		'themeLinkCopied': 'Copied the link to this style and theme.',
		'copied': 'Copied',
		'copyFailed': 'Copy failed',
	};
	@override String get appearance => TranslationOverrides.string(_root.$meta, 'appearance', {}) ?? 'Appearance';
	@override Map<String, String> get previewGallery => TranslationOverrides.map(_root.$meta, 'previewGallery') ?? {
		'visits': 'Documentation visits',
		'week': 'Last 7 days',
		'month': 'Last 4 weeks',
		'release': 'Release checklist',
		'review': 'Review the design',
		'keyboard': 'Check keyboard navigation',
		'translate': 'Check translations',
		'publish': 'Publish release notes',
		'users': 'Users',
		'revenue': 'Revenue',
		'conversion': 'Conversion',
		'rating': 'Rating',
		'revenueTrend': 'Revenue trend',
		'revenueUnit': 'Monthly revenue in USD',
		'halfYear': '6 months',
		'fullYear': '12 months',
		'thisYear': 'This year',
		'lastYear': 'Last year',
		'monthlyData': 'Monthly data',
		'monthColumn': 'Month',
		'topPages': 'Top pages',
		'monthlyViews': 'Page views this month',
		'viewsUnit': 'views',
	};
	@override String get themePresets => TranslationOverrides.string(_root.$meta, 'themePresets', {}) ?? 'Theme presets';
	@override String get surfaceStyle => TranslationOverrides.string(_root.$meta, 'surfaceStyle', {}) ?? 'Surface style';
	@override Map<String, String> get quickThemes => TranslationOverrides.map(_root.$meta, 'quickThemes') ?? {
		'ocean-breeze': 'Ocean',
		'woodland': 'Forest',
		'golden-sunset': 'Sunset',
	};
	@override Map<String, String> get palettes => TranslationOverrides.map(_root.$meta, 'palettes') ?? {
		'neutral': 'Default',
		'ocean': 'Ocean',
		'forest': 'Forest',
		'violet': 'Violet',
		'rose': 'Rose',
	};
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'language' => TranslationOverrides.string(_root.$meta, 'language', {}) ?? 'Choose language',
			'repository' => TranslationOverrides.string(_root.$meta, 'repository', {}) ?? 'CoUI GitHub repository',
			'stars' => TranslationOverrides.string(_root.$meta, 'stars', {}) ?? 'GitHub stars',
			'search' => TranslationOverrides.string(_root.$meta, 'search', {}) ?? 'Search components and tokens',
			'messages.example' => TranslationOverrides.string(_root.$meta, 'messages.example', {}) ?? 'Example',
			'darkMode' => TranslationOverrides.string(_root.$meta, 'darkMode', {}) ?? 'Dark mode',
			'contrast' => TranslationOverrides.string(_root.$meta, 'contrast', {}) ?? 'High contrast',
			'reduceMotion' => TranslationOverrides.string(_root.$meta, 'reduceMotion', {}) ?? 'Reduce motion',
			'previewNote' => TranslationOverrides.string(_root.$meta, 'previewNote', {}) ?? 'Preview high contrast and reduced motion on this page. Apps follow the accessibility settings of the operating system.',
			'systemNote' => TranslationOverrides.string(_root.$meta, 'systemNote', {}) ?? 'Enabled in system accessibility settings.',
			'lightTheme' => TranslationOverrides.string(_root.$meta, 'lightTheme', {}) ?? 'Switch to light theme',
			'darkTheme' => TranslationOverrides.string(_root.$meta, 'darkTheme', {}) ?? 'Switch to dark theme',
			'variants' => TranslationOverrides.string(_root.$meta, 'variants', {}) ?? 'Example variants',
			'styleCombination' => TranslationOverrides.string(_root.$meta, 'styleCombination', {}) ?? 'Style combinations',
			'viewCode' => TranslationOverrides.string(_root.$meta, 'viewCode', {}) ?? 'View code',
			'codePlatform' => TranslationOverrides.string(_root.$meta, 'codePlatform', {}) ?? 'Code platform',
			'shell.componentsCount' => TranslationOverrides.string(_root.$meta, 'shell.componentsCount', {}) ?? '# components',
			'shell.clipboardDenied' => TranslationOverrides.string(_root.$meta, 'shell.clipboardDenied', {}) ?? 'Could not copy. Check your browser permissions or copy the code manually.',
			'shell.themeCopied' => TranslationOverrides.string(_root.$meta, 'shell.themeCopied', {}) ?? 'Copied the configuration for the selected platform.',
			'shell.themeLinkCopied' => TranslationOverrides.string(_root.$meta, 'shell.themeLinkCopied', {}) ?? 'Copied the link to this style and theme.',
			'shell.copied' => TranslationOverrides.string(_root.$meta, 'shell.copied', {}) ?? 'Copied',
			'shell.copyFailed' => TranslationOverrides.string(_root.$meta, 'shell.copyFailed', {}) ?? 'Copy failed',
			'appearance' => TranslationOverrides.string(_root.$meta, 'appearance', {}) ?? 'Appearance',
			'previewGallery.visits' => TranslationOverrides.string(_root.$meta, 'previewGallery.visits', {}) ?? 'Documentation visits',
			'previewGallery.week' => TranslationOverrides.string(_root.$meta, 'previewGallery.week', {}) ?? 'Last 7 days',
			'previewGallery.month' => TranslationOverrides.string(_root.$meta, 'previewGallery.month', {}) ?? 'Last 4 weeks',
			'previewGallery.release' => TranslationOverrides.string(_root.$meta, 'previewGallery.release', {}) ?? 'Release checklist',
			'previewGallery.review' => TranslationOverrides.string(_root.$meta, 'previewGallery.review', {}) ?? 'Review the design',
			'previewGallery.keyboard' => TranslationOverrides.string(_root.$meta, 'previewGallery.keyboard', {}) ?? 'Check keyboard navigation',
			'previewGallery.translate' => TranslationOverrides.string(_root.$meta, 'previewGallery.translate', {}) ?? 'Check translations',
			'previewGallery.publish' => TranslationOverrides.string(_root.$meta, 'previewGallery.publish', {}) ?? 'Publish release notes',
			'previewGallery.users' => TranslationOverrides.string(_root.$meta, 'previewGallery.users', {}) ?? 'Users',
			'previewGallery.revenue' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenue', {}) ?? 'Revenue',
			'previewGallery.conversion' => TranslationOverrides.string(_root.$meta, 'previewGallery.conversion', {}) ?? 'Conversion',
			'previewGallery.rating' => TranslationOverrides.string(_root.$meta, 'previewGallery.rating', {}) ?? 'Rating',
			'previewGallery.revenueTrend' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenueTrend', {}) ?? 'Revenue trend',
			'previewGallery.revenueUnit' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenueUnit', {}) ?? 'Monthly revenue in USD',
			'previewGallery.halfYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.halfYear', {}) ?? '6 months',
			'previewGallery.fullYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.fullYear', {}) ?? '12 months',
			'previewGallery.thisYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.thisYear', {}) ?? 'This year',
			'previewGallery.lastYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.lastYear', {}) ?? 'Last year',
			'previewGallery.monthlyData' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthlyData', {}) ?? 'Monthly data',
			'previewGallery.monthColumn' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthColumn', {}) ?? 'Month',
			'previewGallery.topPages' => TranslationOverrides.string(_root.$meta, 'previewGallery.topPages', {}) ?? 'Top pages',
			'previewGallery.monthlyViews' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthlyViews', {}) ?? 'Page views this month',
			'previewGallery.viewsUnit' => TranslationOverrides.string(_root.$meta, 'previewGallery.viewsUnit', {}) ?? 'views',
			'themePresets' => TranslationOverrides.string(_root.$meta, 'themePresets', {}) ?? 'Theme presets',
			'surfaceStyle' => TranslationOverrides.string(_root.$meta, 'surfaceStyle', {}) ?? 'Surface style',
			'quickThemes.ocean-breeze' => TranslationOverrides.string(_root.$meta, 'quickThemes.ocean-breeze', {}) ?? 'Ocean',
			'quickThemes.woodland' => TranslationOverrides.string(_root.$meta, 'quickThemes.woodland', {}) ?? 'Forest',
			'quickThemes.golden-sunset' => TranslationOverrides.string(_root.$meta, 'quickThemes.golden-sunset', {}) ?? 'Sunset',
			'palettes.neutral' => TranslationOverrides.string(_root.$meta, 'palettes.neutral', {}) ?? 'Default',
			'palettes.ocean' => TranslationOverrides.string(_root.$meta, 'palettes.ocean', {}) ?? 'Ocean',
			'palettes.forest' => TranslationOverrides.string(_root.$meta, 'palettes.forest', {}) ?? 'Forest',
			'palettes.violet' => TranslationOverrides.string(_root.$meta, 'palettes.violet', {}) ?? 'Violet',
			'palettes.rose' => TranslationOverrides.string(_root.$meta, 'palettes.rose', {}) ?? 'Rose',
			_ => null,
		};
	}
}
