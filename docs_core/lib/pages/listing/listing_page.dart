/// Listing 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `listing_web.dart` · `listing_flutter.dart` 가 그린다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/listing.md`.
const String slug = 'listing';

/// 미리보기의 행. 번호, 이름, 크기 순서다.
const List<(String, String, String)> listingDemoRows = [
  ('01', '회의록', '1.2MB'),
  ('02', '예산안', '480KB'),
];

/// 장면의 폭(logical px).
const double listingDemoWidth = 360;

/// 늘어나는 열을 고르는 방식.
enum ListingDemoGrow {
  /// 지정하지 않음. 두 번째 열이 늘어난다.
  auto,

  /// 첫 열에 `grow: true`.
  first,

  /// 세 번째 열에 `grow: true`.
  third,
}

/// 속성에서 늘어나는 열을 읽는다.
ListingDemoGrow listingDemoGrow(Map<String, String> props) =>
    previewEnum(ListingDemoGrow.values, props['grow'], ListingDemoGrow.auto);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'grow': 'auto'},
  controls: [
    DocsPlaygroundChoice(label: '늘어나는 열', prop: 'grow', options: ['auto', 'first', 'third'], segmented: true),
    DocsPlaygroundFlag(label: '구분선 끄기', on: {'itemBorder': 'false'}),
  ],
  code: _listingCode,
);

/// 크기 표. Listing 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _listingCode(Map<String, String> props, String? label) {
  final grow = listingDemoGrow(props);

  String column(int index, String value) {
    final grows = (grow == ListingDemoGrow.first && index == 0) || (grow == ListingDemoGrow.third && index == 2);

    return "        ListCol(${grows ? 'grow: true, ' : ''}child: Text('$value')),";
  }

  return [
    'Listing(',
    if (!previewFlag(props, 'itemBorder', fallback: true)) '  itemBorder: false,',
    '  children: [',
    for (final (number, name, size) in listingDemoRows) ...[
      '    ListRow(',
      '      children: [',
      column(0, number),
      column(1, name),
      column(2, size),
      '      ],',
      '    ),',
    ],
    '  ],',
    ')',
  ].join('\n');
}
