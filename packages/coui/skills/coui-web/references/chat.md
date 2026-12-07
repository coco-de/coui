# Chat

Chat bubbles

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/chat
- Related: [Avatar](avatar.md), [Loading](loading.md), [TextField](text-field.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class ChatDefaultExample extends StatelessComponent {
  const ChatDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Chat(
          avatar: Avatar(initials: 'C'),
          header: const Text('이코드'),
          bubble: const ChatBubble(
            child: Text('오늘 점심 뭐 먹을까요?'),
          ),
          footer: const Text('오전 11:30'),
        ),
        const Gap.space12(),
        const Chat(
          alignment: CoreChatAlignment.end,
          bubble: ChatBubble(
            child: Text('회사 앞 국숫집 어때요?'),
          ),
          footer: Text('오전 11:31'),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class ChatChainExample extends StatelessComponent {
  const ChatChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Chat(
          avatar: Avatar(initials: 'C'),
          header: const Text('이코드'),
          bubble: const ChatBubble(
            child: Text('오늘 점심 뭐 먹을까요?'),
          ),
          footer: const Text('오전 11:30'),
        ).withStyle(
          const CoreChatStyle(
            avatarSpacing: CoreSpace.space16,
            groupSpacing: CoreSpace.space4,
            headerTextStyle: CoreTextStyle.token(
              CoreTextStyles.labelLarge,
              color: CoreColor.token(CoreColors.primary),
            ),
            footerTextStyle: CoreTextStyle.token(
              CoreTextStyles.labelSmall,
              color: CoreColor.token(CoreColors.onSurfaceVariant),
            ),
          ),
        ),
        const Gap.space12(),
        const Chat(
          alignment: CoreChatAlignment.end,
          bubble: ChatBubble(
            child: Text('회사 앞 국숫집 어때요?'),
          ),
          footer: Text('오전 11:31'),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `neutral`

```dart
import 'package:coui_web/coui_web.dart';

class ChatNeutralExample extends StatelessComponent {
  const ChatNeutralExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.neutral,
        child: Text('중립 말풍선'),
      ),
    );
  }
}
```

### `plain`

```dart
import 'package:coui_web/coui_web.dart';

class ChatPlainExample extends StatelessComponent {
  const ChatPlainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const Chat(
          alignment: CoreChatAlignment.end,
          bubble: ChatBubble(
            child: Text('이번 주말에 뭐 해요?'),
          ),
        ),
        const Gap.space12(),
        const Chat(
          bubble: ChatBubble(
            variant: CoreChatBubbleVariant.plain,
            child: Text('등산 가려고요. 같이 갈래요?'),
          ),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `tail-corner`

```dart
import 'package:coui_web/coui_web.dart';

class ChatTailCornerExample extends StatelessComponent {
  const ChatTailCornerExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Chat(
          avatar: Avatar(initials: 'C'),
          bubble: const ChatBubble(
            chatBubbleStyle: CoreChatBubbleStyle(
              tailEdge: CoreChatBubbleTailEdge.top,
              tailCornerRadius: CoreRadius.radius6,
            ),
            child: Text('오후 3시 픽업은 그대로인가요?'),
          ),
          footer: const Text('오후 2:10'),
        ),
        const Gap.space12(),
        const Chat(
          alignment: CoreChatAlignment.end,
          bubble: ChatBubble(
            tail: false,
            chatBubbleStyle: CoreChatBubbleStyle(
              tailEdge: CoreChatBubbleTailEdge.top,
              tailCornerRadius: CoreRadius.radius6,
            ),
            child: Text('네, 역에서 봬요.'),
          ),
          footer: Text('오후 2:14'),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `tail-top`

```dart
import 'package:coui_web/coui_web.dart';

class ChatTailTopExample extends StatelessComponent {
  const ChatTailTopExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const Chat(
          header: Text('박코드'),
          bubble: ChatBubble(
            tail: true,
            chatBubbleStyle: CoreChatBubbleStyle(
              tailEdge: CoreChatBubbleTailEdge.top,
            ),
            child: Text('방금 출발했어요. 10분 뒤에 도착해요.'),
          ),
        ),
        const Gap.space12(),
        const Chat(
          alignment: CoreChatAlignment.end,
          bubble: ChatBubble(
            alignment: CoreChatAlignment.end,
            variant: CoreChatBubbleVariant.primary,
            tail: true,
            chatBubbleStyle: CoreChatBubbleStyle(
              tailEdge: CoreChatBubbleTailEdge.top,
            ),
            child: Text('천천히 와요!'),
          ),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `primary`

```dart
import 'package:coui_web/coui_web.dart';

class ChatPrimaryExample extends StatelessComponent {
  const ChatPrimaryExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.primary,
        child: Text('기본 말풍선'),
      ),
    );
  }
}
```

### `secondary`

```dart
import 'package:coui_web/coui_web.dart';

class ChatSecondaryExample extends StatelessComponent {
  const ChatSecondaryExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.secondary,
        child: Text('보조 말풍선'),
      ),
    );
  }
}
```

### `accent`

```dart
import 'package:coui_web/coui_web.dart';

class ChatAccentExample extends StatelessComponent {
  const ChatAccentExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.accent,
        child: Text('강조 말풍선'),
      ),
    );
  }
}
```

### `info`

```dart
import 'package:coui_web/coui_web.dart';

class ChatInfoExample extends StatelessComponent {
  const ChatInfoExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.info,
        child: Text('정보 말풍선'),
      ),
    );
  }
}
```

### `success`

```dart
import 'package:coui_web/coui_web.dart';

class ChatSuccessExample extends StatelessComponent {
  const ChatSuccessExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.success,
        child: Text('성공 말풍선'),
      ),
    );
  }
}
```

### `warning`

```dart
import 'package:coui_web/coui_web.dart';

class ChatWarningExample extends StatelessComponent {
  const ChatWarningExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.warning,
        child: Text('경고 말풍선'),
      ),
    );
  }
}
```

### `error`

```dart
import 'package:coui_web/coui_web.dart';

class ChatErrorExample extends StatelessComponent {
  const ChatErrorExample({super.key});

  @override
  Component build(BuildContext context) {
    return Chat(
      bubble: ChatBubble(
        variant: CoreChatBubbleVariant.error,
        child: Text('오류 말풍선'),
      ),
    );
  }
}
```
