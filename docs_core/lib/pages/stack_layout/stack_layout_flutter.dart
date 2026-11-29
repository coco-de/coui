/// Stacks 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="stack-layout/...">` 가 읽는다. 같은 이름의 Web 파일
/// (`stack_layout_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 장면은 스크롤 안(높이 제한 없음)에서도 그려진다. `Position` 자식만 있는
/// `Stacks` 는 부모가 크기를 제한해야 하므로, 겹침 장면은 모두 폭과 높이를
/// 정한 부모 안에 둔다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'stack_layout_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _stacks;

/// 장면 이름(`stack-layout/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  // 배지가 잘리지 않게 `none` 으로 그린다 — 구조 번호가 가리키는 부분이 다
  // 보여야 한다.
  'stack-layout/anatomy': () => _sized(
    stackAnatomyWidth,
    stackAnatomyHeight,
    const Stacks(
      alignment: CoreAlignment.center,
      clipBehavior: CoreClipBehavior.none,
      children: _layers,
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
            children: const [
              _background,
              _Tile(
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
    const Stacks(
      children: [
        _background,
        Position(
          top: stackPositionEdge,
          left: stackPositionEdge,
          width: stackPinnedWidth,
          height: stackPinnedHeight,
          child: _Tile(text: stackTopLeftText, accent: true),
        ),
        Position(
          left: stackPositionEdge,
          right: stackPositionEdge,
          top: stackBandTop,
          height: stackPinnedHeight,
          child: _Tile(text: stackBandText, accent: true),
        ),
        Position(
          right: stackPositionEdge,
          bottom: stackPositionEdge,
          width: stackPinnedWidth,
          height: stackPinnedHeight,
          child: _Tile(text: stackBottomRightText, accent: true),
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
            child: _DeckCard(text),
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
            children: const [
              _background,
              Position(
                top: -stackClipOverhang,
                right: -stackClipOverhang,
                width: stackClipMarkSize,
                height: stackClipMarkSize,
                child: _Tile(text: stackClipMarkText, accent: true),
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
        _Tile(text: text, width: stackSampleItemWidth, height: stackPinnedHeight, accent: true),
    ],
  ),
  'stack-layout/related-resizable': () => _sized(
    stackDeckWidth,
    stackSampleHeight,
    Resizable(
      panes: [
        CoreResizablePaneData(content: _Tile(text: stackRelatedItemTexts.first), initialSize: 0.4),
        CoreResizablePaneData(content: _Tile(text: stackRelatedItemTexts[1], accent: true), initialSize: 0.6),
      ],
    ),
  ),
};

Widget _stacks(Map<String, String> props, String? label) => Padding(
  padding: const EdgeInsets.all(stackPlaygroundInset),
  child: _sized(
    stackPlaygroundWidth,
    stackPlaygroundHeight,
    Stacks(
      alignment: stackAlignmentOf(props),
      clipBehavior: stackClipOf(props),
      children: _layers,
    ),
  ),
);

/// 스택 전체를 채우는 바탕 — 스택의 경계를 보인다.
const Widget _background = Position.fill(child: _Tile());

/// 플레이그라운드와 구조 장면의 세 층 — 바탕 · 좌표 없는 콘텐츠 · 오른쪽 위
/// 모서리 밖으로 걸친 배지.
const List<Widget> _layers = [
  _background,
  _Tile(text: stackContentText, width: stackContentWidth, height: stackContentHeight, accent: true),
  Position(
    top: -stackBadgeOverhang,
    right: -stackBadgeOverhang,
    child: Badge(
      tone: CoreBadgeTone.destructive,
      variant: CoreBadgeVariant.filled,
      form: CoreBadgeForm.count,
      child: Text(stackBadgeText),
    ),
  ),
];

/// 폭이 [width], 높이가 [height](logical px)인 부모.
Widget _sized(double width, double height, Widget child) => SizedBox(width: width, height: height, child: child);

/// 장면 안에 여러 개를 [gap] 간격으로 나란히 놓는다. 폭이 모자라면 줄을 바꾼다.
Widget _row(double gap, List<Widget> children) => Wrap(spacing: gap, runSpacing: gap, children: children);

/// 아래에 이름을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [child, const Gap.space8(), Text(caption).labelSmall.onSurfaceVariant],
);

/// 선과 면이 있는 상자의 모양. [accent] 면 강조색 면이다.
BoxDecoration _tileDecoration(BuildContext context, {bool accent = false}) {
  final scheme = Theme.of(context).colorScheme;
  final fill = CoreColor.token(accent ? CoreColors.primaryContainer : CoreColors.surfaceContainer);
  return BoxDecoration(
    color: scheme.resolve(fill).toValue(),
    border: Border.all(color: scheme.resolve(const CoreColor.token(CoreColors.outline)).toValue()),
    borderRadius: const BorderRadius.all(Radius.circular(CoreRadius.radius8)),
  );
}

/// 겹침 장면의 상자 하나. 크기를 주지 않으면 부모가 정한 크기를 채운다.
class _Tile extends StatelessWidget {
  const _Tile({this.text, this.width, this.height, this.accent = false});

  final String? text;
  final double? width;
  final double? height;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final value = text;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: _tileDecoration(context, accent: accent),
      child: value == null
          ? null
          : accent
          ? Text(value).labelSmall.onPrimaryContainer
          : Text(value).labelSmall.onSurface,
    );
  }
}

/// 카드 덱의 한 층 — 이름을 위쪽에 적어, 위 층에 덮여도 읽힌다.
class _DeckCard extends StatelessWidget {
  const _DeckCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: CoreSpace.space12, vertical: CoreSpace.space4),
    alignment: Alignment.topLeft,
    decoration: _tileDecoration(context),
    child: Text(text).labelSmall.onSurface,
  );
}
