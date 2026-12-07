///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsKo = Translations; // ignore: unused_element
class Translations with BaseTranslations<DocsLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [DocsLocale.build] is preferred.
	/// [AppLocaleUtils.buildWithOverrides] is recommended for overriding.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<DocsLocale, Translations>? meta})
		: $meta = meta ?? TranslationMetadata(
		    locale: DocsLocale.ko,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ko>.
	@override final TranslationMetadata<DocsLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<DocsLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// ko: '언어 선택'
	String get language => TranslationOverrides.string(_root.$meta, 'language', {}) ?? '언어 선택';

	/// ko: 'CoUI GitHub 저장소'
	String get repository => TranslationOverrides.string(_root.$meta, 'repository', {}) ?? 'CoUI GitHub 저장소';

	/// ko: 'GitHub 별 개수'
	String get stars => TranslationOverrides.string(_root.$meta, 'stars', {}) ?? 'GitHub 별 개수';

	/// ko: '컴포넌트, 토큰 검색'
	String get search => TranslationOverrides.string(_root.$meta, 'search', {}) ?? '컴포넌트, 토큰 검색';

	Map<String, String> get messages => TranslationOverrides.map(_root.$meta, 'messages') ?? {
		'example': '예시',
	};

	/// ko: '다크 모드'
	String get darkMode => TranslationOverrides.string(_root.$meta, 'darkMode', {}) ?? '다크 모드';

	/// ko: '고대비'
	String get contrast => TranslationOverrides.string(_root.$meta, 'contrast', {}) ?? '고대비';

	/// ko: '모션 줄이기'
	String get reduceMotion => TranslationOverrides.string(_root.$meta, 'reduceMotion', {}) ?? '모션 줄이기';

	/// ko: '고대비와 모션 줄이기는 이 페이지에서만 미리 봅니다. 앱에서는 OS 접근성 설정을 따릅니다.'
	String get previewNote => TranslationOverrides.string(_root.$meta, 'previewNote', {}) ?? '고대비와 모션 줄이기는 이 페이지에서만 미리 봅니다. 앱에서는 OS 접근성 설정을 따릅니다.';

	/// ko: 'OS 접근성 설정에서 켜져 있습니다.'
	String get systemNote => TranslationOverrides.string(_root.$meta, 'systemNote', {}) ?? 'OS 접근성 설정에서 켜져 있습니다.';

	/// ko: '밝은 테마로 전환'
	String get lightTheme => TranslationOverrides.string(_root.$meta, 'lightTheme', {}) ?? '밝은 테마로 전환';

	/// ko: '어두운 테마로 전환'
	String get darkTheme => TranslationOverrides.string(_root.$meta, 'darkTheme', {}) ?? '어두운 테마로 전환';

	/// ko: '예제 변형'
	String get variants => TranslationOverrides.string(_root.$meta, 'variants', {}) ?? '예제 변형';

	/// ko: '스타일 조합'
	String get styleCombination => TranslationOverrides.string(_root.$meta, 'styleCombination', {}) ?? '스타일 조합';

	/// ko: '코드 보기'
	String get viewCode => TranslationOverrides.string(_root.$meta, 'viewCode', {}) ?? '코드 보기';

	/// ko: '코드 플랫폼'
	String get codePlatform => TranslationOverrides.string(_root.$meta, 'codePlatform', {}) ?? '코드 플랫폼';

	Map<String, String> get shell => TranslationOverrides.map(_root.$meta, 'shell') ?? {
		'componentsCount': '#개 컴포넌트',
		'clipboardDenied': '복사하지 못했습니다. 브라우저 권한을 확인하거나 표시된 코드를 직접 복사해 주세요.',
		'themeCopied': '선택한 플랫폼의 설정 코드를 복사했습니다.',
		'themeLinkCopied': '현재 스타일과 밝기 조합의 링크를 복사했습니다.',
		'copied': '복사 완료',
		'copyFailed': '복사 실패',
	};

	/// ko: '테마 설정'
	String get appearance => TranslationOverrides.string(_root.$meta, 'appearance', {}) ?? '테마 설정';

	Map<String, String> get previewGallery => TranslationOverrides.map(_root.$meta, 'previewGallery') ?? {
		'visits': '문서 방문 수',
		'week': '최근 7일',
		'month': '최근 4주',
		'release': '릴리스 체크리스트',
		'review': '디자인 검토',
		'keyboard': '키보드 탐색 확인',
		'translate': '번역 확인',
		'publish': '릴리스 노트 발행',
		'users': '사용자',
		'revenue': '매출',
		'conversion': '전환율',
		'rating': '평점',
		'revenueTrend': '매출 추이',
		'revenueUnit': '월별 매출 (USD)',
		'halfYear': '6개월',
		'fullYear': '12개월',
		'thisYear': '올해',
		'lastYear': '작년',
		'monthlyData': '월별 데이터',
		'monthColumn': '월',
		'topPages': '인기 페이지',
		'monthlyViews': '이번 달 페이지 조회 수',
		'viewsUnit': '조회 수',
	};

	/// ko: '테마 프리셋'
	String get themePresets => TranslationOverrides.string(_root.$meta, 'themePresets', {}) ?? '테마 프리셋';

	/// ko: '서페이스 스타일'
	String get surfaceStyle => TranslationOverrides.string(_root.$meta, 'surfaceStyle', {}) ?? '서페이스 스타일';

	Map<String, String> get quickThemes => TranslationOverrides.map(_root.$meta, 'quickThemes') ?? {
		'ocean-breeze': '오션',
		'woodland': '숲',
		'golden-sunset': '선셋',
	};
	Map<String, String> get palettes => TranslationOverrides.map(_root.$meta, 'palettes') ?? {
		'neutral': '기본',
		'ocean': '오션',
		'forest': '포레스트',
		'violet': '바이올렛',
		'rose': '로즈',
	};
}

