// `InverseBrightnessScope` — the opposite of the brightness around, which a
// toast's action is drawn in (#332).
//
// Read here: the markup it writes and the rules that answer it. Which rule
// wins on a page is the browser's to say —
// `tool/parity/test/web/toast_action_brightness_probe_test.dart` reads the
// computed colours in every mode.
import 'package:coui_web/coui_web.dart';
import 'package:coui_web/src/base/brightness_scope.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../helpers/pump_with_theme.dart';

/// The `data-theme` values written on the page, outermost first.
List<String> _scopes() => find
    .tag('div')
    .evaluate()
    .map((e) => (e.component as DomComponent).attributes?['data-theme'])
    .nonNulls
    .toList();

Toast _toast(CoreButtonVariant variant) => Toast(
  message: 'Saved',
  action: Button(variant: variant, child: Text('Undo')),
);

/// Class-column specificity. `:where(…)` counts nothing, `:not(…)` its
/// argument.
int _specificity(String selector) {
  final counted = selector
      .replaceAll(RegExp(r':where\((?:[^()]|\([^()]*\))*\)'), '')
      .replaceAllMapped(RegExp(r':not\(([^()]*)\)'), (m) => m[1]!);

  return RegExp(r'\[[^\]]+\]|:[a-z-]+').allMatches(counted).length;
}

/// The selector and body of every innermost rule in [css].
List<({String selector, String body})> _rules(String css) => [
  for (final m in RegExp(r'([^{}]+)\{([^{}]*)\}').allMatches(css))
    (selector: m[1]!.trim(), body: m[2]!),
];

void main() {
  group('the markup', () {
    testComponents('with no scope around, it names the relation', (
      tester,
    ) async {
      pumpWithTheme(tester, _toast(CoreButtonVariant.tonal));
      expect(_scopes(), [kInverseBrightnessTheme]);
    });

    for (final brightness in CoreBrightness.values) {
      testComponents('inside a ${brightness.name} scope, the opposite one', (
        tester,
      ) async {
        pumpWithTheme(
          tester,
          BrightnessScope(
            brightness: brightness,
            child: _toast(CoreButtonVariant.tonal),
          ),
        );
        final opposite = CoreBrightness.values.firstWhere(
          (b) => b != brightness,
        );
        expect(_scopes(), [brightness.name, opposite.name]);
      });
    }

    testComponents('a plain action stays in the toast brightness', (
      tester,
    ) async {
      pumpWithTheme(tester, _toast(CoreButtonVariant.plain));
      expect(_scopes(), isEmpty);
    });

    testComponents('an action in another variant wears no stated colour', (
      tester,
    ) async {
      // A colour laid under it would flip with the scope and vanish into the
      // slab.
      pumpWithTheme(tester, _toast(CoreButtonVariant.tonal));
      final button = find.byType(Button).evaluate().single.component as Button;
      expect(button.buttonStyle?.foregroundColor, isNull);
      expect(button.buttonStyle?.hoverForegroundColor, isNull);
    });
  });

  group('the stylesheet', () {
    final config = ThemeConfig.defaults();
    const inverse = '[data-theme="$kInverseBrightnessTheme"]';

    void expectPalette(String body, Map<String, String> palette) {
      for (final MapEntry(:key, :value) in palette.entries) {
        expect(body, contains('$key:$value'), reason: key);
      }
    }

    test('a light page answers with the dark palette, a dark one with the '
        'light', () {
      final rules = _rules(config.inverseScopeBlock);
      expectPalette(
        rules.singleWhere((r) => r.selector == '$inverse:not(:root)').body,
        config.semanticDarkVars,
      );
      expectPalette(
        rules
            .singleWhere(
              (r) => r.selector == '[data-theme="dark"] $inverse:not(:root)',
            )
            .body,
        config.semanticLightVars,
      );
      expect(config.cssVariables, contains(config.inverseScopeBlock));
    });

    test('the OS-dark answer travels with the block that makes the page '
        'dark', () {
      // A page that injects no OS-dark palette stays light whatever the OS
      // says, so the sheet every page carries must not answer for it.
      expect(
        config.inverseScopeBlock,
        isNot(contains('prefers-color-scheme')),
      );
      final rule = _rules(config.darkAutoVariableBlock).firstWhere(
        (r) => r.selector.contains(inverse),
      );
      expectPalette(rule.body, config.semanticLightVars);
    });

    test('palette < a style’s bends < high contrast, on either page', () {
      final palette = _rules(config.inverseScopeBlock);
      final styles = _rules(
        config.surfaceStyleBlock(
          .neoBrutalism,
          const CoreSurfaceColorConstraint(accentChromaScale: 1.6),
        ),
      ).where((r) => r.selector.contains(inverse)).toList();
      bool onDark(String selector) =>
          selector.startsWith('[data-theme="dark"]');

      expect(styles, hasLength(2));
      for (final dark in [false, true]) {
        final ranks = palette
            .where((r) => onDark(r.selector) == dark)
            .map((r) => _specificity(r.selector))
            .toList();
        final style = _specificity(
          styles.singleWhere((r) => onDark(r.selector) == dark).selector,
        );
        expect(ranks, hasLength(2), reason: 'the palette and its raise');
        expect(style, greaterThan(ranks.first), reason: 'dark=$dark');
        expect(ranks.last, greaterThan(style), reason: 'dark=$dark');
      }
    });

    test('the material follows: dark terms on a light page, light on a dark '
        'one', () {
      final floating = CoreSurfaceRecipe.of(
        .liquidGlass,
      ).surfaceFor(.functional)!;
      final rules =
          _rules(
            config.surfaceStyleTreatmentBlock(
              .liquidGlass,
              floating,
              role: .functional,
            ),
          ).where(
            (r) => r.selector.contains(inverse) && !r.selector.contains('::'),
          );
      String share(double opacity) => '* ${(opacity * 100).round()}%';
      for (final rule in rules) {
        final darkPage =
            rule.selector.startsWith('[data-theme="dark"]') ||
            rule.selector.startsWith(':root');
        expect(
          rule.body,
          contains(
            share(darkPage ? floating.opacity.light : floating.opacity.dark),
          ),
          reason: rule.selector,
        );
      }
      expect(rules, hasLength(3));
    });
  });
}
