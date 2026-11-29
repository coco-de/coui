/// Basic 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="basic/...">` 가 읽는다. 같은 이름의 Web 파일(`basic_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'basic_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _basic;

/// 장면 이름(`basic/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'basic/anatomy': () => _sized(
    Basic(
      leading: const Icon(LucideIcons.user),
      title: const Text(page.basicDemoTitle),
      subtitle: const Text(page.basicDemoSubtitle),
      content: const Text(page.basicDemoContent),
      trailingText: const Text(page.basicDemoValue),
    ),
  ),
  'basic/end': () => _captionedStack([
    for (final end in page.BasicDemoEnd.values) (end.name, _sample(end: end, subtitle: false)),
  ]),
  'basic/list': () => _sized(
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _listRow(LucideIcons.user, '프로필'),
        const Divider(),
        _listRow(LucideIcons.bell, '알림'),
        const Divider(),
        _listRow(LucideIcons.lock, '보안'),
      ],
    ),
  ),
  'basic/align': () => _captionedStack([
    ('leadingAlignment: center (기본)', _aligned(CoreBasicAlignment.center)),
    ('leadingAlignment: topStart', _aligned(CoreBasicAlignment.topStart)),
  ]),
  'basic/related-listing': () => const SizedBox(
    width: 200,
    child: ListRow(children: [Text('알림'), Text('켜짐')]),
  ),
  'basic/related-card': () => const SizedBox(
    width: 180,
    child: Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
  ),
};

Widget _basic(Map<String, String> props, String? label) => _sized(
  _sample(
    title: label,
    end: page.basicDemoEnd(props),
    leading: previewFlag(props, 'leading'),
    subtitle: previewFlag(props, 'subtitle'),
    content: previewFlag(props, 'content'),
  ),
);

Basic _sample({
  String? title,
  page.BasicDemoEnd end = page.BasicDemoEnd.chevron,
  bool leading = true,
  bool subtitle = true,
  bool content = false,
}) => Basic(
  leading: leading ? const Icon(LucideIcons.user) : null,
  title: Text(title ?? page.basicDemoTitle),
  subtitle: subtitle ? const Text(page.basicDemoSubtitle) : null,
  content: content ? const Text(page.basicDemoContent) : null,
  trailingText: end == page.BasicDemoEnd.value ? const Text(page.basicDemoValue) : null,
  trailing: end == page.BasicDemoEnd.button
      ? Button(
          variant: CoreButtonVariant.secondary,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Text(page.basicDemoAction),
        )
      : null,
  showTrailingIcon: end != page.BasicDemoEnd.none,
);

Widget _listRow(IconName icon, String title) => Basic(
  leading: Icon(icon),
  title: Text(title),
).contentPadding(const CoreEdgeInsets.symmetric(vertical: CoreSpace.space12));

/// 본문이 아이콘보다 높은 줄.
Widget _aligned(CoreBasicAlignment alignment) => Basic(
  leading: const Icon(LucideIcons.user),
  title: const Text(page.basicDemoTitle),
  subtitle: const Text(page.basicDemoSubtitle),
  content: const Text(page.basicDemoContent),
  showTrailingIcon: false,
  basicStyle: CoreBasicStyle(leadingAlignment: alignment),
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.basicDemoWidth, child: child);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Widget _captionedStack(List<(String, Widget)> entries) => _sized(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space24,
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
