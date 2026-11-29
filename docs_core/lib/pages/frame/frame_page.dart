/// Frame 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `frame_web.dart` · `frame_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreFrameBorderStyle, CoreFrameDirection;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/frame.md`.
const String slug = 'frame';

/// 미리보기의 조각 글자.
const List<String> frameDemoItems = ['디자인', '개발', '배포'];

/// 장면의 폭(logical px).
const double frameDemoWidth = 320;

/// 속성에서 방향을 읽는다.
CoreFrameDirection frameDemoDirection(Map<String, String> props) =>
    previewEnum(CoreFrameDirection.values, props['direction'], CoreFrameDirection.row);

/// 속성에서 테두리 모양을 읽는다.
CoreFrameBorderStyle frameDemoBorderStyle(Map<String, String> props) =>
    previewEnum(CoreFrameBorderStyle.values, props['borderStyle'], CoreFrameBorderStyle.solid);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'direction': 'row', 'borderStyle': 'solid'},
  controls: [
    DocsPlaygroundChoice(label: 'direction', prop: 'direction', options: ['row', 'column', 'wrap'], segmented: true),
    DocsPlaygroundChoice(
      label: 'borderStyle',
      prop: 'borderStyle',
      options: ['solid', 'dashed', 'dotted', 'none'],
      segmented: true,
    ),
    DocsPlaygroundFlag(label: '그림자 (elevation)', on: {'elevation': 'true'}),
  ],
  code: _frameCode,
);

/// 크기 표. Frame 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _frameCode(Map<String, String> props, String? label) {
  final borderStyle = frameDemoBorderStyle(props);

  return [
    'Frame(',
    '  direction: CoreFrameDirection.${frameDemoDirection(props).name},',
    '  gap: CoreSpace.space8,',
    '  crossAxisAlignment: CoreCrossAxisAlignment.center,',
    '  padding: CoreEdgeInsets.all(CoreSpace.space16),',
    '  borderColor: CoreColor.token(CoreColors.outline),',
    if (borderStyle != CoreFrameBorderStyle.solid) '  borderStyle: CoreFrameBorderStyle.${borderStyle.name},',
    // 점 테두리는 두께를 비우면 Flutter 에서 보이지 않는다.
    if (borderStyle == CoreFrameBorderStyle.dotted) '  borderWidth: CoreStrokeWidth.stroke2,',
    '  borderRadius: CoreBorderRadius.all(CoreRadius.radius8),',
    if (previewFlag(props, 'elevation')) ...[
      '  backgroundColor: CoreColor.token(CoreColors.surface),',
      '  elevation: CoreFrameElevation.medium,',
    ],
    '  children: [',
    for (final item in frameDemoItems) "    Text('$item'),",
    '  ],',
    ')',
  ].join('\n');
}
