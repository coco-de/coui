import 'package:coui_flutter/coui_flutter.dart';

/// A CoachMark over a CoachMarkSpotlight — everything but the button is dimmed.
class CoachMarkSpotlightExample extends StatelessWidget {
  const CoachMarkSpotlightExample({super.key});

  // 실제 화면에서는 대상의 RenderBox 에서 잽니다.
  static const _target = Rect.fromLTWH(16, 16, 112, 40);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 352,
      height: 260,
      child: Stacks(
        children: [
          Position(
            left: _target.left,
            top: _target.top,
            width: _target.width,
            height: _target.height,
            child: Button(onPressed: () {}, child: const Text('새로 만들기')),
          ),
          const Position.fill(child: CoachMarkSpotlight(target: _target)),
          Position(
            left: _target.left,
            top: _target.bottom + 8,
            child: CoachMark(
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
          ),
        ],
      ),
    );
  }
}
