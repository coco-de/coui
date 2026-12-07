# Progress

Progress bar

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/progress
- Related: [Skeleton](skeleton.md), [Loading](loading.md), [Slider](slider.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class ProgressDefaultExample extends StatefulComponent {
  const ProgressDefaultExample({super.key});

  @override
  State<ProgressDefaultExample> createState() => _ProgressDefaultExampleState();
}

class _ProgressDefaultExampleState extends State<ProgressDefaultExample> {
  @override
  Component build(BuildContext context) {
    return Progress(value: 0.65);
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressChainExample extends StatefulComponent {
  const ProgressChainExample({super.key});

  @override
  State<ProgressChainExample> createState() => _ProgressChainExampleState();
}

class _ProgressChainExampleState extends State<ProgressChainExample> {
  @override
  Component build(BuildContext context) {
    return div(
      [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        Progress(value: 0.65).radius16.fillColor(.primary),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(minHeight)까지 한 번에.
        Progress(value: 0.65).withStyle(
          const CoreProgressStyle(
            color: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            minHeight: CoreSpace.space16,
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}
```

### `indeterminate`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressIndeterminateExample extends StatelessComponent {
  const ProgressIndeterminateExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress();
  }
}
```

### `radial`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressRadialExample extends StatefulComponent {
  const ProgressRadialExample({super.key});

  @override
  State<ProgressRadialExample> createState() => _ProgressRadialExampleState();
}

class _ProgressRadialExampleState extends State<ProgressRadialExample> {
  @override
  Component build(BuildContext context) {
    return const RadialProgress(
      value: 75,
      showValueText: true,
      radialProgressStyle: CoreRadialProgressStyle(size: 64),
    );
  }
}
```

### `tone`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressToneExample extends StatelessComponent {
  const ProgressToneExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const Progress(value: 0.65),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.success),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.warning),
        const Gap.space8(),
        const Progress(value: 0.65, tone: CoreProgressTone.destructive),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
```

### `labelled`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressLabelledExample extends StatelessComponent {
  const ProgressLabelledExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress(
      value: 0.62,
      label: Text('팀 요금제'),
      valueLabel: Text('62%'),
      caption: Text('AI 사용량 · 18일 남음'),
    );
  }
}
```

### `segments`

```dart
import 'package:coui_web/coui_web.dart';

class ProgressSegmentsExample extends StatelessComponent {
  const ProgressSegmentsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Progress(
      value: 1,
      max: 2,
      segments: 2,
      size: CoreProgressSize.xs,
      label: Text('1 / 2단계'),
      progressStyle: CoreProgressStyle(
        labelStyle: CoreTextStyle(
          color: CoreColor.token(CoreColors.primary),
        ),
      ),
    );
  }
}
```
