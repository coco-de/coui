import 'package:coui_web/coui_web.dart';

/// Demonstrates the `withStyle` chain — a quick way to override a
/// component's [CoreCoachMarkStyle] slot without constructing the component
/// from scratch.
class CoachMarkChainExample extends StatelessComponent {
  const CoachMarkChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const CoachMark(
          title: '템플릿 고르기',
          description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
          arrowSide: CoreCoachMarkArrowSide.top,
          arrowOffset: 40,
        )
        .contentPadding(const CoreEdgeInsets.all(CoreSpace.space16))
        .withStyle(
          const CoreCoachMarkStyle(
            panelStyle: CorePopupStyle(
              minWidth: CoreLayout.layout280,
              maxWidth: CoreLayout.layout280,
            ),
            titleStyle: CoreTextStyle(color: CoreColor.primary),
          ),
        );
  }
}
