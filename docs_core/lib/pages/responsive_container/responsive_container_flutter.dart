/// ResponsiveContainer 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-container/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`responsive_container_web.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// 폭을 비교하는 그림은 부모를 실제 폭으로 그린 뒤 `FittedBox` 로 통째로
/// 줄인다. 그래서 프리셋과 패딩은 컴포넌트가 계산한 값 그대로다. 부모의
/// 윤곽은 줄이지 않는 틀이라 선 굵기가 유지된다. 패딩 장면은 줄이지 않는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'responsive_container_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _responsiveContainer;

/// 장면 이름(`responsive-container/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'responsive-container/widths': () => _column([
    for (final preset in CoreResponsiveContainerMaxWidth.values)
      _captioned(
        responsiveContainerPresetLabel(preset),
        _scaled(
          responsiveContainerSceneWideParent,
          ResponsiveContainer(
            maxWidth: preset,
            padding: CoreEdgeInsets.zero,
            child: _block(responsiveContainerSceneBlockHeight, responsiveContainerSceneWideParent),
          ),
        ),
      ),
  ]),
  'responsive-container/parent': () => _column([
    for (final (parentWidth, caption) in responsiveContainerSceneParents)
      _captioned(
        caption,
        _scaled(
          parentWidth,
          ResponsiveContainer(
            maxWidth: responsiveContainerSceneMaxWidth,
            padding: CoreEdgeInsets.zero,
            child: _block(responsiveContainerSceneBlockHeight, parentWidth),
          ),
        ),
      ),
  ]),
  'responsive-container/centered': () => _column([
    _captioned(
      responsiveContainerSceneCenteredCaption,
      _scaled(
        responsiveContainerSceneWideParent,
        ResponsiveContainer(
          maxWidth: responsiveContainerSceneMaxWidth,
          padding: CoreEdgeInsets.zero,
          child: _block(responsiveContainerSceneBlockHeight, responsiveContainerSceneWideParent),
        ),
      ),
    ),
    _captioned(
      responsiveContainerSceneStartCaption,
      _scaled(
        responsiveContainerSceneWideParent,
        // 부모가 폭을 고정하면 `centered: false` 의 최대 폭이 쓰이지 않는다 —
        // `Align` 이 폭의 하한을 풀고 왼쪽에 놓는다.
        Align(
          alignment: AlignmentDirectional.topStart,
          child: ResponsiveContainer(
            maxWidth: responsiveContainerSceneMaxWidth,
            centered: false,
            padding: CoreEdgeInsets.zero,
            child: _block(responsiveContainerSceneBlockHeight, responsiveContainerSceneWideParent),
          ),
        ),
      ),
    ),
  ]),
  'responsive-container/padding': () => _column([
    for (final (caption, padding) in responsiveContainerScenePaddings)
      _captioned(
        caption,
        _ParentFrame(
          child: ResponsiveContainer(
            padding: padding,
            child: const _Fill(height: CoreSpace.space32, label: 'child'),
          ),
        ),
      ),
  ]),
  'responsive-container/related-responsive-grid': () => SizedBox(
    width: responsiveContainerRelatedWidth,
    child: ResponsiveGrid(
      responsive: false,
      columns: 3,
      cellSpacing: CoreSpace.space8,
      children: [
        for (final text in responsiveContainerRelatedLabels) _Fill(height: CoreSpace.space32, label: text),
      ],
    ),
  ),
  'responsive-container/related-responsive-row-column': () => SizedBox(
    width: responsiveContainerRelatedWidth,
    child: ResponsiveRowColumn(
      // 정적 웹 카드는 화면 폭을 0 으로 읽으므로, 두 플랫폼이 같은 가로 그림이 되게 한다.
      switchAt: CoreBreakpointTier.mobile,
      children: [
        for (final text in responsiveContainerRelatedLabels.take(3))
          SizedBox(
            width: CoreSpace.space48,
            child: _Fill(height: CoreSpace.space32, label: text),
          ),
      ],
    ),
  ),
};

Widget _responsiveContainer(Map<String, String> props, String? label) {
  final parentWidth = responsiveContainerPreviewParentWidth(props);
  return _column([
    _captioned(
      responsiveContainerPreviewCaption(props),
      _scaled(
        parentWidth,
        ResponsiveContainer(
          maxWidth: responsiveContainerPreviewMaxWidth(props),
          padding: CoreEdgeInsets.symmetric(horizontal: responsiveContainerPreviewPadding(props)),
          child: _block(responsiveContainerPreviewBlockHeight, parentWidth),
        ),
      ),
    ),
  ]);
}

/// 장면의 조각들을 위에서 아래로 — 그림 폭보다 넓어지지 않는다.
Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: responsiveContainerFigureWidth),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CoreSpace.space16,
    children: children,
  ),
);

/// 위에 설명을 단 그림.
Widget _captioned(String caption, Widget figure) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CoreSpace.space4,
  children: [Text(caption).labelSmall.onSurfaceVariant, figure],
);

/// 폭이 [parentWidth] 인 부모를 그림 폭으로 줄여 그린다.
Widget _scaled(int parentWidth, Widget container) => _ParentFrame(
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: CoreSpace.space8),
    child: FittedBox(
      fit: BoxFit.fitWidth,
      child: SizedBox(width: parentWidth.toDouble(), child: container),
    ),
  ),
);

/// 줄인 그림의 child 상자. 줄인 뒤에 [displayHeight] 로 보이도록 줄이기 전의
/// 높이를 정한다.
Widget _block(double displayHeight, int parentWidth) =>
    _Fill(height: displayHeight * parentWidth / responsiveContainerFigureWidth);

/// 부모의 윤곽.
class _ParentFrame extends StatelessWidget {
  const _ParentFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: responsiveContainerFigureWidth,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: colors.resolve(const CoreColor.token(CoreColors.outline)).toValue()),
        ),
        child: ColoredBox(
          color: colors.resolve(const CoreColor.token(CoreColors.surface)).toValue(),
          child: child,
        ),
      ),
    );
  }
}

/// child 자리 — 컨테이너가 넘긴 폭을 채우는 색 상자.
class _Fill extends StatelessWidget {
  const _Fill({required this.height, this.label});

  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label;
    return SizedBox(
      height: height,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.primaryContainer)).toValue(),
        child: text == null ? null : Center(child: Text(text).labelMedium.onPrimaryContainer),
      ),
    );
  }
}
