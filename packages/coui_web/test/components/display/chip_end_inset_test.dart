import 'package:coui_web/coui_web.dart';
// chip_style.dart is not re-exported by the barrel past the resolver — the
// face marker the rendered tree is read by comes from it directly.
import 'package:coui_web/src/components/display/chip/chip_style.dart'
    show kChipBodyMarker;
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

/// #422 on Web: the end inset rides `padding-inline-end` behind the padding
/// shorthand, through the space variables. The Flutter twin measures the
/// boxes; this reads what each rendered chip declares.
void main() {
  Map<String, String> face() => [
    for (final element in find.tag('div').evaluate())
      if ((element.component as DomComponent).classes?.contains(
            kChipBodyMarker,
          ) ??
          false)
        (element.component as DomComponent).styles!.properties,
  ].single;

  void pump(
    ComponentTester tester,
    CoreChipSize size, {
    bool trailing = false,
    bool close = false,
    bool enabled = true,
    CoreChipStyle? style,
  }) => pumpWithTheme(
    tester,
    Chip(
      label: 'Design',
      size: size,
      enabled: enabled,
      chipStyle: style,
      trailing: trailing ? const span([]) : null,
      onRemove: close ? () {} : null,
    ),
  );

  const close = {CoreChipSize.sm: 4, CoreChipSize.md: 8, CoreChipSize.lg: 8};
  const trailing = {
    CoreChipSize.sm: 8,
    CoreChipSize.md: 10,
    CoreChipSize.lg: 12,
  };

  for (final size in CoreChipSize.values) {
    testComponents('${size.name}: the end inset follows what sits there', (
      tester,
    ) async {
      pump(tester, size, close: true);
      expect(
        face()['padding-inline-end'],
        'var(--coui-space-${close[size]})',
      );
      final keys = face().keys.toList();
      expect(
        keys.indexOf('padding-inline-end'),
        greaterThan(keys.indexOf('padding')),
        reason: 'behind the shorthand, or the shorthand wins',
      );
    });

    testComponents('${size.name}: trailing content alone', (tester) async {
      pump(tester, size, trailing: true);
      expect(
        face()['padding-inline-end'],
        'var(--coui-space-${trailing[size]})',
      );
    });

    testComponents('${size.name}: nothing at the end states nothing', (
      tester,
    ) async {
      pump(tester, size);
      expect(face().containsKey('padding-inline-end'), isFalse);
    });
  }

  testComponents('a disabled chip draws no close and states nothing', (
    tester,
  ) async {
    pump(tester, CoreChipSize.lg, close: true, enabled: false);
    expect(face().containsKey('padding-inline-end'), isFalse);
  });

  testComponents('a stated padding holds on both sides', (tester) async {
    pump(
      tester,
      CoreChipSize.lg,
      close: true,
      style: const CoreChipStyle(
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space10),
      ),
    );
    expect(face().containsKey('padding-inline-end'), isFalse);
  });
}
