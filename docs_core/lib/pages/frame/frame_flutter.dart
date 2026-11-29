/// Frame 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="frame/...">` 가 읽는다. 같은 이름의 Web 파일(`frame_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'frame_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _frame;

const _padding = CoreEdgeInsets.all(CoreSpace.space16);
const _radius = CoreBorderRadius.all(CoreRadius.radius8);
const _outline = CoreColor.token(CoreColors.outline);

/// 장면 이름(`frame/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'frame/anatomy': () => _sized(
    const Frame(
      direction: CoreFrameDirection.row,
      gap: CoreSpace.space12,
      padding: _padding,
      borderColor: _outline,
      borderRadius: _radius,
      children: [Text('디자인'), Text('개발'), Text('배포')],
    ),
  ),
  'frame/direction': () => _captionedStack([
    for (final direction in [CoreFrameDirection.row, CoreFrameDirection.column, CoreFrameDirection.rowReverse])
      (
        direction.name,
        Frame(
          direction: direction,
          gap: CoreSpace.space12,
          padding: _padding,
          borderColor: _outline,
          borderRadius: _radius,
          children: [for (final item in page.frameDemoItems) Text(item)],
        ),
      ),
  ]),
  'frame/surface': () => _captionedStack([
    for (final elevation in CoreFrameElevation.values)
      (
        elevation.name,
        Frame(
          padding: _padding,
          backgroundColor: const CoreColor.token(CoreColors.surfaceContainerLow),
          borderRadius: _radius,
          elevation: elevation,
          child: const Text('카드 모양의 면'),
        ),
      ),
  ]),
  'frame/border-style': () => _captionedStack([
    for (final style in CoreFrameBorderStyle.values)
      (
        style.name,
        Frame(
          padding: _padding,
          borderColor: _outline,
          borderWidth: CoreStrokeWidth.stroke2,
          borderStyle: style,
          borderRadius: _radius,
          child: const Text('테두리'),
        ),
      ),
  ]),
  'frame/flex': () => _sized(
    const Frame(
      direction: CoreFrameDirection.row,
      gap: CoreSpace.space8,
      children: [
        Frame(padding: _padding, borderColor: _outline, child: Text('고정')),
        Frame(
          flex: 1,
          fit: CoreFlexFit.tight,
          padding: _padding,
          borderColor: _outline,
          child: Text('남는 폭'),
        ),
      ],
    ),
  ),
  'frame/related-card': () => const SizedBox(
    width: 180,
    child: Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
  ),
  'frame/related-button': () => Button(variant: CoreButtonVariant.outline, onPressed: () {}, child: const Text('저장')),
};

Widget _frame(Map<String, String> props, String? label) {
  final elevated = previewFlag(props, 'elevation');

  return _sized(
    Frame(
      direction: page.frameDemoDirection(props),
      gap: CoreSpace.space8,
      crossAxisAlignment: CoreCrossAxisAlignment.center,
      padding: _padding,
      borderColor: _outline,
      borderStyle: page.frameDemoBorderStyle(props),
      // 점 테두리는 두께를 비우면 Flutter 에서 보이지 않는다.
      borderWidth: page.frameDemoBorderStyle(props) == CoreFrameBorderStyle.dotted ? CoreStrokeWidth.stroke2 : null,
      borderRadius: _radius,
      backgroundColor: elevated ? const CoreColor.token(CoreColors.surface) : null,
      elevation: elevated ? CoreFrameElevation.medium : null,
      children: [for (final item in page.frameDemoItems) Text(item)],
    ),
  );
}

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.frameDemoWidth, child: child);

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
          spacing: CoreSpace.space8,
          children: [Text(caption).labelSmall.onSurfaceVariant, child],
        ),
    ],
  ),
);
