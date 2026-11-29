/// Mask 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="mask/...">` 가 읽는다. 같은 이름의 Web 파일(`mask_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'mask_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _mask;

/// 장면 이름(`mask/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'mask/shapes': () => SizedBox(
    width: page.maskDemoWidth,
    child: Wrap(
      spacing: CoreSpace.space16,
      runSpacing: CoreSpace.space16,
      alignment: WrapAlignment.center,
      children: [
        for (final shape in CoreMaskShape.values)
          _captioned(shape.name, Mask(shape: shape, child: _fill(page.maskGridSide))),
      ],
    ),
  ),
  'mask/half': () => Wrap(
    spacing: CoreSpace.space24,
    runSpacing: CoreSpace.space16,
    children: [
      for (final half in CoreMaskHalf.values)
        _captioned(half.name, Mask(shape: CoreMaskShape.circle, half: half, child: _fill(page.maskDemoSide))),
    ],
  ),
  'mask/related-avatar': () => const Avatar(initials: 'KS'),
  'mask/related-card': () => const SizedBox(
    width: 180,
    child: Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
  ),
};

Widget _mask(Map<String, String> props, String? label) =>
    Mask(shape: page.maskDemoShape(props), half: page.maskDemoHalf(props), child: _fill(page.maskDemoSide));

/// 모양이 드러나도록 색을 채운 정사각 면.
Widget _fill(double side) => Builder(
  builder: (context) => ColoredBox(
    color: Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.primary)).toValue(),
    child: SizedBox(width: side, height: side),
  ),
);

/// 아래에 이름을 단 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: CoreSpace.space8,
  children: [child, Text(caption).labelSmall.onSurfaceVariant],
);
