import 'dart:math' show Rectangle;

import 'package:coui_web/coui_web.dart';

/// A CoachMark over a CoachMarkSpotlight — everything but the button is dimmed.
class CoachMarkSpotlightExample extends StatelessComponent {
  const CoachMarkSpotlightExample({super.key});

  // 실제 화면에서는 대상의 getBoundingClientRect() 로 잽니다.
  static const _target = Rectangle<double>(16, 16, 112, 40);

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'relative',
      styles: Styles(raw: {'width': '352px', 'height': '260px'}),
      [
        Button(
          onPressed: () {},
          css: Styles(
            raw: {
              'position': 'absolute',
              'left': '${_target.left}px',
              'top': '${_target.top}px',
              'width': '${_target.width}px',
              'height': '${_target.height}px',
            },
          ),
          child: const Text('새로 만들기'),
        ),
        const CoachMarkSpotlight(target: _target),
        div(
          classes: 'absolute',
          styles: Styles(
            raw: {
              'left': '${_target.left}px',
              'top': '${_target.bottom + 8}px',
            },
          ),
          [
            CoachMark(
              stepLabel: '1 / 3',
              title: '여기서 시작합니다',
              description: '버튼을 눌러 첫 문서를 만들어 보세요.',
              arrowSide: CoreCoachMarkArrowSide.top,
              arrowOffset: _target.width / 2,
              trailingAction: Button(
                size: CoreComponentSize.sm,
                onPressed: () {},
                child: const Text('다음'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
