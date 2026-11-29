/// OutlinedContainer 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 플레이그라운드가, 장면은
/// `<Preview demo="outlined-container/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`outlined_container_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야
/// 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'outlined_container_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _outlinedContainer;

/// 장면 이름(`outlined-container/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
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
  'outlined-container/related-card': () => SizedBox(
    width: kOutlinedContainerCardWidth,
    child: Card(
      variant: CoreCardVariant.outlined,
      cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
      header: const Text(kOutlinedContainerCardHeader),
      body: const Text(kOutlinedContainerCardBody).bodySmall.onSurfaceVariant,
    ),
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

Widget _outlinedContainer(Map<String, String> props, String? label) => OutlinedContainer(
  containerStyle: outlinedContainerPreviewStyle(props),
  child: _text(label ?? kOutlinedContainerLabel, filled: outlinedContainerPreviewFilled(props)),
);

/// 상자 안 글자. `primaryContainer` 로 채운 상자는 글자 색도 맞춘다.
Widget _text(String text, {required bool filled}) =>
    filled ? Text(text).bodyMedium.onPrimaryContainer : Text(text).bodyMedium;

/// 상자를 가로로 늘어놓고, 폭이 모자라면 줄을 바꾼다. [gap] 은 logical px.
Widget _wrap(double gap, List<Widget> children) => Wrap(
  alignment: WrapAlignment.center,
  crossAxisAlignment: WrapCrossAlignment.center,
  spacing: gap,
  runSpacing: gap,
  children: children,
);

/// 상자를 세로로 쌓는다. 자식 사이 간격은 `Gap` 이 둔다.
Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: children,
);
