// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `fieldset`, by variant.
String fieldsetCode(String? variant) {
  return switch (variant) {
    'chain' => _fieldsetChainExample,
    'outlined' => _fieldsetOutlinedExample,
    'plain' => _fieldsetPlainExample,
    _ => _fieldsetDefaultExample,
  };
}

// fieldset/fieldset_chain_example.dart
const _fieldsetChainExample = r'''
class FieldsetChainExample extends StatelessComponent {
  const FieldsetChainExample({super.key});

  @override
  Component build(BuildContext context) {
    // Fixed-width wrappers keep the preview at the same width as
    // Flutter's `SizedBox(width: CoreSpace.space256)` — the docs
    // preview pane uses `align-items: center` for cross-platform
    // visual parity, so we anchor a known size instead of letting
    // the fieldset stretch to the pane's full inline-axis.
    return div(
      [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        div(
          [
            Fieldset(
              legend: const Text('계정'),
              children: [
                TextField(
                  autofillHints: const ['name'],
                  placeholder: const Text('이름'),
                ),
                TextField(
                  autofillHints: const ['email'],
                  placeholder: const Text('이메일'),
                ),
              ],
            ).radius16.backgroundColor(.primary),
          ],
          classes: 'w-${CoreSpace.scale.space256}',
        ),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(padding)까지 한 번에.
        div(
          [
            Fieldset(
              legend: const Text('계정'),
              children: [
                TextField(
                  autofillHints: const ['name'],
                  placeholder: const Text('이름'),
                ),
                TextField(
                  autofillHints: const ['email'],
                  placeholder: const Text('이메일'),
                ),
              ],
            ).withStyle(
              const CoreFieldsetStyle(
                backgroundColor: .tertiary,
                borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
                fieldSpacing: CoreSpace.space12,
                padding: CoreEdgeInsets.symmetric(
                  horizontal: CoreSpace.space24,
                  vertical: CoreSpace.space8,
                ),
              ),
            ),
          ],
          classes: 'w-${CoreSpace.scale.space256}',
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}''';

// fieldset/fieldset_outlined_example.dart
const _fieldsetOutlinedExample = r'''
class FieldsetOutlinedExample extends StatelessComponent {
  const FieldsetOutlinedExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Fieldset(
          variant: CoreFieldsetVariant.outlined,
          legend: const Text('계정'),
          description: const Text('로그인에 쓰는 정보예요.'),
          children: [
            TextField(
              autofillHints: const ['name'],
              placeholder: const Text('이름'),
            ),
            TextField(
              autofillHints: const ['email'],
              placeholder: const Text('이메일'),
            ),
          ],
        ),
      ],
      classes: 'w-${CoreSpace.scale.space256}',
    );
  }
}''';

// fieldset/fieldset_plain_example.dart
const _fieldsetPlainExample = r'''
class FieldsetPlainExample extends StatelessComponent {
  const FieldsetPlainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Fieldset(
          variant: CoreFieldsetVariant.plain,
          legend: const Text('계정'),
          description: const Text('로그인에 쓰는 정보예요.'),
          children: [
            TextField(
              autofillHints: const ['name'],
              placeholder: const Text('이름'),
            ),
            TextField(
              autofillHints: const ['email'],
              placeholder: const Text('이메일'),
            ),
          ],
        ),
      ],
      classes: 'w-${CoreSpace.scale.space256}',
    );
  }
}''';

// fieldset/fieldset_default_example.dart
const _fieldsetDefaultExample = r'''
class FieldsetDefaultExample extends StatelessComponent {
  const FieldsetDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        Fieldset(
          legend: const Text('계정'),
          description: const Text('로그인에 쓰는 정보예요.'),
          children: [
            TextField(
              autofillHints: const ['name'],
              placeholder: const Text('이름'),
            ),
            TextField(
              autofillHints: const ['email'],
              placeholder: const Text('이메일'),
            ),
          ],
        ),
      ],
      classes: 'w-${CoreSpace.scale.space256}',
    );
  }
}''';
