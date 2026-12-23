import 'package:coui_web/coui_web.dart';
// The resolver is internal chrome — imported directly for resolver-level
// assertions.
import 'package:coui_web/src/components/form/form_field/form_field_style.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

class _ContextCapture extends StatelessComponent {
  const _ContextCapture(this.onBuild);

  final void Function(BuildContext context) onBuild;

  @override
  Component build(BuildContext context) {
    onBuild(context);
    return const div([]);
  }
}

BuildContext _themedContext(ComponentTester tester) {
  late BuildContext context;
  pumpWithTheme(tester, _ContextCapture((c) => context = c));
  return context;
}

/// #415: at `lg` and up the footer's helper, counter and error message step
/// from `bodySmall` (13) to `bodyMedium` (14) with the label; `md` keeps
/// 13. The Flutter twin reads the rendered font sizes; this reads the
/// roles the emitted chrome names.
void main() {
  ResolvedFormField resolve(
    ComponentTester tester, {
    required CoreComponentSize size,
    CoreFormFieldStyle? formFieldStyle,
  }) => resolveFormField(
    _themedContext(tester),
    enabled: true,
    size: size,
    formFieldStyle: formFieldStyle,
  );

  testComponents('lg steps the description and counter to bodyMedium', (
    tester,
  ) async {
    final lg = resolve(tester, size: CoreComponentSize.lg);
    expect(lg.description.className, contains('body-medium'));
    expect(lg.description.className, isNot(contains('body-small')));
    expect(lg.counter.className, contains('body-medium'));
    expect(
      lg.validatorHintStyle.messageTextStyle?.token,
      CoreTextStyles.bodyMedium,
    );
  });

  testComponents('md keeps the description and counter at bodySmall', (
    tester,
  ) async {
    final md = resolve(tester, size: CoreComponentSize.md);
    expect(md.description.className, contains('body-small'));
    expect(md.counter.className, contains('body-small'));
    expect(
      md.validatorHintStyle.messageTextStyle?.token,
      CoreTextStyles.bodySmall,
    );
  });

  testComponents('the size rung keeps the muted colour', (tester) async {
    final lg = resolve(tester, size: CoreComponentSize.lg);
    final md = resolve(tester, size: CoreComponentSize.md);
    String colour(String c) =>
        c.split(' ').firstWhere((s) => s.contains('on-surface-variant'));
    expect(colour(lg.description.className), colour(md.description.className));
  });

  testComponents('a per-instance style still wins over the size rung', (
    tester,
  ) async {
    final lg = resolve(
      tester,
      size: CoreComponentSize.lg,
      formFieldStyle: const CoreFormFieldStyle(
        descriptionTextStyle: CoreTextStyle.token(CoreTextStyles.bodyXs),
      ),
    );
    expect(lg.description.className, contains('body-xs'));
  });
}
