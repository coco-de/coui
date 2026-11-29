/// Breakpoint 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="breakpoint/...">` 가 읽는다. 같은 이름의 Web 파일(`breakpoint_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'breakpoint_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _breakpoint;

/// 장면 이름(`breakpoint/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'breakpoint/related-media-query': () => const SizedBox(
    width: 200,
    child: MediaQueryVisibility(minWidth: 120, alternateChild: Text('좁음'), child: Text('120 이상인 자리')),
  ),
};

Widget _breakpoint(Map<String, String> props, String? label) {
  final result = page.breakpointDemoResult(props);

  return _readout([
    ('폭', '${page.breakpointDemoScreen(props).toInt()}'),
    ('breakpoint', result.breakpoint.name),
    ('tier', result.tier.name),
  ]);
}

/// 이름과 값을 한 줄씩 보인다.
Widget _readout(List<(String, String)> rows) => SizedBox(
  width: page.breakpointDemoWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space8,
    children: [
      for (final (name, value) in rows)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(name).bodySmall.onSurfaceVariant, Text(value).labelLarge.onSurface],
        ),
    ],
  ),
);
