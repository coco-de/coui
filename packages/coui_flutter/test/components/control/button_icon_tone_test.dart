import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// `outline` and `ghost` rest their glyph one tone under the label and give
/// it the label's colour under the pointer (#369). Read off the icon theme
/// the leading glyph actually inherits, and off the resolver for the states
/// a test cannot hold the pointer in.
const ValueKey<String> _kButton = ValueKey('tone-button');
const ValueKey<String> _kLeading = ValueKey('tone-leading');
const ValueKey<String> _kLabel = ValueKey('tone-label');

Color _token(BuildContext context, CoreColorToken token) => Theme.of(
  context,
).colorScheme.resolve(CoreColor.token(token)).toValue();

void main() {
  for (final variant in [CoreButtonVariant.outline, CoreButtonVariant.ghost]) {
    testWidgets('${variant.name}: glyph one tone under the label at rest', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        Button(
          key: _kButton,
          variant: variant,
          onPressed: () {},
          leading: const SizedBox(key: _kLeading, width: 8, height: 8),
          child: const Text('Add', key: _kLabel),
        ),
        theme: ThemeData.fromCore(CoreThemePresets.light),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(_kButton));

      expect(
        IconTheme.of(tester.element(find.byKey(_kLeading))).color,
        _token(context, CoreColors.onSurfaceVariant),
      );
      expect(
        DefaultTextStyle.of(tester.element(find.byKey(_kLabel))).style.color,
        _token(context, CoreColors.onSurface),
      );

      final button = tester.widget<Button>(find.byKey(_kButton));
      final resolved = resolveButton(
        context,
        variant: button.variant,
        size: button.size,
        shape: button.shape,
        role: button.role,
        buttonStyle: button.buttonStyle,
      );
      for (final state in [WidgetState.hovered, WidgetState.pressed]) {
        expect(
          resolved.leadingIconTheme.resolve({state}).color,
          _token(context, CoreColors.onSurface),
          reason: '$state takes the label colour',
        );
      }
      expect(
        resolved.leadingIconTheme.resolve({WidgetState.disabled}).color,
        _token(context, CoreColors.disabledContent),
      );
    });
  }
}
