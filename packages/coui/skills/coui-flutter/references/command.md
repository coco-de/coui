# Command

Command palette

- Package: `coui_flutter`
- Group: Control
- Documentation: https://coui.cocode.im/components/command
- Related: [Kbd](kbd.md), [Dialog](dialog.md), [TextField](text-field.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandDefaultExample extends StatefulWidget {
  const CommandDefaultExample({super.key});

  @override
  State<CommandDefaultExample> createState() => _CommandDefaultExampleState();
}

class _CommandDefaultExampleState extends State<CommandDefaultExample> {
  String _query = '';
  String? _scope;

  @override
  Widget build(BuildContext context) {
    return Command(
      query: _query,
      onQueryChanged: (q) => setState(() => _query = q),
      scopes: const [
        CoreCommandScope(value: 'actions', label: '작업'),
        CoreCommandScope(value: 'pages', label: '페이지'),
      ],
      scope: _scope,
      onScopeChanged: (next) => setState(() => _scope = next),
      onSelect: (_) {},
      groups: const [
        CoreCommandGroup(
          heading: '추천',
          scope: 'actions',
          items: [
            CoreCommandItem(
              value: 'calendar',
              label: '캘린더',
              icon: Icon(LucideIcons.calendar),
            ),
            CoreCommandItem(
              value: 'search',
              label: '이모지 검색',
              icon: Icon(LucideIcons.smile),
            ),
            CoreCommandItem(
              value: 'calculator',
              label: '계산기',
              icon: Icon(LucideIcons.calculator),
            ),
          ],
        ),
        CoreCommandGroup(
          heading: '설정',
          scope: 'pages',
          items: [
            CoreCommandItem(
              value: 'profile',
              label: '프로필',
              overline: '계정',
              icon: Icon(LucideIcons.user),
              shortcut: '⌘P',
            ),
            CoreCommandItem(
              value: 'billing',
              label: '결제',
              icon: Icon(LucideIcons.creditCard),
              shortcut: '⌘B',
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
import 'package:coui_flutter/coui_flutter.dart';

class CommandChainExample extends StatefulWidget {
  const CommandChainExample({super.key});

  @override
  State<CommandChainExample> createState() => _CommandChainExampleState();
}

class _CommandChainExampleState extends State<CommandChainExample> {
  String _query = '';

  static const List<CoreCommandGroup<Widget>> _groups = [
    CoreCommandGroup(
      heading: '추천',
      items: [
        CoreCommandItem(
          value: 'calendar',
          label: '캘린더',
          icon: Icon(LucideIcons.calendar),
        ),
        CoreCommandItem(
          value: 'search',
          label: '이모지 검색',
          icon: Icon(LucideIcons.smile),
        ),
        CoreCommandItem(
          value: 'calculator',
          label: '계산기',
          icon: Icon(LucideIcons.calculator),
        ),
      ],
    ),
    CoreCommandGroup(
      heading: '설정',
      items: [
        CoreCommandItem(
          value: 'profile',
          label: '프로필',
          icon: Icon(LucideIcons.user),
          shortcut: '⌘P',
        ),
        CoreCommandItem(
          value: 'billing',
          label: '결제',
          icon: Icon(LucideIcons.creditCard),
          shortcut: '⌘B',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Command(
          query: _query,
          onQueryChanged: (q) => setState(() => _query = q),
          onSelect: (_) {},
          groups: _groups,
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(searchPadding)까지 한 번에.
        Command(
          query: _query,
          onQueryChanged: (q) => setState(() => _query = q),
          onSelect: (_) {},
          groups: _groups,
        ).withStyle(
          const CoreCommandStyle(
            backgroundColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            itemBorderRadius: CoreBorderRadius.all(CoreRadius.radius8),
            searchPadding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
    );
  }
}
```

### `dialog`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandDialogExample extends StatefulWidget {
  const CommandDialogExample({super.key});

  @override
  State<CommandDialogExample> createState() => _CommandDialogExampleState();
}

class _CommandDialogExampleState extends State<CommandDialogExample> {
  bool _open = false;
  String _query = '';

  static const List<CoreCommandGroup<Widget>> _groups = [
    CoreCommandGroup(
      heading: '추천',
      items: [
        CoreCommandItem(
          value: 'calendar',
          label: '캘린더',
          icon: Icon(LucideIcons.calendar),
          keywords: ['date', 'schedule', '날짜', '일정'],
        ),
        CoreCommandItem(
          value: 'search',
          label: '이모지 검색',
          icon: Icon(LucideIcons.smile),
        ),
        CoreCommandItem(
          value: 'calculator',
          label: '계산기',
          icon: Icon(LucideIcons.calculator),
        ),
      ],
    ),
    CoreCommandGroup(
      heading: '설정',
      items: [
        CoreCommandItem(
          value: 'profile',
          label: '프로필',
          icon: Icon(LucideIcons.user),
          shortcut: '⌘P',
        ),
        CoreCommandItem(
          value: 'billing',
          label: '결제',
          icon: Icon(LucideIcons.creditCard),
          shortcut: '⌘B',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () => setState(() => _open = true),
          child: const Text('메뉴 열기'),
        ),
        Dialog(
          open: _open,
          onClose: () => setState(() => _open = false),
          dialogStyle: const CoreDialogStyle(
            panelPadding: CoreEdgeInsets.all(CoreSpace.space0),
            panelMaxWidth: CoreLayout.layout640,
          ),
          content: Command(
            presentation: CoreCommandPresentation.dialog,
            query: _query,
            onQueryChanged: (q) => setState(() => _query = q),
            onSelect: (_) => setState(() => _open = false),
            onDismiss: () => setState(() => _open = false),
            groups: _groups,
          ),
        ),
      ],
    );
  }
}
```

### `scrollable`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandScrollableExample extends StatefulWidget {
  const CommandScrollableExample({super.key});

  @override
  State<CommandScrollableExample> createState() => _CommandScrollableExampleState();
}

class _CommandScrollableExampleState extends State<CommandScrollableExample> {
  String _query = '';

  static final List<CoreCommandGroup<Widget>> _groups = [
    CoreCommandGroup(
      heading: '페이지',
      items: [
        for (var i = 1; i <= 24; i++) CoreCommandItem(value: 'page-$i', label: '페이지 $i'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Command(
      query: _query,
      onQueryChanged: (q) => setState(() => _query = q),
      onSelect: (_) {},
      groups: _groups,
    );
  }
}
```

### `empty`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandEmptyExample extends StatefulWidget {
  const CommandEmptyExample({super.key});

  @override
  State<CommandEmptyExample> createState() => _CommandEmptyExampleState();
}

class _CommandEmptyExampleState extends State<CommandEmptyExample> {
  String _query = 'zzz';

  @override
  Widget build(BuildContext context) {
    return Command(
      query: _query,
      onQueryChanged: (q) => setState(() => _query = q),
      onSelect: (_) {},
      groups: const [
        CoreCommandGroup(
          heading: '추천',
          items: [
            CoreCommandItem(value: 'calendar', label: '캘린더'),
            CoreCommandItem(value: 'search', label: '이모지 검색'),
            CoreCommandItem(value: 'calculator', label: '계산기'),
          ],
        ),
      ],
    );
  }
}
```