/// The flat map containing all translations for locale <ko>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'language' => TranslationOverrides.string(_root.$meta, 'language', {}) ?? '언어 선택',
			'repository' => TranslationOverrides.string(_root.$meta, 'repository', {}) ?? 'CoUI GitHub 저장소',
			'stars' => TranslationOverrides.string(_root.$meta, 'stars', {}) ?? 'GitHub 별 개수',
			'search' => TranslationOverrides.string(_root.$meta, 'search', {}) ?? '컴포넌트, 토큰 검색',
			'messages.example' => TranslationOverrides.string(_root.$meta, 'messages.example', {}) ?? '예시',
			'darkMode' => TranslationOverrides.string(_root.$meta, 'darkMode', {}) ?? '다크 모드',
			'contrast' => TranslationOverrides.string(_root.$meta, 'contrast', {}) ?? '고대비',
			'reduceMotion' => TranslationOverrides.string(_root.$meta, 'reduceMotion', {}) ?? '모션 줄이기',
			'previewNote' => TranslationOverrides.string(_root.$meta, 'previewNote', {}) ?? '고대비와 모션 줄이기는 이 페이지에서만 미리 봅니다. 앱에서는 OS 접근성 설정을 따릅니다.',
			'systemNote' => TranslationOverrides.string(_root.$meta, 'systemNote', {}) ?? 'OS 접근성 설정에서 켜져 있습니다.',
			'lightTheme' => TranslationOverrides.string(_root.$meta, 'lightTheme', {}) ?? '밝은 테마로 전환',
			'darkTheme' => TranslationOverrides.string(_root.$meta, 'darkTheme', {}) ?? '어두운 테마로 전환',
			'variants' => TranslationOverrides.string(_root.$meta, 'variants', {}) ?? '예제 변형',
			'styleCombination' => TranslationOverrides.string(_root.$meta, 'styleCombination', {}) ?? '스타일 조합',
			'viewCode' => TranslationOverrides.string(_root.$meta, 'viewCode', {}) ?? '코드 보기',
			'codePlatform' => TranslationOverrides.string(_root.$meta, 'codePlatform', {}) ?? '코드 플랫폼',
			'shell.componentsCount' => TranslationOverrides.string(_root.$meta, 'shell.componentsCount', {}) ?? '#개 컴포넌트',
			'shell.clipboardDenied' => TranslationOverrides.string(_root.$meta, 'shell.clipboardDenied', {}) ?? '복사하지 못했습니다. 브라우저 권한을 확인하거나 표시된 코드를 직접 복사해 주세요.',
			'shell.themeCopied' => TranslationOverrides.string(_root.$meta, 'shell.themeCopied', {}) ?? '선택한 플랫폼의 설정 코드를 복사했습니다.',
			'shell.themeLinkCopied' => TranslationOverrides.string(_root.$meta, 'shell.themeLinkCopied', {}) ?? '현재 스타일과 밝기 조합의 링크를 복사했습니다.',
			'shell.copied' => TranslationOverrides.string(_root.$meta, 'shell.copied', {}) ?? '복사 완료',
			'shell.copyFailed' => TranslationOverrides.string(_root.$meta, 'shell.copyFailed', {}) ?? '복사 실패',
			'appearance' => TranslationOverrides.string(_root.$meta, 'appearance', {}) ?? '테마 설정',
			'previewGallery.visits' => TranslationOverrides.string(_root.$meta, 'previewGallery.visits', {}) ?? '문서 방문 수',
			'previewGallery.week' => TranslationOverrides.string(_root.$meta, 'previewGallery.week', {}) ?? '최근 7일',
			'previewGallery.month' => TranslationOverrides.string(_root.$meta, 'previewGallery.month', {}) ?? '최근 4주',
			'previewGallery.release' => TranslationOverrides.string(_root.$meta, 'previewGallery.release', {}) ?? '릴리스 체크리스트',
			'previewGallery.review' => TranslationOverrides.string(_root.$meta, 'previewGallery.review', {}) ?? '디자인 검토',
			'previewGallery.keyboard' => TranslationOverrides.string(_root.$meta, 'previewGallery.keyboard', {}) ?? '키보드 탐색 확인',
			'previewGallery.translate' => TranslationOverrides.string(_root.$meta, 'previewGallery.translate', {}) ?? '번역 확인',
			'previewGallery.publish' => TranslationOverrides.string(_root.$meta, 'previewGallery.publish', {}) ?? '릴리스 노트 발행',
			'previewGallery.users' => TranslationOverrides.string(_root.$meta, 'previewGallery.users', {}) ?? '사용자',
			'previewGallery.revenue' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenue', {}) ?? '매출',
			'previewGallery.conversion' => TranslationOverrides.string(_root.$meta, 'previewGallery.conversion', {}) ?? '전환율',
			'previewGallery.rating' => TranslationOverrides.string(_root.$meta, 'previewGallery.rating', {}) ?? '평점',
			'previewGallery.revenueTrend' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenueTrend', {}) ?? '매출 추이',
			'previewGallery.revenueUnit' => TranslationOverrides.string(_root.$meta, 'previewGallery.revenueUnit', {}) ?? '월별 매출 (USD)',
			'previewGallery.halfYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.halfYear', {}) ?? '6개월',
			'previewGallery.fullYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.fullYear', {}) ?? '12개월',
			'previewGallery.thisYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.thisYear', {}) ?? '올해',
			'previewGallery.lastYear' => TranslationOverrides.string(_root.$meta, 'previewGallery.lastYear', {}) ?? '작년',
			'previewGallery.monthlyData' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthlyData', {}) ?? '월별 데이터',
			'previewGallery.monthColumn' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthColumn', {}) ?? '월',
			'previewGallery.topPages' => TranslationOverrides.string(_root.$meta, 'previewGallery.topPages', {}) ?? '인기 페이지',
			'previewGallery.monthlyViews' => TranslationOverrides.string(_root.$meta, 'previewGallery.monthlyViews', {}) ?? '이번 달 페이지 조회 수',
			'previewGallery.viewsUnit' => TranslationOverrides.string(_root.$meta, 'previewGallery.viewsUnit', {}) ?? '조회 수',
			'themePresets' => TranslationOverrides.string(_root.$meta, 'themePresets', {}) ?? '테마 프리셋',
			'surfaceStyle' => TranslationOverrides.string(_root.$meta, 'surfaceStyle', {}) ?? '서페이스 스타일',
			'quickThemes.ocean-breeze' => TranslationOverrides.string(_root.$meta, 'quickThemes.ocean-breeze', {}) ?? '오션',
			'quickThemes.woodland' => TranslationOverrides.string(_root.$meta, 'quickThemes.woodland', {}) ?? '숲',
			'quickThemes.golden-sunset' => TranslationOverrides.string(_root.$meta, 'quickThemes.golden-sunset', {}) ?? '선셋',
			'palettes.neutral' => TranslationOverrides.string(_root.$meta, 'palettes.neutral', {}) ?? '기본',
			'palettes.ocean' => TranslationOverrides.string(_root.$meta, 'palettes.ocean', {}) ?? '오션',
			'palettes.forest' => TranslationOverrides.string(_root.$meta, 'palettes.forest', {}) ?? '포레스트',
			'palettes.violet' => TranslationOverrides.string(_root.$meta, 'palettes.violet', {}) ?? '바이올렛',
			'palettes.rose' => TranslationOverrides.string(_root.$meta, 'palettes.rose', {}) ?? '로즈',
			_ => null,
		};
	}
}
