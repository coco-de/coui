// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `responsive-grid`, by variant.
String responsiveGridCode(String? variant) {
  return switch (variant) {
    'chain' => _responsiveGridChainExample,
    'span' => _responsiveGridSpanExample,
    _ => _responsiveGridDefaultExample,
  };
}

// responsive_grid/responsive_grid_chain_example.dart
const _responsiveGridChainExample = r'''
class ResponsiveGridChainExample extends StatelessComponent {
  const ResponsiveGridChainExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    final textClass = 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    return ResponsiveGrid(
      children: [
        for (var i = 1; i <= 5; i += 1)
          Card(
            cardStyle: const CoreCardStyle(
              padding: CoreEdgeInsets.all(CoreSpace.space16),
            ),
            child: div([Text('항목 $i')], classes: textClass),
          ),
      ],
    ).withStyle(
      const CoreResponsiveGridStyle(
        columns: 2,
        cellSpacing: CoreSpace.space24,
        responsive: false,
      ),
    );
  }
}''';

// responsive_grid/responsive_grid_span_example.dart
const _responsiveGridSpanExample = r'''
class ResponsiveGridSpanExample extends StatelessComponent {
  const ResponsiveGridSpanExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    final textClass = 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    const cardStyle = CoreCardStyle(
      padding: CoreEdgeInsets.all(CoreSpace.space16),
    );
    return ResponsiveGrid(
      columns: 4,
      cellSpacing: CoreSpace.space16,
      responsive: false,
      children: [
        GridItem(
          colSpan: 2,
          child: Card(
            cardStyle: cardStyle,
            child: div(
              [Text('2열 차지')],
              classes: textClass,
            ),
          ),
        ),
        Card(
          cardStyle: cardStyle,
          child: div([Text('셀')], classes: textClass),
        ),
        Card(
          cardStyle: cardStyle,
          child: div([Text('셀')], classes: textClass),
        ),
        GridItem(
          rowSpan: 2,
          child: Card(
            cardStyle: cardStyle,
            child: div(
              [Text('2행 차지')],
              classes: textClass,
            ),
          ),
        ),
        Card(
          cardStyle: cardStyle,
          child: div([Text('셀')], classes: textClass),
        ),
        Card(
          cardStyle: cardStyle,
          child: div([Text('셀')], classes: textClass),
        ),
        Card(
          cardStyle: cardStyle,
          child: div([Text('셀')], classes: textClass),
        ),
      ],
    );
  }
}''';

// responsive_grid/responsive_grid_default_example.dart
const _responsiveGridDefaultExample = r'''
class ResponsiveGridDefaultExample extends StatelessComponent {
  const ResponsiveGridDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    final textClass = 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    return ResponsiveGrid(
      columns: 3,
      cellSpacing: CoreSpace.space16,
      children: [
        for (var i = 1; i <= 5; i += 1)
          Card(child: div([Text('항목 $i')], classes: textClass)).contentPadding(.all(CoreSpace.space16)),
      ],
    );
  }
}''';
