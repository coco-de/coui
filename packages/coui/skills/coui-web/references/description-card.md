# DescriptionCard

Card summarizing label/value metadata

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/description-card
- Related: [Card](card.md), [Stat](stat.md), [Table](table.md), [DefinitionList](definition-list.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardDefaultExample extends StatelessComponent {
  const DescriptionCardDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      title: '주문 상세',
      rows: [
        DescriptionRow(label: '주문번호', value: 'ORD-2025-00391'),
        DescriptionRow(label: '상품', value: 'AirPods Pro 2'),
        DescriptionRow(label: '합계', value: '369,000원', isEmphasized: true),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardChainExample extends StatelessComponent {
  const DescriptionCardChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        const DescriptionCard(
          title: '주문 상세',
          rows: [
            DescriptionRow(label: '주문번호', value: 'ORD-2025-00391'),
            DescriptionRow(label: '상품', value: 'AirPods Pro 2'),
            DescriptionRow(
              label: '합계',
              value: '369,000원',
              isEmphasized: true,
            ),
          ],
        ).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(padding)까지 한 번에.
        const DescriptionCard(
          title: '주문 상세',
          rows: [
            DescriptionRow(label: '주문번호', value: 'ORD-2025-00391'),
            DescriptionRow(label: '상품', value: 'AirPods Pro 2'),
            DescriptionRow(
              label: '합계',
              value: '369,000원',
              isEmphasized: true,
            ),
          ],
        ).withStyle(
          const CoreDescriptionCardStyle(
            backgroundColor: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            rowSpacing: CoreSpace.space12,
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}
```

### `filled`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardFilledExample extends StatelessComponent {
  const DescriptionCardFilledExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      title: '프로필',
      variant: CoreDescriptionCardVariant.filled,
      rows: [
        DescriptionRow(label: '이름', value: '김코드'),
        DescriptionRow(label: '이메일', value: 'hong@example.com'),
        DescriptionRow(label: '전화번호', value: '010-1234-5678'),
      ],
    );
  }
}
```

### `ghost`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardGhostExample extends StatelessComponent {
  const DescriptionCardGhostExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      variant: CoreDescriptionCardVariant.ghost,
      rows: [
        DescriptionRow(label: '이름', value: '이코드'),
        DescriptionRow(label: '이메일', value: 'kim@example.com'),
        DescriptionRow(label: '전화번호', value: '010-1234-5678'),
      ],
    );
  }
}
```

### `vertical`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardVerticalExample extends StatelessComponent {
  const DescriptionCardVerticalExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      title: '식물 관리',
      layout: CoreDescriptionCardLayout.vertical,
      rowWeight: CoreDescriptionCardRowWeight.labelProminent,
      rows: [
        DescriptionRow(label: '품종', value: '몬스테라 델리시오사'),
        DescriptionRow(label: '물 주기', value: '7일마다'),
        DescriptionRow(label: '빛', value: '밝은 간접광'),
        DescriptionRow(label: '온도', value: '18°C – 27°C'),
      ],
    );
  }
}
```

### `space-between`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardSpaceBetweenExample extends StatelessComponent {
  const DescriptionCardSpaceBetweenExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      alignment: CoreDescriptionCardAlignment.spaceBetween,
      showRowDividers: true,
      rows: [
        DescriptionRow(label: '상품', value: 'AirPods Pro 2'),
        DescriptionRow(label: '브랜드', value: 'Apple'),
        DescriptionRow(label: '가격', value: '369,000원'),
        DescriptionRow(label: '재고', value: '12'),
      ],
    );
  }
}
```

### `placeholder`

```dart
import 'package:coui_web/coui_web.dart';

class DescriptionCardPlaceholderExample extends StatelessComponent {
  const DescriptionCardPlaceholderExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DescriptionCard(
      title: '빈 항목',
      emptyValueBehavior: CoreDescriptionCardEmptyBehavior.placeholder,
      emptyPlaceholder: '정보 없음',
      rows: [
        DescriptionRow(label: '이름', value: '김코드'),
        DescriptionRow(label: '전화번호'),
        DescriptionRow(label: '이메일'),
        DescriptionRow(label: '주소', value: '서울 강남구'),
      ],
    );
  }
}
```
