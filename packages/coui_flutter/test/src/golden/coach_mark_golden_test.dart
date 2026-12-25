import 'package:alchemist/alchemist.dart';
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden_test_app.dart';

// The card in both forms, the arrow on every side, and the spotlight that
// goes under it — in both brightnesses. Behaviour (hidden parts, reading
// order, focus) is pinned by the widget tests; these pin what it looks like.

void _noop() {
  // The goldens never press anything.
}

const _skip = Button(
  variant: CoreButtonVariant.ghost,
  size: CoreComponentSize.sm,
  onPressed: _noop,
  child: Text('건너뛰기'),
);

const _next = Button(
  size: CoreComponentSize.sm,
  onPressed: _noop,
  child: Text('다음'),
);

CoachMark _card({
  CoreCoachMarkArrowSide arrowSide = CoreCoachMarkArrowSide.none,
  bool expanded = true,
  String title = '템플릿 고르기',
}) {
  return CoachMark(
    stepLabel: '1 / 3',
    title: title,
    description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
    arrowSide: arrowSide,
    expanded: expanded,
    leadingAction: _skip,
    trailingAction: _next,
  );
}

const _target = Rect.fromLTWH(16, 16, 112, 40);

Widget _spotlight() {
  return SizedBox(
    width: 352,
    height: 300,
    child: Stack(
      children: [
        Positioned.fromRect(
          rect: _target,
          child: const Button(onPressed: _noop, child: Text('새로 만들기')),
        ),
        const Positioned.fill(child: CoachMarkSpotlight(target: _target)),
        Positioned(
          left: _target.left,
          top: _target.bottom + 8,
          child: CoachMark(
            stepLabel: '1 / 3',
            title: '여기서 시작합니다',
            description: '버튼을 눌러 첫 문서를 만들어 보세요.',
            arrowSide: CoreCoachMarkArrowSide.top,
            arrowOffset: _target.width / 2,
            trailingAction: _next,
          ),
        ),
      ],
    ),
  );
}

void main() {
  group('CoachMark Golden', () {
    for (final (name, preset) in [
      ('light', CoreThemePresets.light),
      ('dark', CoreThemePresets.dark),
    ]) {
      final theme = ThemeData.fromCore(preset);
      GoldenTestScenario scenario(
        String label,
        Widget child, {
        TextDirection textDirection = .ltr,
      }) => GoldenTestScenario(
        name: '$label ($name)',
        child: buildGoldenTestApp(
          child,
          theme: theme,
          textDirection: textDirection,
        ),
      );

      goldenTest(
        'card forms and arrow sides — $name',
        fileName: 'coach_mark_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          scenarioConstraints: const BoxConstraints(maxWidth: 400),
          children: [
            for (final side in CoreCoachMarkArrowSide.values)
              scenario('arrow ${side.name}', _card(arrowSide: side)),
            scenario(
              'arrow start, right to left',
              _card(arrowSide: .start),
              textDirection: .rtl,
            ),
            scenario(
              'collapsed',
              _card(arrowSide: .bottom, expanded: false),
            ),
            scenario(
              'collapsed, long title wraps',
              _card(
                arrowSide: .bottom,
                expanded: false,
                title: '수업에 쓸 교재를 골라 노트에 붙이고 학생에게 나눠 줄 준비하기',
              ),
            ),
            scenario('spotlight', _spotlight()),
          ],
        ),
      ).ignore();
    }
  });
}
