// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `avatar`, by variant.
String avatarCode(String? variant) {
  return switch (variant) {
    'chain' => _avatarChainExample,
    'diameter' => _avatarDiameterExample,
    'initials' => _avatarInitialsExample,
    'placeholder' => _avatarPlaceholderExample,
    'rounded' => _avatarRoundedExample,
    _ => _avatarDefaultExample,
  };
}

// avatar/avatar_chain_example.dart
const _avatarChainExample = '''
class AvatarChainExample extends StatelessWidget {
  const AvatarChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        const Avatar(initials: 'A').radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(ringColor/ringWidth)까지.
        const Avatar(initials: 'B').withStyle(
          const CoreAvatarStyle(
            backgroundColor: CoreColor.token(CoreColors.tertiaryContainer),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            ringColor: CoreColor.token(CoreColors.tertiary),
            ringWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}''';

// avatar/avatar_diameter_example.dart
const _avatarDiameterExample = '''
class AvatarDiameterExample extends StatelessWidget {
  const AvatarDiameterExample({super.key});

  @override
  Widget build(BuildContext context) {
    // 크기 단계에 없는 지름은 그 아바타에만 정한다.
    // 이니셜은 고른 크기 단계(lg)의 글자 크기를 그대로 쓴다.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Avatar(
          initials: 'A',
          size: CoreComponentSize.lg,
          avatarStyle: CoreAvatarStyle(diameter: CoreSize.size44),
        ),
        Gap.space12(),
        Avatar(
          initials: 'B',
          size: CoreComponentSize.lg,
          avatarStyle: CoreAvatarStyle(diameter: CoreSize.size56),
        ),
      ],
    );
  }
}''';

// avatar/avatar_initials_example.dart
const _avatarInitialsExample = '''
class AvatarInitialsExample extends StatefulWidget {
  const AvatarInitialsExample({super.key});

  @override
  State<AvatarInitialsExample> createState() => _AvatarInitialsExampleState();
}

class _AvatarInitialsExampleState extends State<AvatarInitialsExample> {
  @override
  Widget build(BuildContext context) {
    return const Avatar(
      initials: 'A',
    );
  }
}''';

// avatar/avatar_placeholder_example.dart
const _avatarPlaceholderExample = '''
class AvatarPlaceholderExample extends StatefulWidget {
  const AvatarPlaceholderExample({super.key});

  @override
  State<AvatarPlaceholderExample> createState() => _AvatarPlaceholderExampleState();
}

class _AvatarPlaceholderExampleState extends State<AvatarPlaceholderExample> {
  @override
  Widget build(BuildContext context) {
    return const Avatar();
  }
}''';

// avatar/avatar_rounded_example.dart
const _avatarRoundedExample = '''
class AvatarRoundedExample extends StatelessWidget {
  const AvatarRoundedExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Avatar(
      initials: 'A',
      shape: CoreAvatarShape.rounded,
    );
  }
}''';

// avatar/avatar_default_example.dart
const _avatarDefaultExample = '''
class AvatarDefaultExample extends StatefulWidget {
  const AvatarDefaultExample({super.key});

  @override
  State<AvatarDefaultExample> createState() => _AvatarDefaultExampleState();
}

class _AvatarDefaultExampleState extends State<AvatarDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const Avatar(
      initials: 'A',
    );
  }
}''';
