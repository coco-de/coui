/// Dock 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `dock_web.dart` · `dock_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/dock.md`.
const String slug = 'dock';

/// 장면의 폭(logical px).
const double dockDemoWidth = 360;

/// 미리보기의 항목 이름. 아이콘은 두 플랫폼의 미리보기가 같은 순서로 붙인다.
const List<String> dockDemoLabels = ['홈', '검색', '내 정보'];

/// 속성에서 크기를 읽는다.
CoreDockSize dockDemoSize(Map<String, String> props) =>
    previewEnum(CoreDockSize.values, props['size'], CoreDockSize.md);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'size': 'md'},
  controls: [
    DocsPlaygroundChoice(label: 'size', prop: 'size', options: ['xs', 'sm', 'md', 'lg', 'xl'], segmented: true),
    // 끈 상태를 값으로 남겨야 미리보기와 코드가 함께 바뀐다.
    DocsPlaygroundFlag(label: '라벨 숨기기', on: {'label': 'false'}),
  ],
  code: _dockCode,
);

/// 크기 표. 공유 크기 표 대신 본문의 표와 `dock/sizes` 장면을 쓴다.
DocsSizeSpec Function()? get sizeSpec => null;

const List<String> _dockDemoIcons = ['house', 'search', 'user'];

String _dockCode(Map<String, String> props, String? label) {
  final size = dockDemoSize(props);
  final labelled = previewFlag(props, 'label', fallback: true);

  return [
    'Dock(',
    if (size != CoreDockSize.md) '  size: CoreDockSize.${size.name},',
    '  items: [',
    for (var i = 0; i < dockDemoLabels.length; i++) ...[
      '    CoreDockItemData(',
      '      icon: Icon(LucideIcons.${_dockDemoIcons[i]}),',
      if (labelled) "      label: '${dockDemoLabels[i]}',",
      '      isActive: selected == $i,',
      '      onPressed: () => select($i),',
      '    ),',
    ],
    '  ],',
    ')',
  ].join('\n');
}
