# Text

Typography

- Package: `coui_flutter`
- Group: Text
- Documentation: https://coui.cocode.im/components/text
- Related: [Link](link.md), [Badge](badge.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextDefaultExample extends StatelessWidget {
  const TextDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('다람쥐 헌 쳇바퀴에 타고파').bodyMedium;
  }
}
```

### `typography-display`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyDisplayExample extends StatelessWidget {
  const TextTypographyDisplayExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Display L').displayLarge,
          const Text('Display S').displaySmall,
        ],
      ),
    );
  }
}
```

### `typography-headline`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyHeadlineExample extends StatelessWidget {
  const TextTypographyHeadlineExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Headline Large').headlineLarge,
          const Text('Headline Medium').headlineMedium,
          const Text('Headline Small').headlineSmall,
        ],
      ),
    );
  }
}
```

### `typography-title`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyTitleExample extends StatelessWidget {
  const TextTypographyTitleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Title Large').titleLarge,
          const Text('Title Medium').titleMedium,
          const Text('Title Small').titleSmall,
        ],
      ),
    );
  }
}
```

### `typography-body`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyBodyExample extends StatelessWidget {
  const TextTypographyBodyExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Body Large').bodyLarge,
          const Text('Body Medium').bodyMedium,
          const Text('Body Small').bodySmall,
          const Text('Label Large').labelLarge,
          const Text('Label Medium').labelMedium,
          const Text('Label Small').labelSmall,
        ],
      ),
    );
  }
}
```

### `typography-weight`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyWeightExample extends StatelessWidget {
  const TextTypographyWeightExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Light (300)').light,
          const Text('Regular (400)').regular,
          const Text('Medium (500)').medium,
          const Text('Semi Bold (600)').semiBold,
          const Text('Bold (700)').bold,
          const Text('Black (900)').black,
        ],
      ),
    );
  }
}
```

### `typography-primitive`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTypographyPrimitiveExample extends StatelessWidget {
  const TextTypographyPrimitiveExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('s10 (10px)').s10,
          const Text('s14 (14px)').s14,
          const Text('s20 (20px)').s20,
          const Text('s32 (32px)').s32,
          const Text('h160 (line-height 1.6)').h160,
          const Text('tighter (-0.05em)').tighter,
          const Text('sans (Pretendard)').sans,
        ],
      ),
    );
  }
}
```

### `colors-brand`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextColorsBrandExample extends StatelessWidget {
  const TextColorsBrandExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('Primary').onPrimaryContainer,
          const Text('Secondary').onSecondaryContainer,
          const Text('Tertiary').onTertiaryContainer,
        ],
      ),
    );
  }
}
```

### `colors-status`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextColorsStatusExample extends StatelessWidget {
  const TextColorsStatusExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          Text(
            '상태 색 — 채움마다 짝이 되는 전경색',
            style: theme.typography.titleSmall
                .toValue(theme: theme)
                .copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant.toValue(),
                ),
          ),
          // A fill and its foreground are a pair — the fill is drawn as a
          // fill, with the paired foreground on top. Drawn as text on the
          // page instead, six of these eight fall under 4.5:1.
          _Pair(
            label: '오류',
            fill: cs.error,
            onFill: cs.onError,
            container: cs.errorContainer,
            onContainer: cs.onErrorContainer,
          ),
          _Pair(
            label: '성공',
            fill: cs.success,
            onFill: cs.onSuccess,
            container: cs.successContainer,
            onContainer: cs.onSuccessContainer,
          ),
          _Pair(
            label: '경고',
            fill: cs.warning,
            onFill: cs.onWarning,
            container: cs.warningContainer,
            onContainer: cs.onWarningContainer,
          ),
          _Pair(
            label: '정보',
            fill: cs.info,
            onFill: cs.onInfo,
            container: cs.infoContainer,
            onContainer: cs.onInfoContainer,
          ),
        ],
      ),
    );
  }
}

/// A role's two pairs, or nothing when the palette does not carry it.
///
/// Success, warning and info sit outside the core scheme, so a palette may
/// leave them unset. Rendering a row for an absent token would assert a
/// colour the theme never chose.
class _Pair extends StatelessWidget {
  const _Pair({
    required this.label,
    required this.fill,
    required this.onFill,
    required this.container,
    required this.onContainer,
  });

  final String label;
  final CoreColor? fill;
  final CoreColor? onFill;
  final CoreColor? container;
  final CoreColor? onContainer;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (fill != null && onFill != null) _Chip(label: '$label 채움', background: fill!, foreground: onFill!),
      if (container != null && onContainer != null)
        _Chip(
          label: '$label 컨테이너',
          background: container!,
          foreground: onContainer!,
        ),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();

