import 'package:coui_web/coui_web.dart';
// The resolver is internal chrome — imported directly for resolver-level
// assertions.
import 'package:coui_web/src/components/navigation/navigation_bar/navigation_bar_style.dart';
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

String _css(Styles? styles) => styles?.properties.toString() ?? '';

/// #381 · #390 · #420: the bottom bar's `sm` step reads its own density cell — 10
/// above, 4 below (plus the device inset), no item padding above or below, a 24px
/// glyph with no box around it, 2 to `md`'s own caption, no floor. The
/// Flutter twin measures the 57 it adds up to; this reads where each value
/// lands in the emitted chrome. `md` keeps the 80-tall bar's values.
void main() {
  ResolvedNavigationBar resolve(
    ComponentTester tester, {
    required CoreNavigationBarSize size,
    CoreNavigationBarMode mode = CoreNavigationBarMode.bar,
  }) => resolveNavigationBar(
    _themedContext(tester),
    mode: mode,
    variant: CoreNavigationBarVariant.defaultVariant,
    size: size,
    overflow: CoreNavigationOverflow.none,
    labelPosition: CoreNavigationLabelPosition.bottom,
  );

  testComponents('sm pads the bar 10 above and 4 + the device inset below', (
    tester,
  ) async {
    final root = _css(
      resolve(tester, size: CoreNavigationBarSize.sm).root.inlineStyles,
    );
    expect(root, contains('var(--coui-space-10)'));
    expect(
      root,
      contains('calc(var(--coui-space-4) + env(safe-area-inset-bottom))'),
    );
  });

  testComponents('md keeps 8 above and below', (tester) async {
    final root = _css(
      resolve(tester, size: CoreNavigationBarSize.md).root.inlineStyles,
    );
    expect(
      root,
      contains('calc(var(--coui-space-8) + env(safe-area-inset-bottom))'),
    );
  });

  testComponents('sm draws the glyph with no box and the md caption', (
    tester,
  ) async {
    final sm = resolve(tester, size: CoreNavigationBarSize.sm);
    final md = resolve(tester, size: CoreNavigationBarSize.md);
    const noBox =
        'padding: var(--coui-space-0) var(--coui-space-0) '
        'var(--coui-space-0) var(--coui-space-0)';
    expect(_css(sm.iconAnchor.inlineStyles), contains(noBox));
    expect(_css(md.iconAnchor.inlineStyles), isNot(contains(noBox)));
    expect(sm.label.className, contains('label-small'));
    expect(md.label.className, contains('label-small'));
    expect(sm.labelSelected.className, contains('label-small'));
  });

  testComponents('the rail reads the same chrome whatever the size', (
    tester,
  ) async {
    final sm = resolve(
      tester,
      size: CoreNavigationBarSize.sm,
      mode: CoreNavigationBarMode.rail,
    );
    final md = resolve(
      tester,
      size: CoreNavigationBarSize.md,
      mode: CoreNavigationBarMode.rail,
    );
    expect(_css(sm.root.inlineStyles), _css(md.root.inlineStyles));
    expect(sm.label.className, md.label.className);
    expect(_css(sm.iconAnchor.inlineStyles), _css(md.iconAnchor.inlineStyles));
  });
}
