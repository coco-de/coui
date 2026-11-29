/// ScrollViewInterceptor 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가 읽는다. 같은 이름의 Web
/// 파일(`scrollview_web.dart`)과 컴포넌트 · 속성 이름이 같아야 한다.
///
/// Flutter 의 ScrollViewInterceptor 는 누른 자리 아래의 스크롤 뷰에 스크롤
/// 이벤트를 보낸다. `ScrollArea` 를 바깥에서 감싸 상자 어디를 눌러도 시작하게
/// 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'scrollview_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _scrollViewInterceptor;

/// 장면 이름(`scrollview/<장면>`) → 장면. 이 페이지는 플레이그라운드만 그린다.
final Map<String, Widget Function()> demos = {};

Widget _scrollViewInterceptor(Map<String, String> props, String? label) => SizedBox(
  width: page.demoViewportWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Frame(
        child: ScrollViewInterceptor(
          enabled: page.demoEnabledOf(props),
          scrollViewInterceptorStyle: page.demoStyleOf(props),
          child: ScrollArea(
            scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: page.demoViewportHeight),
            child: _list(),
          ),
        ),
      ),
      const Gap.space8(),
      Text(page.demoEnabledCaption(props)).labelSmall.onSurfaceVariant,
      Text(page.demoTuningCaption(props)).labelSmall.onSurfaceVariant,
    ],
  ),
);

/// 테두리 친 상자 안에서 가장자리에 붙지 않는 세로 목록.
Widget _list() => Padding(
  padding: const EdgeInsets.all(CoreSpace.space12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CoreSpace.space8,
    children: [for (var i = 1; i <= page.demoRowCount; i += 1) Text(page.demoRowLabel(i)).bodyMedium],
  ),
);

/// 스크롤 영역의 경계를 보이는 테두리.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.resolve(const CoreColor.token(CoreColors.surface)).toValue(),
        border: Border.all(color: scheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue()),
        borderRadius: const BorderRadius.all(Radius.circular(CoreRadiusRole.control)),
      ),
      child: child,
    );
  }
}
