// The Web half of `Chip.count` — a plain number after the label.
//
// Web emits token names, not resolved colours, so the resolver half reads the
// classes on the count's own `<span>`; the rendered half reads the markup.
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/server_test.dart';

import '../../helpers/pump_with_theme.dart';

class _ContextCapture extends StatelessComponent {
  const _ContextCapture(this.onBuild);

  final void Function(BuildContext) onBuild;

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

ResolvedChip _resolve(
  BuildContext context, {
  CoreChipSize size = CoreChipSize.md,
  CoreChipColor chipColor = CoreChipColor.neutral,
  CoreChipVariant variant = CoreChipVariant.outlined,
  CoreChipEmphasis emphasis = CoreChipEmphasis.high,
  bool selected = false,
  bool enabled = true,
  CoreColor? seedColor,
  CoreChipStyle? chipStyle,
}) => resolveChip(
  context,
  chipColor: chipColor,
  variant: variant,
  size: size,
  selected: selected,
  emphasis: emphasis,
  enabled: enabled,
  seedColor: seedColor,
  chipStyle: chipStyle,
);

Set<String> _classes(ResolvedChip resolved) =>
    resolved.count.className.split(' ').toSet();

Future<String> _html(ServerTester tester, Component chip) async {
  tester.pumpComponent(CoUIWeb(theme: .coui, child: chip));

  return (await tester.request('/')).body;
}

void main() {
  group('resolved count chrome', () {
    testComponents('the label role per size, one line at full width', (
      tester,
    ) async {
      final context = _themedContext(tester);
      const roles = {
        CoreChipSize.sm: CoreTextStyles.labelSmall,
        CoreChipSize.md: CoreTextStyles.labelMedium,
        CoreChipSize.lg: CoreTextStyles.labelLarge,
      };
      for (final MapEntry(key: size, value: role) in roles.entries) {
        final resolved = _resolve(context, size: size);
        expect(
          _classes(resolved),
          {
            'shrink-0',
            'whitespace-nowrap',
            'text-${role.name}',
            'text-${CoreColors.onSurfaceSubtle.name}',
          },
          reason: size.name,
        );
        expect(resolved.count.inlineStyles, isNull);
      }
    });

    testComponents('the grey fill takes the darker ink', (tester) async {
      final classes = _classes(
        _resolve(_themedContext(tester), variant: CoreChipVariant.filled),
      );
      expect(classes, contains('text-${CoreColors.onSurfaceVariant.name}'));
    });

    testComponents('a selected count is 75% of its label on every fill', (
      tester,
    ) async {
      final context = _themedContext(tester);
      for (final MapEntry(key: color, value: row)
          in CoreChipStyle.defaultsByColor.entries) {
        for (final emphasis in CoreChipEmphasis.values) {
          for (final variant in CoreChipVariant.values) {
            final label = row
                .selectedColorsFor(emphasis: emphasis, variant: variant)
                .foreground;
            expect(
              _classes(
                _resolve(
                  context,
                  chipColor: color,
                  emphasis: emphasis,
                  variant: variant,
                  selected: true,
                ),
              ),
              contains('text-${label.token!.name}/75'),
              reason: '$color $emphasis $variant',
            );
          }
        }
      }
    });

    testComponents('a raw seed’s measured label rides inline', (tester) async {
      final resolved = _resolve(
        _themedContext(tester),
        chipColor: CoreChipColor.custom,
        seedColor: const CoreColor(0xFF2B3BC4),
        selected: true,
      );
      expect(
        resolved.count.inlineStyles!.properties['color'],
        allOf(contains('255'), contains('0.7')),
      );
    });

    testComponents('a disabled count takes the label colour', (tester) async {
      final context = _themedContext(tester);
      for (final selected in [false, true]) {
        expect(
          _classes(_resolve(context, enabled: false, selected: selected)),
          contains('text-${CoreColors.disabledContent.name}'),
        );
      }
    });

    testComponents('overrides: countStyle wins, foregroundColor carries it', (
      tester,
    ) async {
      final context = _themedContext(tester);
      const error = CoreColor.token(CoreColors.error);
      final own = _resolve(
        context,
        chipStyle: const CoreChipStyle(
          countStyle: CoreTextStyle(color: error),
        ),
      );
      expect(
        '${own.count.className} ${own.count.inlineStyles?.properties}',
        contains('error'),
      );
      expect(own.count.className, isNot(contains('on-surface-subtle')));
      expect(
        _classes(
          _resolve(
            context,
            chipStyle: const CoreChipStyle(
              foregroundColor: error,
              selectedCountOpacity: 0.5,
            ),
          ),
        ),
        contains('text-error/50'),
      );
    });
  });

  group('markup', () {
    testServer('label, count, then the trailing content', (tester) async {
      final html = await _html(
        tester,
        Chip(label: 'AllItems', count: '851', trailing: Text('TAIL')),
      );
      final label = html.indexOf('AllItems');
      final count = html.indexOf('851', label);
      expect(label, greaterThan(0));
      expect(count, greaterThan(label));
      expect(html.indexOf('TAIL', count), greaterThan(count));
    });

    testServer('the remove button names the count', (tester) async {
      final html = await _html(
        tester,
        Chip(label: 'AllItems', count: '851', onRemove: () {}),
      );
      expect(html, contains('AllItems 851"'));
    });
  });
}
