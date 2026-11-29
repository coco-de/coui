/// OverflowMarquee 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="overflow-marquee/...">` 가 읽는다. 같은 이름의 Web 파일(`overflow_marquee_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'overflow_marquee_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _overflowMarquee;

/// 장면 이름(`overflow-marquee/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'overflow-marquee/fit': () => const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space24,
    children: [
      _Captioned(
        caption: '폭 안에 들어오면 멈춰 있음',
        child: OverflowMarquee(child: Text(page.overflowMarqueeDemoShort)),
      ),
      _Captioned(
        caption: '폭을 넘으면 왕복',
        child: OverflowMarquee(child: Text(page.overflowMarqueeDemoText)),
      ),
    ],
  ),
};

Widget _overflowMarquee(Map<String, String> props, String? label) {
  final direction = page.overflowMarqueeDemoDirection(props);
  final vertical = direction == CoreAxis.vertical;

  return SizedBox(
    width: page.overflowMarqueeDemoWidth,
    height: vertical ? page.overflowMarqueeDemoHeight : null,
    child: OverflowMarquee(
      direction: direction,
      pauseOnHover: previewFlag(props, 'pauseOnHover'),
      child: vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final line in page.overflowMarqueeDemoLines) Text(line).bodyMedium.onSurface],
            )
          : Text(label ?? page.overflowMarqueeDemoText).bodyMedium.onSurface,
    ),
  );
}

/// 위에 설명을 단, 폭을 정한 조각.
class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: page.overflowMarqueeDemoWidth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CoreSpace.space8,
      children: [Text(caption).labelSmall.onSurfaceVariant, child],
    ),
  );
}
