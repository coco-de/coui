/// Mask 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `mask_web.dart` · `mask_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreMaskHalf, CoreMaskShape;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/mask.md`.
const String slug = 'mask';

/// 미리보기에서 모양을 입히는 면의 한 변(logical px).
const double maskDemoSide = 96;

/// 모양 목록 장면의 한 칸 크기(logical px).
const double maskGridSide = 56;

/// 장면의 폭(logical px).
const double maskDemoWidth = 360;

/// 속성에서 모양을 읽는다.
CoreMaskShape maskDemoShape(Map<String, String> props) =>
    previewEnum(CoreMaskShape.values, props['shape'], CoreMaskShape.squircle);

/// 속성에서 절반 자르기를 읽는다.
CoreMaskHalf maskDemoHalf(Map<String, String> props) =>
    previewEnum(CoreMaskHalf.values, props['half'], CoreMaskHalf.none);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'shape': 'squircle', 'half': 'none'},
  controls: [
    DocsPlaygroundChoice(
      label: 'shape',
      prop: 'shape',
      options: [
        'circle',
        'squircle',
        'square',
        'heart',
        'hexagon',
        'hexagon2',
        'decagon',
        'pentagon',
        'diamond',
        'star',
        'star2',
        'triangle',
        'triangle2',
        'triangle3',
        'triangle4',
      ],
    ),
    DocsPlaygroundChoice(label: 'half', prop: 'half', options: ['none', 'first', 'second'], segmented: true),
  ],
  code: _maskCode,
);

/// 크기 표. Mask 의 크기는 자식이 정한다.
DocsSizeSpec Function()? get sizeSpec => null;

String _maskCode(Map<String, String> props, String? label) {
  final shape = maskDemoShape(props);
  final half = maskDemoHalf(props);

  return [
    'Mask(',
    if (shape != CoreMaskShape.squircle) '  shape: CoreMaskShape.${shape.name},',
    if (half != CoreMaskHalf.none) '  half: CoreMaskHalf.${half.name},',
    '  child: photo, // 크기를 가진 위젯 · 컴포넌트',
    ')',
  ].join('\n');
}
