/// SubfocusScope 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="subfocus/...">` · `<Anatomy>` · `<Card demo>` 가 읽는다. 같은
/// 이름의 Flutter 파일(`subfocus_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// 포커스 링은 키보드로 옮겨 가야 켜진다. 그래서 링이 보이는 장면은
/// `FocusOutline(focused: true)` 로 그린 그림이다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'subfocus_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _subfocus;

/// 장면 이름(`subfocus/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'subfocus/anatomy': () => SubfocusScope(
    css: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.kSubfocusAnatomyWidth)})'}),
    child: div(
      styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
      [
        for (final (focusId, text) in page.kSubfocusAnatomyItems) Subfocus(focusId: focusId, child: _card(text)),
      ],
    ),
  ),
  'subfocus/grid-move': () => _wrap(CoreSpace.space32, [
    for (final (caption, ringIndex) in page.kSubfocusGridFrames)
      _captioned(
        caption,
        _grid(
          [
            for (final (index, text) in page.kSubfocusGridLabels.indexed)
              if (index == ringIndex)
                _ringFigure(CoreSubfocusStyle.defaultFocusRingRadius, _card(text))
              else
                _card(text),
          ],
          columns: 2,
          itemWidth: page.kSubfocusGridWidth,
        ),
      ),
  ]),
  'subfocus/states': () => _wrap(CoreSpace.space16, [
    _captioned(
      page.kSubfocusStateCaptions[0],
      _sized(
        page.kSubfocusStateWidth,
        SubfocusScope(
          child: Subfocus(focusId: 'rest', child: _card(page.kSubfocusStateLabel)),
        ),
      ),
    ),
    _captioned(
      page.kSubfocusStateCaptions[1],
      _sized(
        page.kSubfocusStateWidth,
        _ringFigure(CoreSubfocusStyle.defaultFocusRingRadius, _card(page.kSubfocusStateLabel)),
      ),
    ),
    _captioned(
      page.kSubfocusStateCaptions[2],
      _sized(
        page.kSubfocusStateWidth,
        SubfocusScope(
          child: Subfocus(focusId: 'skipped', enabled: false, child: _card(page.kSubfocusStateLabel)),
        ),
      ),
    ),
  ]),
  'subfocus/ring-radius': () => _wrap(CoreSpace.space32, [
    for (final (caption, radius) in page.kSubfocusRingFrames)
      _captioned(caption, _sized(page.kSubfocusRingWidth, _ringFigure(radius, _card(page.kSubfocusStateLabel)))),
  ]),
  'subfocus/related-clickable': () =>
      Clickable(onPressed: () {}, child: _card(page.kSubfocusClickableLabel, expand: false)),
  'subfocus/related-focus-outline': () => _ringFigure(
    const CoreBorderRadius.all(CoreRadius.radius16),
    _card(page.kSubfocusOutlineLabel, expand: false),
  ),
};

Component _subfocus(Map<String, String> props, String? label) {
  final orientation = page.subfocusPreviewOrientation(props);
  return SubfocusScope(
    orientation: orientation,
    child: _grid(
      [
        for (final (focusId, text, enabled) in page.subfocusPreviewItems(props))
          Subfocus(
            focusId: focusId,
            enabled: enabled,
            child: _card(text, padding: page.kSubfocusItemPadding),
          ),
      ],
      columns: page.subfocusPreviewColumns(orientation),
      itemWidth: page.kSubfocusItemWidth,
    ),
  );
}

/// 항목에 담는 테두리 카드. [expand] 면 놓인 칸을 채운다 — Web 의 `Card` 는
/// 기본이 내용 폭이라 링이 카드보다 넓어진다. [padding] 은 안쪽 여백(logical px),
/// 없으면 `Card` 의 기본값.
Component _card(String text, {bool expand = true, double? padding}) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: CoreCardStyle(
    sizing: expand ? CoreCardSizing.expand : null,
    padding: padding == null ? null : CoreEdgeInsets.all(padding),
  ),
  child: Text(text),
);

/// 켜진 링을 그린 그림 — Subfocus 가 링을 그릴 때 쓰는 `FocusOutline` 이다.
Component _ringFigure(CoreBorderRadius radius, Component child) => FocusOutline(
  focused: true,
  focusOutlineStyle: CoreFocusOutlineStyle(borderRadius: radius),
  child: child,
);

/// [columns] 칸씩 줄을 바꾸는 격자. [itemWidth] 는 한 칸의 폭(logical px).
Component _grid(List<Component> items, {required int columns, required double itemWidth}) => div(
  styles: Styles(
    raw: {
      'display': 'grid',
      'grid-template-columns': 'repeat($columns, minmax(0, ${pinnedLengthCss(itemWidth)}))',
      'gap': spaceCss(CoreSpace.space8),
    },
  ),
  items,
);

/// 폭을 정한 장면 조각. [width] 는 logical px.
Component _sized(double width, Component child) =>
    div(styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%'}), [child]);

/// 옆으로 놓고, 좁으면 줄을 바꾸는 장면. [gap] 은 logical px.
Component _wrap(double gap, List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-wrap': 'wrap',
      'justify-content': 'center',
      'align-items': 'flex-start',
      'gap': spaceCss(gap),
    },
  ),
  children,
);

/// 위에 이름을 단 장면 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': 'flex-start',
      'gap': spaceCss(CoreSpace.space8),
    },
  ),
  [Text(caption).labelSmall.onSurfaceVariant, child],
);
