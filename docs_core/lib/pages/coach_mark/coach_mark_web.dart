/// CoachMark 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="coach-mark/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Flutter 파일
/// (`coach_mark_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// `CoachMark` 는 스스로 떠오르지 않으므로 무대에 실제 카드를 그대로 놓는다.
library;

import 'dart:math' show Rectangle;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'coach_mark_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _coachMark;

/// 장면 이름(`coach-mark/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'coach-mark/anatomy': () => _card(),
  'coach-mark/sides': () => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'align-items': 'center',
        'gap': spaceCss(CoreSpace.space24),
      },
    ),
    [
      for (final side in page.demoSides) CoachMark(title: side.name, description: page.demoBody, arrowSide: side),
    ],
  ),
  'coach-mark/collapsed': () => _card(expanded: false),
  'coach-mark/spotlight': () => _stage(),
  'coach-mark/do-one-thing': () => _card(),
  'coach-mark/dont-many': () => const CoachMark(
    title: page.demoDontTitle,
    description: page.demoDontBody,
    arrowSide: CoreCoachMarkArrowSide.top,
  ),
};

Component _coachMark(Map<String, String> props, String? label) => CoachMark(
  stepLabel: page.demoStepOf(props),
  title: page.demoTitle,
  description: page.demoBodyOf(props),
  expanded: page.demoExpandedOf(props),
  arrowSide: page.demoSideOf(props),
  arrowOffset: page.demoOffsetOf(props),
  leadingAction: page.demoHasSkip(props) ? _skip() : null,
  trailingAction: _next(),
);

Component _card({double? arrowOffset, bool expanded = true}) => CoachMark(
  stepLabel: page.demoStep,
  title: page.demoTitle,
  description: page.demoBody,
  expanded: expanded,
  arrowSide: CoreCoachMarkArrowSide.top,
  arrowOffset: arrowOffset,
  leadingAction: _skip(),
  trailingAction: _next(),
);

Component _skip() => Button(
  variant: CoreButtonVariant.ghost,
  size: CoreComponentSize.sm,
  onPressed: () {},
  child: const Text(page.demoSkip),
);

Component _next() => Button(size: CoreComponentSize.sm, onPressed: () {}, child: const Text(page.demoNext));

/// 화면 하나를 흉내 낸 상자 — 버튼만 밝게 남기고 그 아래에 카드를 놓는다.
Component _stage() {
  const target = Rectangle<double>(
    page.demoTargetInset,
    page.demoTargetInset,
    page.demoTargetWidth,
    page.demoTargetHeight,
  );
  return div(
    styles: Styles(
      raw: {
        'position': 'relative',
        'width': pinnedLengthCss(page.demoStageWidth),
        'height': pinnedLengthCss(page.demoStageHeight),
      },
    ),
    [
      Button(
        onPressed: () {},
        css: Styles(
          raw: {
            'position': 'absolute',
            'left': pinnedLengthCss(target.left),
            'top': pinnedLengthCss(target.top),
            'width': pinnedLengthCss(target.width),
            'height': pinnedLengthCss(target.height),
          },
        ),
        child: const Text(page.demoTarget),
      ),
      const CoachMarkSpotlight(target: target),
      div(
        styles: Styles(
          raw: {
            'position': 'absolute',
            'left': pinnedLengthCss(target.left),
            'top': pinnedLengthCss(target.bottom + CoreSpace.space8),
          },
        ),
        [_card(arrowOffset: target.width / 2)],
      ),
    ],
  );
}
