# SwipeActions

List row that reveals actions when swiped sideways

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/swipe-actions
- Related: [Basic](basic.md), [Button](button.md), [Listing](listing.md), [Gap](gap.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class SwipeActionsDefaultExample extends StatelessComponent {
  const SwipeActionsDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return SwipeActions(
      trailingActions: [
        CoreSwipeAction(
          label: '보관',
          icon: const Icon(LucideIcons.archive),
          onPressed: () => print('Archived'),
        ),
        CoreSwipeAction(
          label: '삭제',
          icon: const Icon(LucideIcons.trash2),
          variant: CoreSwipeActionVariant.destructive,
          onPressed: () => print('Deleted'),
        ),
      ],
      child: Basic(
        leading: const Icon(LucideIcons.mail),
        title: Text('주간 보고서'),
        subtitle: Text('이번 주 진행 상황을 정리했어요'),
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class SwipeActionsChainExample extends StatelessComponent {
  const SwipeActionsChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return SwipeActions(
      trailingActions: [
        CoreSwipeAction(
          label: '보관',
          icon: const Icon(LucideIcons.archive),
          onPressed: () => print('Archived'),
        ),
        CoreSwipeAction(
          label: '삭제',
          icon: const Icon(LucideIcons.trash2),
          variant: CoreSwipeActionVariant.destructive,
          onPressed: () => print('Deleted'),
        ),
      ],
      child: Basic(
        leading: const Icon(LucideIcons.mail),
        title: Text('주간 보고서'),
        subtitle: Text('이번 주 진행 상황을 정리했어요'),
      ),
    ).withStyle(
      const CoreSwipeActionsStyle(
        platterColor: CoreColor.token(CoreColors.surfaceContainer),
        fullSwipeScale: 1.08,
      ),
    );
  }
}
```

### `scope`

```dart
import 'package:coui_web/coui_web.dart';

class SwipeActionsScopeExample extends StatelessComponent {
  const SwipeActionsScopeExample({super.key});

  @override
  Component build(BuildContext context) {
    SwipeActions row(String title, String subtitle) {
      return SwipeActions(
        leadingActions: [
          CoreSwipeAction(
            label: '고정',
            icon: const Icon(LucideIcons.pin),
            onPressed: () => print('Pinned $title'),
          ),
        ],
        trailingActions: [
          CoreSwipeAction(
            label: '보관',
            icon: const Icon(LucideIcons.archive),
            onPressed: () => print('Archived $title'),
          ),
          CoreSwipeAction(
            label: '삭제',
            icon: const Icon(LucideIcons.trash2),
            variant: CoreSwipeActionVariant.destructive,
            onPressed: () => print('Deleted $title'),
          ),
        ],
        child: Basic(
          leading: const Icon(LucideIcons.mail),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
      );
    }

    return SwipeActionScope(
      child: div(
        [
          row('주간 보고서', '이번 주 진행 상황을 정리했어요'),
          const Divider(),
          row('디자인 리뷰 초대', '내일 오후 2시, 3층 회의실'),
        ],
        classes: 'flex flex-col',
      ),
    );
  }
}
```
