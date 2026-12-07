// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `join`, by variant.
String joinCode(String? variant) {
  return switch (variant) {
    'chain' => _joinChainExample,
    'input' => _joinInputExample,
    'vertical' => _joinVerticalExample,
    _ => _joinDefaultExample,
  };
}

// join/join_chain_example.dart
const _joinChainExample = '''
class JoinChainExample extends StatelessComponent {
  const JoinChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Join(
          children: [
            Button(
              variant: CoreButtonVariant.outline,
              onPressed: () {},
              child: Text('1'),
            ),
            Button(
              variant: CoreButtonVariant.outline,
              onPressed: () {},
              child: Text('2'),
            ),
            Button(
              variant: CoreButtonVariant.outline,
              onPressed: () {},
              child: Text('3'),
            ),
          ],
        )
        .withStyle(
          const CoreJoinStyle(
            borderRadius: CoreBorderRadius.all(CoreRadius.radius4),
          ),
        )
        .radius16;
  }
}''';

// join/join_input_example.dart
const _joinInputExample = '''
// The field's width in the strip.
const String _kFieldWidth = '200px';

class JoinInputExample extends StatelessComponent {
  const JoinInputExample({super.key});

  @override
  Component build(BuildContext context) {
    return Join(
      children: [
        div(
          [TextField(placeholder: const Text('이메일 주소'))],
          styles: const Styles(raw: {'width': _kFieldWidth}),
        ),
        Button(onPressed: () {}, child: Text('구독하기')),
      ],
    );
  }
}''';

// join/join_vertical_example.dart
const _joinVerticalExample = '''
class JoinVerticalExample extends StatelessComponent {
  const JoinVerticalExample({super.key});

  @override
  Component build(BuildContext context) {
    return Join(
      vertical: true,
      children: [
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('A'),
        ),
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('B'),
        ),
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('C'),
        ),
      ],
    );
  }
}''';

// join/join_default_example.dart
const _joinDefaultExample = '''
class JoinDefaultExample extends StatelessComponent {
  const JoinDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Join(
      children: [
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('1'),
        ),
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('2'),
        ),
        Button(
          variant: CoreButtonVariant.outline,
          onPressed: () {},
          child: Text('3'),
        ),
      ],
    );
  }
}''';
