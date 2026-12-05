// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `button`, by variant.
String buttonCode(String? variant) {
  return switch (variant) {
    'chain' => _buttonChainExample,
    'primary' => _buttonPrimaryExample,
    'secondary' => _buttonSecondaryExample,
    'tonal' => _buttonTonalExample,
    'outline' => _buttonOutlineExample,
    'ghost' => _buttonGhostExample,
    'destructive' => _buttonDestructiveExample,
    'plain' => _buttonPlainExample,
    'card' => _buttonCardExample,
    'cast-motion' => _buttonCastMotionExample,
    _ => _buttonPrimaryExample,
  };
}

// button/button_chain_example.dart
const _buttonChainExample = '''
class ButtonChainExample extends StatelessWidget {
  const ButtonChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('기본').lineLimit(1).ellipsis,
        ).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // 여러 속성을 한 스타일로 지정합니다.
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('직접 지정').lineLimit(1).ellipsis,
        ).withStyle(
          const CoreButtonStyle(
            backgroundColor: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
    );
  }
}''';

// button/button_primary_example.dart
const _buttonPrimaryExample = '''
class ButtonPrimaryExample extends StatefulWidget {
  const ButtonPrimaryExample({super.key});

  @override
  State<ButtonPrimaryExample> createState() => _ButtonPrimaryExampleState();
}

class _ButtonPrimaryExampleState extends State<ButtonPrimaryExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.primary,
      onPressed: () {},
      child: Text('기본').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_secondary_example.dart
const _buttonSecondaryExample = '''
class ButtonSecondaryExample extends StatefulWidget {
  const ButtonSecondaryExample({super.key});

  @override
  State<ButtonSecondaryExample> createState() => _ButtonSecondaryExampleState();
}

class _ButtonSecondaryExampleState extends State<ButtonSecondaryExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.secondary,
      onPressed: () {},
      child: Text('보조').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_tonal_example.dart
const _buttonTonalExample = '''
class ButtonTonalExample extends StatefulWidget {
  const ButtonTonalExample({super.key});

  @override
  State<ButtonTonalExample> createState() => _ButtonTonalExampleState();
}

class _ButtonTonalExampleState extends State<ButtonTonalExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.tonal,
      onPressed: () {},
      child: Text('톤').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_outline_example.dart
const _buttonOutlineExample = '''
class ButtonOutlineExample extends StatefulWidget {
  const ButtonOutlineExample({super.key});

  @override
  State<ButtonOutlineExample> createState() => _ButtonOutlineExampleState();
}

class _ButtonOutlineExampleState extends State<ButtonOutlineExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.outline,
      onPressed: () {},
      child: Text('외곽선').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_ghost_example.dart
const _buttonGhostExample = '''
class ButtonGhostExample extends StatefulWidget {
  const ButtonGhostExample({super.key});

  @override
  State<ButtonGhostExample> createState() => _ButtonGhostExampleState();
}

class _ButtonGhostExampleState extends State<ButtonGhostExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.ghost,
      onPressed: () {},
      child: Text('고스트').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_destructive_example.dart
const _buttonDestructiveExample = '''
class ButtonDestructiveExample extends StatefulWidget {
  const ButtonDestructiveExample({super.key});

  @override
  State<ButtonDestructiveExample> createState() => _ButtonDestructiveExampleState();
}

class _ButtonDestructiveExampleState extends State<ButtonDestructiveExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.destructive,
      onPressed: () {},
      child: Text('삭제').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_plain_example.dart
const _buttonPlainExample = '''
class ButtonPlainExample extends StatefulWidget {
  const ButtonPlainExample({super.key});

  @override
  State<ButtonPlainExample> createState() => _ButtonPlainExampleState();
}

class _ButtonPlainExampleState extends State<ButtonPlainExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.plain,
      onPressed: () {},
      child: Text('플레인').lineLimit(1).ellipsis,
    );
  }
}''';

// button/button_card_example.dart
const _buttonCardExample = '''
class ButtonCardExample extends StatefulWidget {
  const ButtonCardExample({super.key});

  @override
  State<ButtonCardExample> createState() => _ButtonCardExampleState();
}

class _ButtonCardExampleState extends State<ButtonCardExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.outline,
      onPressed: () {},
      child: Text('카드').lineLimit(1).ellipsis,
    ).withStyle(
      const CoreButtonStyle(
        borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
      ),
    );
  }
}''';

// button/button_cast_motion_example.dart
const _buttonCastMotionExample = '''
class ButtonCastMotionExample extends StatefulWidget {
  const ButtonCastMotionExample({super.key});

  @override
  State<ButtonCastMotionExample> createState() => _ButtonCastMotionExampleState();
}

class _ButtonCastMotionExampleState extends State<ButtonCastMotionExample> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Button(
          variant: CoreButtonVariant.primary,
          buttonStyle: const CoreButtonStyle(
            castMotion: CoreCastMotion.defaultMotion,
          ),
          onPressed: () {},
          child: Text('기본').lineLimit(1).ellipsis,
        ),
        const Gap.space12(),
        Button(
          variant: CoreButtonVariant.primary,
          buttonStyle: const CoreButtonStyle(
            castMotion: CoreCastMotion.noShadow,
          ),
          onPressed: () {},
          child: Text('그림자 없음').lineLimit(1).ellipsis,
        ),
        const Gap.space12(),
        Button(
          variant: CoreButtonVariant.primary,
          buttonStyle: const CoreButtonStyle(castMotion: CoreCastMotion.reverse),
          onPressed: () {},
          child: Text('반대로').lineLimit(1).ellipsis,
        ),
      ],
    );
  }
}''';
