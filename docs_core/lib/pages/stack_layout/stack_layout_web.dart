/// Stacks 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="stack-layout/...">` 가 읽는다. 같은 이름의 Flutter 파일
/// (`stack_layout_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// Web 의 `Stacks` 는 자식을 모두 absolute 로 놓아 크기를 부모에게서 받는다.
/// 그래서 겹침 장면은 모두 폭과 높이를 정한 부모 안에 둔다. 상자는 크기를
/// 주지 않으면 `width` · `height` 를 100% 로 두어, `Position` 이 정한 크기를
/// 채운다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'stack_layout_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _stacks;

/// 장면 이름(`stack-layout/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 배지가 잘리지 않게 `none` 으로 그린다 — 구조 번호가 가리키는 부분이 다
  // 보여야 한다.
  'stack-layout/anatomy': () => _sized(
    stackAnatomyWidth,
    stackAnatomyHeight,
    Stacks(
      alignment: CoreAlignment.center,
      clipBehavior: CoreClipBehavior.none,
      children: _layers(marked: true),
    ),
  ),
  'stack-layout/alignment': () => _row(CoreSpace.space16, [
    for (final name in stackAlignmentSamples)
      _captioned(
        name,
        _sized(
          stackSampleWidth,
          stackSampleHeight,
          Stacks(
            alignment: stackAlignments[name]!,
            children: [
              _background(),
              _tile(
                text: stackSampleItemText,
                width: stackSampleItemWidth,
                height: stackSampleItemHeight,
                accent: true,
              ),
            ],
          ),
        ),
      ),
  ]),
  'stack-layout/position': () => _sized(
    stackPositionWidth,
    stackPositionHeight,
    Stacks(
      children: [
        _background(),
        Position(
          top: stackPositionEdge,
          left: stackPositionEdge,
          width: stackPinnedWidth,
          height: stackPinnedHeight,
          child: _tile(text: stackTopLeftText, accent: true),
        ),
        Position(
          left: stackPositionEdge,
          right: stackPositionEdge,
          top: stackBandTop,
          height: stackPinnedHeight,
          child: _tile(text: stackBandText, accent: true),
        ),
        Position(
          right: stackPositionEdge,
          bottom: stackPositionEdge,
          width: stackPinnedWidth,
          height: stackPinnedHeight,
          child: _tile(text: stackBottomRightText, accent: true),
        ),
      ],
    ),
  ),
  'stack-layout/deck': () => _sized(
    stackDeckWidth,
    stackDeckHeight,
    Stacks(
      children: [
        for (final (index, text) in stackDeckLabels.indexed)
          Position(
            top: index * stackDeckStep,
            left: CoreSpace.space0,
            right: CoreSpace.space0,
            height: stackDeckCardHeight,
            child: _deckCard(text),
          ),
      ],
    ),
  ),
  'stack-layout/clip': () => _row(CoreSpace.space32, [
    for (final clip in stackClipSamples)
      _captioned(
        clip.name,
        _sized(
          stackClipWidth,
          stackClipHeight,
          Stacks(
            clipBehavior: clip,
            children: [
              _background(),
              Position(
                top: -stackClipOverhang,
                right: -stackClipOverhang,
                width: stackClipMarkSize,
                height: stackClipMarkSize,
                child: _tile(text: stackClipMarkText, accent: true),
              ),
            ],
          ),
        ),
      ),
  ]),
  'stack-layout/related-indicator': () => Indicator(
    item: const Badge(
      tone: CoreBadgeTone.destructive,
      variant: CoreBadgeVariant.filled,
      form: CoreBadgeForm.count,
      size: CoreComponentSize.xs,
      child: Text(stackBadgeText),
    ),
    child: Button(variant: CoreButtonVariant.outline, onPressed: () {}, child: const Text(stackRelatedButtonText)),
  ),
  'stack-layout/related-frame': () => Frame(
    direction: CoreFrameDirection.row,
    gap: CoreSpace.space8,
    children: [
      for (final text in stackRelatedItemTexts)
        _tile(text: text, width: stackSampleItemWidth, height: stackPinnedHeight, accent: true),
    ],
  ),
  'stack-layout/related-resizable': () => _sized(
    stackDeckWidth,
    stackSampleHeight,
    Resizable(
      panes: [
        CoreResizablePaneData(content: _tile(text: stackRelatedItemTexts.first), initialSize: 0.4),
        CoreResizablePaneData(content: _tile(text: stackRelatedItemTexts[1], accent: true), initialSize: 0.6),
      ],
    ),
  ),
};

