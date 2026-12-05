# ResponsiveGrid

CSS-Grid-based responsive grid with col/row span

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/responsive-grid
- Related: [ResponsiveContainer](responsive-container.md), [Basic](basic.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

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
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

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
}
```

### `span`

```dart
import 'package:coui_web/coui_web.dart';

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
}
```
