// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `swipe-actions`, by variant.
String swipeActionsCode(String? variant) {
  return switch (variant) {
    'chain' => _swipeActionsChainExample,
    'scope' => _swipeActionsScopeExample,
    _ => _swipeActionsDefaultExample,
  };
}

// swipe_actions/swipe_actions_chain_example.dart
const _swipeActionsChainExample = '''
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
}''';

// swipe_actions/swipe_actions_scope_example.dart
const _swipeActionsScopeExample = r'''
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
}''';

// swipe_actions/swipe_actions_default_example.dart
const _swipeActionsDefaultExample = '''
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
}''';