/// 둘레 여백을 둔 플레이그라운드. 폭이 모자라면 스택의 폭이 줄어든다.
Component _stacks(Map<String, String> props, String? label) => div(
  styles: Styles(
    raw: {
      'width': pinnedLengthCss(stackPlaygroundWidth + 2 * stackPlaygroundInset),
      'max-width': '100%',
      'box-sizing': 'border-box',
      'padding': spaceCss(stackPlaygroundInset),
    },
  ),
  [
    div(styles: Styles(raw: {'height': pinnedLengthCss(stackPlaygroundHeight)}), [
      Stacks(
        alignment: stackAlignmentOf(props),
        clipBehavior: stackClipOf(props),
        children: _layers(),
      ),
    ]),
  ],
);

/// 스택 전체를 채우는 바탕 — 스택의 경계를 보인다.
Component _background() => Position.fill(child: _tile());

/// 플레이그라운드와 구조 장면의 세 층 — 바탕 · 좌표 없는 콘텐츠 · 오른쪽 위
/// 모서리 밖으로 걸친 배지. [marked] 면 구조 블록이 번호를 붙일 부분에
/// `data-docs-part` 를 단다.
List<Component> _layers({bool marked = false}) => [
  Position.fill(
    attributes: _part('fill', marked: marked),
    child: _tile(),
  ),
  _tile(
    text: stackContentText,
    width: stackContentWidth,
    height: stackContentHeight,
    accent: true,
    attributes: _part('aligned', marked: marked),
  ),
  Position(
    top: -stackBadgeOverhang,
    right: -stackBadgeOverhang,
    attributes: _part('positioned', marked: marked),
    child: const Badge(
      tone: CoreBadgeTone.destructive,
      variant: CoreBadgeVariant.filled,
      form: CoreBadgeForm.count,
      child: Text(stackBadgeText),
    ),
  ),
];

/// 구조 번호가 부분을 찾는 표지.
Map<String, String>? _part(String name, {required bool marked}) => marked ? {'data-docs-part': name} : null;

/// 폭이 [width], 높이가 [height](logical px)인 부모. 폭이 모자라면 줄어든다.
Component _sized(double width, double height, Component child) => div(
  styles: Styles(
    raw: {'width': pinnedLengthCss(width), 'max-width': '100%', 'height': pinnedLengthCss(height)},
  ),
  [child],
);

/// 장면 안에 여러 개를 [gap] 간격으로 나란히 놓는다. 폭이 모자라면 줄을 바꾼다.
Component _row(double gap, List<Component> children) => div(
  styles: Styles(
    raw: {'display': 'flex', 'flex-wrap': 'wrap', 'justify-content': 'center', 'gap': spaceCss(gap)},
  ),
  children,
);

/// 아래에 이름을 단 장면 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': 'center',
      'gap': spaceCss(CoreSpace.space8),
    },
  ),
  [child, Text(caption).labelSmall.onSurfaceVariant],
);

/// 선과 면이 있는 상자의 모양. [accent] 면 강조색 면이다.
Map<String, String> _tileSurface({bool accent = false}) => {
  'box-sizing': 'border-box',
  'background-color': CoreColor.token(accent ? CoreColors.primaryContainer : CoreColors.surfaceContainer).toValue(),
  'border': '${strokeWidthCss(CoreStrokeWidth.stroke1)} solid ${const CoreColor.token(CoreColors.outline).toValue()}',
  'border-radius': radiusCss(CoreRadius.radius8),
};

/// 겹침 장면의 상자 하나. 크기를 주지 않으면 부모가 정한 크기를 채운다.
Component _tile({
  String? text,
  double? width,
  double? height,
  bool accent = false,
  Map<String, String>? attributes,
}) => div(
  attributes: attributes,
  styles: Styles(
    raw: {
      'width': width == null ? '100%' : pinnedLengthCss(width),
      'height': height == null ? '100%' : pinnedLengthCss(height),
      'display': 'flex',
      'align-items': 'center',
      'justify-content': 'center',
      ..._tileSurface(accent: accent),
    },
  ),
  [
    if (text != null) accent ? Text(text).labelSmall.onPrimaryContainer : Text(text).labelSmall.onSurface,
  ],
);

/// 카드 덱의 한 층 — 이름을 위쪽에 적어, 위 층에 덮여도 읽힌다.
Component _deckCard(String text) => div(
  styles: Styles(
    raw: {
      'width': '100%',
      'height': '100%',
      'padding': '${spaceCss(CoreSpace.space4)} ${spaceCss(CoreSpace.space12)}',
      ..._tileSurface(),
    },
  ),
  [Text(text).labelSmall.onSurface],
);
