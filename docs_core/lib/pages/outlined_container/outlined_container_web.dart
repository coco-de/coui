/// OutlinedContainer 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은
/// `<Preview demo="outlined-container/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`outlined_container_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// 구조(`<Anatomy>`) 장면은 `OutlinedContainer` 를 감싸지 않고 그대로
/// 돌려준다 — 첫 요소가 `container` 부분이 된다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'outlined_container_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _outlinedContainer;

/// 장면 이름(`outlined-container/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'outlined-container/anatomy': () => OutlinedContainer(
    containerStyle: const CoreOutlinedContainerStyle(padding: CoreEdgeInsets.all(CoreSpace.space24)),
    child: Text(kOutlinedContainerLabel).bodyMedium,
  ),
  'outlined-container/borders': () => _wrap(CoreSpace.space16, [
    for (final borderStyle in CoreOutlinedContainerBorderStyle.values)
      OutlinedContainer(
        containerStyle: outlinedContainerBorderSceneStyle(borderStyle),
        child: _text(borderStyle.name, filled: borderStyle == CoreOutlinedContainerBorderStyle.none),
      ),
  ]),
  'outlined-container/elevations': () => _wrap(CoreSpace.space24, [
    for (final elevation in CoreOutlinedContainerElevation.values)
      OutlinedContainer(
        containerStyle: outlinedContainerElevationSceneStyle(elevation),
        child: Text(elevation.name).bodyMedium,
      ),
  ]),
  'outlined-container/chain': () => _column([
    OutlinedContainer(
      containerStyle: const CoreOutlinedContainerStyle(padding: kOutlinedContainerScenePadding),
      child: Text(kOutlinedContainerLabel).bodyMedium.onPrimary,
    ).radius8.primary,
    const Gap.space12(),
    OutlinedContainer(child: Text(kOutlinedContainerCustomLabel).bodyMedium)
        .contentPadding(const CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24, vertical: CoreSpace.space8))
        .borderColor(const CoreColor.token(CoreColors.tertiary))
        .borderWidth(CoreStrokeWidth.stroke2),
  ]),
  'outlined-container/related-card': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(kOutlinedContainerCardWidth)})'}),
    [
      Card(
        variant: CoreCardVariant.outlined,
        cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
        header: const Text(kOutlinedContainerCardHeader),
        body: const Text(kOutlinedContainerCardBody).bodySmall.onSurfaceVariant,
      ),
    ],
  ),
  'outlined-container/related-focus-outline': () => FocusOutline(
    focused: true,
    focusOutlineStyle: const CoreFocusOutlineStyle(borderRadius: CoreOutlinedContainerStyle.defaultBorderRadius),
    child: OutlinedContainer(
      containerStyle: const CoreOutlinedContainerStyle(padding: kOutlinedContainerScenePadding),
      child: Text(kOutlinedContainerFocusLabel).bodyMedium,
    ),
  ),
};

Component _outlinedContainer(Map<String, String> props, String? label) => OutlinedContainer(
  containerStyle: outlinedContainerPreviewStyle(props),
  child: _text(label ?? kOutlinedContainerLabel, filled: outlinedContainerPreviewFilled(props)),
);

/// 상자 안 글자. `primaryContainer` 로 채운 상자는 글자 색도 맞춘다.
Component _text(String text, {required bool filled}) =>
    filled ? Text(text).bodyMedium.onPrimaryContainer : Text(text).bodyMedium;

/// 상자를 가로로 늘어놓고, 폭이 모자라면 줄을 바꾼다. [gap] 은 logical px.
Component _wrap(double gap, List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-wrap': 'wrap',
      'justify-content': 'center',
      'align-items': 'center',
      'gap': pinnedLengthCss(gap),
      'max-width': '100%',
    },
  ),
  children,
);

/// 상자를 세로로 쌓는다. 자식 사이 간격은 `Gap` 이 둔다.
Component _column(List<Component> children) => div(
  styles: const Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'flex-start'}),
  children,
);
