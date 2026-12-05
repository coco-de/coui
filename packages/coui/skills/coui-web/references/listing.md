# Listing

Row-based list container with smart column grow

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/listing
- Related: [Basic](basic.md), [Table](table.md), [Accordion](accordion.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class ListingDefaultExample extends StatelessComponent {
  const ListingDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    Component label(String value) => div(
      [Text(value)],
      classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}',
    );

    return Listing(
      itemBorder: true,
      children: [
        ListRow(
          children: [
            ListCol(child: label('김코드')),
            ListCol(child: label('alice@example.com')),
            ListCol(child: label('관리자')),
          ],
        ),
        ListRow(
          children: [
            ListCol(child: label('이코드')),
            ListCol(child: label('bob@example.com')),
            ListCol(child: label('멤버')),
          ],
        ),
        ListRow(
          children: [
            ListCol(child: label('박코드')),
            ListCol(child: label('cam@example.com')),
            ListCol(child: label('뷰어')),
          ],
        ),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class ListingChainExample extends StatelessComponent {
  const ListingChainExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    Component label(String value) => div(
      [Text(value)],
      classes: 'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}',
    );

    return Listing(
      itemBorder: true,
      children: [
        ListRow(
          children: [
            ListCol(child: label('김코드')),
            ListCol(child: label('alice@example.com')),
            ListCol(child: label('관리자')),
          ],
        ),
        ListRow(
          children: [
            ListCol(child: label('이코드')),
            ListCol(child: label('bob@example.com')),
            ListCol(child: label('멤버')),
          ],
        ),
        ListRow(
          children: [
            ListCol(child: label('박코드')),
            ListCol(child: label('cam@example.com')),
            ListCol(child: label('뷰어')),
          ],
        ),
      ],
    ).withStyle(
      const CoreListingStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
        colSpacing: CoreSpace.space24,
        dividerStyle: CoreDividerStyle(
          color: CoreColor.token(CoreColors.primary),
          thickness: CoreStrokeWidth.stroke2,
        ),
      ),
    );
  }
}
```
