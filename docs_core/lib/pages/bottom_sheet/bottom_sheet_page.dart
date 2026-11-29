/// BottomSheet 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `bottom_sheet_web.dart` · `bottom_sheet_flutter.dart` 가 그린다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/bottom-sheet.md`.
const String slug = 'bottom-sheet';

/// 미리보기의 제목.
const String bottomSheetDemoTitle = '정렬';

/// 미리보기의 설명.
const String bottomSheetDemoDescription = '목록을 어떻게 볼지 골라요';

/// 미리보기의 선택지. 첫 항목이 골라진 상태다.
const List<String> bottomSheetDemoOptions = ['최신순', '인기순'];

/// 미리보기의 하단 바 버튼 글자.
const String bottomSheetDemoApply = '적용하기';

/// 시트를 여는 버튼 글자.
const String bottomSheetDemoOpener = '열어 보기';

/// 장면의 폭(logical px).
const double bottomSheetDemoWidth = 320;

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'description': 'true', 'footer': 'true'},
  controls: [
    DocsPlaygroundFlag(label: '설명 (description)', on: {'description': 'true'}),
    DocsPlaygroundFlag(label: '닫기 버튼 (showCloseButton)', on: {'close': 'true'}),
    DocsPlaygroundFlag(label: '구분선 (showDivider)', on: {'divider': 'true'}),
    DocsPlaygroundFlag(label: '하단 바 (footer)', on: {'footer': 'true'}),
  ],
  code: _bottomSheetCode,
);

/// 크기 표. BottomSheet 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _bottomSheetCode(Map<String, String> props, String? label) => [
  'BottomSheet(',
  "  title: Text('${label ?? bottomSheetDemoTitle}'),",
  if (previewFlag(props, 'description')) "  description: Text('$bottomSheetDemoDescription'),",
  if (previewFlag(props, 'close')) ...['  showCloseButton: true,', '  onClose: close,'],
  if (previewFlag(props, 'divider')) '  showDivider: true,',
  '  content: sortOptions,',
  if (previewFlag(props, 'footer')) ...[
    '  footer: BottomActionBar(',
    '    primaryAction: Button(',
    '      size: CoreComponentSize.xl,',
    '      onPressed: apply,',
    "      child: Text('$bottomSheetDemoApply'),",
    '    ),',
    '  ),',
  ],
  ')',
].join('\n');
