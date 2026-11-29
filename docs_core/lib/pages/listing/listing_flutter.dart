/// Listing 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="listing/...">` 가 읽는다. 같은 이름의 Web 파일(`listing_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'listing_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _listing;

const _boxedRow = CoreListingStyle(padding: CoreEdgeInsets.all(CoreSpace.space16));

/// 장면 이름(`listing/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  // 열의 폭이 보이도록 칸에 바탕을 칠한다.
  'listing/anatomy': () => _sized(
    Listing(
      children: [
        ListRow(
          children: [
            ListCol(child: _cell('01')),
            ListCol(grow: true, child: _cell('회의록')),
            ListCol(child: _cell('1.2MB')),
          ],
        ),
        ListRow(
          children: [
            ListCol(child: _cell('02')),
            ListCol(grow: true, child: _cell('예산안')),
            ListCol(child: _cell('480KB')),
          ],
        ),
      ],
    ),
  ),
  'listing/columns': () => _captionedStack([
    ('지정하지 않음: 두 번째 열이 늘어남', _oneRow()),
    ('첫 열에 grow: true', _oneRow(first: true)),
    ('두 번째 · 세 번째 열에 grow: true', _oneRow(second: true, third: true)),
  ]),
  // 안쪽 여백이 없는 테두리 상자 안에서는 좌우 여백을 행에 준다.
  'listing/row-padding': () => _sized(
    const Frame(
      borderColor: CoreColor.token(CoreColors.outlineVariant),
      borderRadius: CoreBorderRadius.all(CoreRadius.radius8),
      child: Listing(
        children: [
          ListRow(
            listingStyle: _boxedRow,
            children: [
              ListCol(child: Text('알림')),
              ListCol(child: Text('푸시')),
              ListCol(child: Text('켜짐')),
            ],
          ),
          ListRow(
            listingStyle: _boxedRow,
            children: [
              ListCol(child: Text('보안')),
              ListCol(child: Text('2단계 인증')),
              ListCol(child: Text('꺼짐')),
            ],
          ),
        ],
      ),
    ),
  ),
  'listing/related-basic': () => const SizedBox(
    width: 200,
    child: Basic(title: Text('알림'), subtitle: Text('푸시 · 이메일'), showTrailingIcon: false),
  ),
  'listing/related-accordion': () => const SizedBox(
    width: 200,
    child: Accordion(
      items: [AccordionItem(title: '자주 묻는 질문', content: Text('답변'))],
    ),
  ),
};

Widget _listing(Map<String, String> props, String? label) {
  final grow = page.listingDemoGrow(props);

  return _sized(
    Listing(
      itemBorder: previewFlag(props, 'itemBorder', fallback: true),
      children: [
        for (final (number, name, size) in page.listingDemoRows)
          ListRow(
            children: [
              ListCol(grow: grow == page.ListingDemoGrow.first, child: Text(number)),
              ListCol(child: Text(name)),
              ListCol(grow: grow == page.ListingDemoGrow.third, child: Text(size)),
            ],
          ),
      ],
    ),
  );
}

/// 열마다 바탕을 칠해 폭이 보이게 한 한 줄.
Widget _oneRow({bool first = false, bool second = false, bool third = false}) => ListRow(
  children: [
    ListCol(grow: first, child: _cell('01')),
    ListCol(grow: second, child: _cell('회의록')),
    ListCol(grow: third, child: _cell('1.2MB')),
  ],
);

Widget _cell(String text) => Builder(
  builder: (context) => ColoredBox(
    color: Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.surfaceContainerHighest)).toValue(),
    child: Padding(padding: const EdgeInsets.all(CoreSpace.space4), child: Text(text)),
  ),
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.listingDemoWidth, child: child);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Widget _captionedStack(List<(String, Widget)> entries) => _sized(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space16,
    children: [
      for (final (caption, child) in entries)
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Text(caption).labelSmall.onSurfaceVariant, child],
        ),
    ],
  ),
);
