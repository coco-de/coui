/// Mask 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="mask/...">` 가 읽는다. 같은 이름의 Flutter 파일(`mask_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'mask_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _mask;

/// 장면 이름(`mask/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'mask/shapes': () => _row(
    [
      for (final shape in CoreMaskShape.values)
        _captioned(shape.name, Mask(shape: shape, child: _fill(page.maskGridSide))),
    ],
    gap: CoreSpace.space16,
  ),
  'mask/half': () => _row(
    [
      for (final half in CoreMaskHalf.values)
        _captioned(half.name, Mask(shape: CoreMaskShape.circle, half: half, child: _fill(page.maskDemoSide))),
    ],
    gap: CoreSpace.space24,
  ),
  'mask/related-avatar': () => Avatar(initials: 'KS'),
  'mask/related-card': () => Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
};

Component _mask(Map<String, String> props, String? label) =>
    Mask(shape: page.maskDemoShape(props), half: page.maskDemoHalf(props), child: _fill(page.maskDemoSide));

/// 모양이 드러나도록 색을 채운 정사각 면.
Component _fill(double side) => div(
  styles: Styles(
    raw: {
      'width': pinnedLengthCss(side),
      'height': pinnedLengthCss(side),
      'background-color': const CoreColor.token(CoreColors.primary).toValue(),
    },
  ),
  [],
);

Component _row(List<Component> children, {required double gap}) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-wrap': 'wrap',
      'justify-content': 'center',
      'gap': spaceCss(gap),
      'width': 'min(100%, ${pinnedLengthCss(page.maskDemoWidth)})',
    },
  ),
  children,
);

/// 아래에 이름을 단 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(
    raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space8)},
  ),
  [child, Text(caption).labelSmall.onSurfaceVariant],
);
