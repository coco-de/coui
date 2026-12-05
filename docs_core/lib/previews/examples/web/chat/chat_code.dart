// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `chat`, by variant.
String chatCode(String? variant) {
  return switch (variant) {
    'chain' => _chatChainExample,
    'neutral' => _chatNeutralExample,
    'plain' => _chatPlainExample,
    'tail-corner' => _chatTailCornerExample,
    'tail-top' => _chatTailTopExample,
    'primary' => _chatPrimaryExample,
    'secondary' => _chatSecondaryExample,
    'accent' => _chatAccentExample,
    'info' => _chatInfoExample,
    'success' => _chatSuccessExample,
    'warning' => _chatWarningExample,
    'error' => _chatErrorExample,
    _ => _chatDefaultExample,
  };
}

// chat/chat_chain_example.dart
const _chatChainExample = '''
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
}''';

// chat/chat_neutral_example.dart
const _chatNeutralExample = '''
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
}''';

// chat/chat_plain_example.dart
const _chatPlainExample = '''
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
}''';

// chat/chat_tail_corner_example.dart
const _chatTailCornerExample = '''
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
}''';

// chat/chat_tail_top_example.dart
const _chatTailTopExample = '''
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
}''';

// chat/chat_primary_example.dart
const _chatPrimaryExample = '''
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
}''';

// chat/chat_secondary_example.dart
const _chatSecondaryExample = '''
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
}''';

// chat/chat_accent_example.dart
const _chatAccentExample = '''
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
}''';

// chat/chat_info_example.dart
const _chatInfoExample = '''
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
}''';

// chat/chat_success_example.dart
const _chatSuccessExample = '''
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
}''';

// chat/chat_warning_example.dart
const _chatWarningExample = '''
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
}''';

// chat/chat_error_example.dart
const _chatErrorExample = '''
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
}''';

// chat/chat_default_example.dart
const _chatDefaultExample = '''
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
}''';
