/// AppBar 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `app_bar_web.dart` · `app_bar_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreAppBarVariant;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/app-bar.md`.
const String slug = 'app-bar';

/// 장면의 폭(logical px).
const double appBarDemoWidth = 360;

/// 뒤로 가기 버튼의 이름.
const String appBarDemoBackName = '뒤로';

/// 설정 버튼의 이름.
const String appBarDemoSettingsName = '설정';

/// `prominent` 의 글자 행동.
const String appBarDemoTextAction = '목록으로';

/// 변형마다 쓰는 제목.
String appBarDemoTitle(CoreAppBarVariant variant) => switch (variant) {
  CoreAppBarVariant.standard => '대시보드',
  CoreAppBarVariant.compact => '알림',
  CoreAppBarVariant.medium => '받은편지함',
  CoreAppBarVariant.dense => '워크스페이스',
  CoreAppBarVariant.prominent => '지도',
};

/// 속성에서 변형을 읽는다.
CoreAppBarVariant appBarDemoVariant(Map<String, String> props) =>
    previewEnum(CoreAppBarVariant.values, props['variant'], CoreAppBarVariant.defaultVariant);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'variant': 'standard', 'divider': 'true'},
  controls: [
    DocsPlaygroundChoice(
      label: 'variant',
      prop: 'variant',
      options: ['standard', 'compact', 'medium', 'dense', 'prominent'],
    ),
    DocsPlaygroundFlag(label: '가운데 제목 (centerTitle)', on: {'center': 'true'}),
    DocsPlaygroundFlag(label: '아래 선 (showDivider)', on: {'divider': 'true'}),
    DocsPlaygroundFlag(label: '그림자 (elevated)', on: {'elevated': 'true'}),
  ],
  code: _appBarCode,
);

/// 크기 표. AppBar 의 높이는 변형이 정한다.
DocsSizeSpec Function()? get sizeSpec => null;

String _appBarCode(Map<String, String> props, String? label) {
  final variant = appBarDemoVariant(props);
  final title = label ?? appBarDemoTitle(variant);
  final size = variant == CoreAppBarVariant.dense ? ['      size: CoreComponentSize.sm,'] : const <String>[];

  return [
    'AppBar(',
    if (variant != CoreAppBarVariant.defaultVariant) '  variant: CoreAppBarVariant.${variant.name},',
    if (previewFlag(props, 'center')) '  centerTitle: true,',
    if (!previewFlag(props, 'divider')) '  showDivider: false,',
    if (previewFlag(props, 'elevated')) '  elevated: true,',
    if (variant == CoreAppBarVariant.prominent) ...[
      "  title: Text('$title'),",
      '  trailing: [',
      '    Button(',
      '      variant: CoreButtonVariant.ghost,',
      '      buttonStyle: CoreButtonStyle(',
      '        foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant),',
      '      ),',
      '      onPressed: showList,',
      "      child: Text('$appBarDemoTextAction'),",
      '    ),',
      '  ],',
    ] else ...[
      '  // 아이콘만 있는 버튼에는 이름을 붙입니다(접근성 절).',
      '  leading: [',
      '    Button(',
      '      variant: CoreButtonVariant.plain,',
      ...size,
      '      onPressed: goBack,',
      '      child: Icon(LucideIcons.arrowLeft),',
      '    ),',
      '  ],',
      "  title: Text('$title'),",
      '  trailing: [',
      '    Button(',
      '      variant: CoreButtonVariant.plain,',
      ...size,
      '      onPressed: openSettings,',
      '      child: Icon(LucideIcons.settings),',
      '    ),',
      '  ],',
    ],
    ')',
  ].join('\n');
}
