# CoachMark

Card that points at one control and explains it

- Package: `coui_web`
- Group: Overlay
- Documentation: https://coui.cocode.im/components/coach-mark
- Related: [Popover](popover.md), [Tooltip](tooltip.md), [Dialog](dialog.md), [StepItem](step-item.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class CoachMarkDefaultExample extends StatelessComponent {
  const CoachMarkDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return CoachMark(
      stepLabel: '1 / 3',
      title: '템플릿 고르기',
      description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
      arrowSide: CoreCoachMarkArrowSide.top,
      leadingAction: Button(
        variant: CoreButtonVariant.ghost,
        size: CoreComponentSize.sm,
        onPressed: () {},
        child: const Text('건너뛰기'),
      ),
      trailingAction: Button(
        size: CoreComponentSize.sm,
        onPressed: () {},
        child: const Text('다음'),
      ),
      onDismiss: () {},
    );
  }
}
```

### `spotlight`

```dart
import 'dart:math' show Rectangle;
import 'package:coui_web/coui_web.dart';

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
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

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
```