    // `min`: a `Row` fills its parent unless told otherwise, and inside a
    // `Column` that widens the whole block to the stage — so the preview
    // starts at the left edge while Web's block, as wide as its title, is
    // centred.
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Theme.of(context).geometry.space(CoreSpace.space8),
      children: chips,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final CoreColor background;
  final CoreColor foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background.toValue(),
        borderRadius: BorderRadius.circular(CoreRadius.radius8),
      ),
      child: Padding(
        padding: const CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space12,
          vertical: CoreSpace.space4,
        ).toValue(geometry: Theme.of(context).geometry),
        child: Text(
          label,
          style: theme.typography.labelMedium.toValue(theme: theme).copyWith(color: foreground.toValue()),
        ),
      ),
    );
  }
}
```

### `colors-surface`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextColorsSurfaceExample extends StatelessWidget {
  const TextColorsSurfaceExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: theme.geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          // Surface tokens are background colors — visualised as filled
          // swatches.
          _swatch(theme, 'Surface', cs.surface.toValue()),
          _swatch(theme, 'Surface container', cs.surfaceContainer.toValue()),
          _swatch(theme, 'Surface tint', cs.surfaceTint.toValue()),
          _swatch(theme, 'Inverse surface', cs.inverseSurface.toValue(), foreground: cs.inverseOnSurface.toValue()),
          const Text('On surface').onSurface,
          const Text('Outline').outline,
        ],
      ),
    );
  }

  Widget _swatch(
    ThemeData theme,
    String label,
    Color? background, {
    Color? foreground,
  }) {
    final cs = theme.colorScheme;
    return Container(
      padding: const CoreEdgeInsets.symmetric(
        horizontal: CoreSpace.space12,
        vertical: CoreSpace.space8,
      ).toValue(geometry: theme.geometry),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(CoreRadius.radius4),
        border: Border.all(color: cs.outlineVariant.toValue()),
      ),
      // chain `.bodyMedium` 으로 base 명시 — SDK Text 는 inherited
      // DefaultTextStyle 만 보기 때문에 Container subtree 의 잘못된
      // base (system 14 px) 가 새는 것을 차단.
      child: foreground != null ? Text(label, style: TextStyle(color: foreground)).bodyMedium : Text(label).bodyMedium,
    );
  }
}
```

### `modifiers`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextModifiersExample extends StatelessWidget {
  const TextModifiersExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          Text(
            '스타일 수식',
            style: theme.typography.titleSmall
                .toValue(theme: theme)
                .copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant.toValue(),
                ),
          ),
          const Text('기울임 텍스트').italic,
          const Text('밑줄 텍스트').underline,
          const Text('취소선 텍스트').lineThrough,
          const Text('윗줄 텍스트').overline,
        ],
      ),
    );
  }
}
```

### `wrap`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextWrapExample extends StatelessWidget {
  const TextWrapExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Theme.of(context).geometry.space(CoreSpace.space24),
        children: [
          _section(context, 'overflow / maxLines', [
            const Text(
              '컨테이너 폭을 넘으면 말줄임표로 잘려야 하는 긴 문장이에요. '
              '다람쥐 헌 쳇바퀴에 타고파, 다람쥐 헌 쳇바퀴에 타고파, '
              '말줄임표가 보일 때까지 같은 문장을 되풀이해요.',
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(fontSize: CoreFontSize.s14),
            ),
            const Text(
              'maxLines 2 로 줄 수를 제한한 긴 문장이에요. 다람쥐 헌 쳇바퀴에 타고파, '
              '다람쥐 헌 쳇바퀴에 타고파, 둘째 줄에서 줄 수 제한이 걸리면 '
              '말줄임표로 잘려요.',
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(fontSize: CoreFontSize.s14),
            ),
          ]),
          _section(context, 'textAlign', [
            const Text(
              '가운데 정렬',
              textAlign: TextAlign.center,
            ).bodyMedium,
            const Text(
              '끝 정렬',
              textAlign: TextAlign.end,
            ).bodyMedium,
          ]),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Theme.of(context).geometry.space(CoreSpace.space8),
      children: [
        Text(title).titleSmall.semiBold.onSurfaceVariant,
        ...children,
      ],
    );
  }
}
```

### `textstyle`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextTextstyleExample extends StatelessWidget {
  const TextTextstyleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('bodyLarge + semiBold').bodyLarge.semiBold,
          const Text('bodyMedium + primary').bodyMedium.onPrimaryContainer,
          const Text('bodySmall + error + underline').bodySmall.onErrorContainer.underline,
          const Text('s14 + semiBold + primary').s14.semiBold.onPrimaryContainer,
        ],
      ),
    );
  }
}
```

### `opacity`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextOpacityExample extends StatelessWidget {
  const TextOpacityExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          const Text('opacity 1.0 (default)').bodyMedium,
          const Text('opacity 0.7').bodyMedium.opacity(0.7),
          const Text('opacity 0.5').bodyMedium.opacity(0.5),
          const Text('opacity 0.3').bodyMedium.opacity(0.3),
          const Text('primary @ opacity 0.5').bodyMedium.onPrimaryContainer.opacity(0.5),
          const Text('error @ opacity 0.7').bodyMedium.onErrorContainer.opacity(0.7),
        ],
      ),
    );
  }
}
```

### `rich`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextRichExample extends StatelessWidget {
  const TextRichExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ts = theme.typography;
    return Padding(
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      child: Text.rich(
        TextSpan(
          text: '섞어 쓰기: ',
          children: [
            TextSpan(
              text: '기본색 ',
              style: TextStyle(
                color: cs.primary.toValue(),
                fontWeight: FontWeight.w600,
              ),
            ),
            const TextSpan(text: '+ '),
            TextSpan(
              text: '기울인 오류색',
              style: TextStyle(
                color: cs.error.toValue(),
                fontStyle: FontStyle.italic,
              ),
            ),
            const TextSpan(text: ' + '),
            const TextSpan(
              text: '밑줄',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ],
        ),
        style: ts.bodyMedium.toValue(theme: Theme.of(context)),
      ),
    );
  }
}
```

### `keep-all`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class TextKeepAllExample extends StatelessWidget {
  const TextKeepAllExample({super.key});

  static const _title = '리포머 심화 플로우와 회복 스트레칭';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(CoreSpace.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CoreSpace.space24,
        children: [
          _section('기본 줄바꿈 — 음절 사이', const Text(_title).bodyMedium),
          _section(
            '.keepAll — 어절 사이',
            const Text(_title).bodyMedium.keepAll,
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Widget text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CoreSpace.space8,
      children: [
        Text(title).labelMedium.onSurfaceVariant,
        SizedBox(width: CoreSpace.space200, child: text),
      ],
    );
  }
}
```
