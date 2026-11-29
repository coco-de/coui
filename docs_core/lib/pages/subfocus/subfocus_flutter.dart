/// SubfocusScope 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="subfocus/...">` · `<Anatomy>` · `<Card demo>` 가 읽는다. 같은
/// 이름의 Web 파일(`subfocus_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야
/// 한다.
///
/// 포커스 링은 키보드로 옮겨 가야 켜진다. 그래서 링이 보이는 장면은
/// `FocusOutline(focused: true)` 로 그린 그림이다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'subfocus_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _subfocus;

/// 장면 이름(`subfocus/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'subfocus/anatomy': () => SizedBox(
    width: page.kSubfocusAnatomyWidth,
    child: SubfocusScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CoreSpace.space8,
        children: [
          for (final (focusId, text) in page.kSubfocusAnatomyItems) Subfocus(focusId: focusId, child: _card(text)),
        ],
      ),
    ),
  ),
  'subfocus/grid-move': () => _wrap(CoreSpace.space32, [
    for (final (caption, ringIndex) in page.kSubfocusGridFrames)
      _captioned(
        caption,
        _grid([
          for (final (index, text) in page.kSubfocusGridLabels.indexed)
            if (index == ringIndex)
              _ringFigure(CoreSubfocusStyle.defaultFocusRingRadius, _card(text, width: page.kSubfocusGridWidth))
            else
              _card(text, width: page.kSubfocusGridWidth),
        ], columns: 2),
      ),
  ]),
  'subfocus/states': () => _wrap(CoreSpace.space16, [
    _captioned(
      page.kSubfocusStateCaptions[0],
      SubfocusScope(
        child: Subfocus(
          focusId: 'rest',
          child: _card(page.kSubfocusStateLabel, width: page.kSubfocusStateWidth),
        ),
      ),
    ),
    _captioned(
      page.kSubfocusStateCaptions[1],
      _ringFigure(
        CoreSubfocusStyle.defaultFocusRingRadius,
        _card(page.kSubfocusStateLabel, width: page.kSubfocusStateWidth),
      ),
    ),
    _captioned(
      page.kSubfocusStateCaptions[2],
      SubfocusScope(
        child: Subfocus(
          focusId: 'skipped',
          enabled: false,
          child: _card(page.kSubfocusStateLabel, width: page.kSubfocusStateWidth),
        ),
      ),
    ),
  ]),
  'subfocus/ring-radius': () => _wrap(CoreSpace.space32, [
    for (final (caption, radius) in page.kSubfocusRingFrames)
      _captioned(caption, _ringFigure(radius, _card(page.kSubfocusStateLabel, width: page.kSubfocusRingWidth))),
  ]),
  'subfocus/related-clickable': () => Clickable(onPressed: () {}, child: _card(page.kSubfocusClickableLabel)),
  'subfocus/related-focus-outline': () => _ringFigure(
    const CoreBorderRadius.all(CoreRadius.radius16),
    _card(page.kSubfocusOutlineLabel),
  ),
};

Widget _subfocus(Map<String, String> props, String? label) {
  final orientation = page.subfocusPreviewOrientation(props);
  return SubfocusScope(
    orientation: orientation,
    child: _grid([
      for (final (focusId, text, enabled) in page.subfocusPreviewItems(props))
        Subfocus(
          focusId: focusId,
          enabled: enabled,
          child: _card(text, width: page.kSubfocusItemWidth, padding: page.kSubfocusItemPadding),
        ),
    ], columns: page.subfocusPreviewColumns(orientation)),
  );
}

/// 항목에 담는 테두리 카드. [width] 는 logical px, 없으면 내용 폭이다. [padding] 은
/// 안쪽 여백(logical px), 없으면 `Card` 의 기본값.
Widget _card(String text, {double? width, double? padding}) => SizedBox(
  width: width,
  child: Card(
    variant: CoreCardVariant.outlined,
    cardStyle: padding == null ? null : CoreCardStyle(padding: CoreEdgeInsets.all(padding)),
    child: Text(text),
  ),
);

/// 켜진 링을 그린 그림 — Subfocus 가 링을 그릴 때 쓰는 `FocusOutline` 이다.
Widget _ringFigure(CoreBorderRadius radius, Widget child) => FocusOutline(
  focused: true,
  focusOutlineStyle: CoreFocusOutlineStyle(borderRadius: radius),
  child: child,
);

/// [columns] 칸씩 줄을 바꾸는 격자.
Widget _grid(List<Widget> items, {required int columns}) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: CoreSpace.space8,
  children: [
    for (var start = 0; start < items.length; start += columns)
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CoreSpace.space8,
        children: items.skip(start).take(columns).toList(),
      ),
  ],
);

/// 옆으로 놓고, 좁으면 줄을 바꾸는 장면. [gap] 은 logical px.
Widget _wrap(double gap, List<Widget> children) => Wrap(
  alignment: WrapAlignment.center,
  spacing: gap,
  runSpacing: gap,
  children: children,
);

/// 위에 이름을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CoreSpace.space8,
  children: [Text(caption).labelSmall.onSurfaceVariant, child],
);
