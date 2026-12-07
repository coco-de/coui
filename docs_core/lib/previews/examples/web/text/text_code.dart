// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `text`, by variant.
String textCode(String? variant) {
  return switch (variant) {
    'typography-display' => _textTypographyDisplayExample,
    'typography-headline' => _textTypographyHeadlineExample,
    'typography-title' => _textTypographyTitleExample,
    'typography-body' => _textTypographyBodyExample,
    'typography-weight' => _textTypographyWeightExample,
    'typography-primitive' => _textTypographyPrimitiveExample,
    'colors-brand' => _textColorsBrandExample,
    'colors-status' => _textColorsStatusExample,
    'colors-surface' => _textColorsSurfaceExample,
    'modifiers' => _textModifiersExample,
    'wrap' => _textWrapExample,
    'textstyle' => _textTextstyleExample,
    'opacity' => _textOpacityExample,
    'rich' => _textRichExample,
    'keep-all' => _textKeepAllExample,
    _ => _textDefaultExample,
  };
}

// text/text_typography_display_example.dart
const _textTypographyDisplayExample = r'''
class TextTypographyDisplayExample extends StatelessComponent {
  const TextTypographyDisplayExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Display L').displayLarge,
        Text('Display S').displaySmall,
      ],
    );
  }
}''';

// text/text_typography_headline_example.dart
const _textTypographyHeadlineExample = r'''
class TextTypographyHeadlineExample extends StatelessComponent {
  const TextTypographyHeadlineExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Headline Large').headlineLarge,
        Text('Headline Medium').headlineMedium,
        Text('Headline Small').headlineSmall,
      ],
    );
  }
}''';

// text/text_typography_title_example.dart
const _textTypographyTitleExample = r'''
class TextTypographyTitleExample extends StatelessComponent {
  const TextTypographyTitleExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Title Large').titleLarge,
        Text('Title Medium').titleMedium,
        Text('Title Small').titleSmall,
      ],
    );
  }
}''';

// text/text_typography_body_example.dart
const _textTypographyBodyExample = r'''
class TextTypographyBodyExample extends StatelessComponent {
  const TextTypographyBodyExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Body Large').bodyLarge,
        Text('Body Medium').bodyMedium,
        Text('Body Small').bodySmall,
        Text('Label Large').labelLarge,
        Text('Label Medium').labelMedium,
        Text('Label Small').labelSmall,
      ],
    );
  }
}''';

// text/text_typography_weight_example.dart
const _textTypographyWeightExample = r'''
class TextTypographyWeightExample extends StatelessComponent {
  const TextTypographyWeightExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Light (300)').light,
        Text('Regular (400)').regular,
        Text('Medium (500)').medium,
        Text('Semi Bold (600)').semiBold,
        Text('Bold (700)').bold,
        Text('Black (900)').black,
      ],
    );
  }
}''';

// text/text_typography_primitive_example.dart
const _textTypographyPrimitiveExample = r'''
class TextTypographyPrimitiveExample extends StatelessComponent {
  const TextTypographyPrimitiveExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('s10 (10px)').s10,
        Text('s14 (14px)').s14,
        Text('s20 (20px)').s20,
        Text('s32 (32px)').s32,
        Text('h160 (line-height 1.6)').h160,
        Text('tighter (-0.05em)').tighter,
        Text('sans (Pretendard)').sans,
      ],
    );
  }
}''';

// text/text_colors_brand_example.dart
const _textColorsBrandExample = r'''
class TextColorsBrandExample extends StatelessComponent {
  const TextColorsBrandExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('Primary').onPrimaryContainer,
        Text('Secondary').onSecondaryContainer,
        Text('Tertiary').onTertiaryContainer,
      ],
    );
  }
}''';

// text/text_colors_status_example.dart
const _textColorsStatusExample = r'''
class TextColorsStatusExample extends StatelessComponent {
  const TextColorsStatusExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return div(
      classes:
          'flex flex-col gap-${CoreSpace.scale.space8} '
          'p-${CoreSpace.scale.space16}',
      [
        Text('상태 색 — 채움마다 짝이 되는 전경색').titleSmall.semiBold.onSurfaceVariant,
        // A fill and its foreground are a pair — the fill is drawn as a
        // fill, with the paired foreground on top. Drawn as text on the
        // page instead, six of these eight fall under 4.5:1.
        _pair('오류', cs.error, cs.onError, cs.errorContainer, cs.onErrorContainer),
        _pair('성공', cs.success, cs.onSuccess, cs.successContainer, cs.onSuccessContainer),
        _pair('경고', cs.warning, cs.onWarning, cs.warningContainer, cs.onWarningContainer),
        _pair('정보', cs.info, cs.onInfo, cs.infoContainer, cs.onInfoContainer),
      ],
    );
  }
}

/// A role's two pairs, or nothing when the palette does not carry it.
///
/// Success, warning and info sit outside the core scheme, so a palette may
/// leave them unset. Rendering a row for an absent token would assert a
/// colour the theme never chose.
Component _pair(
  String label,
  CoreColor? fill,
  CoreColor? onFill,
  CoreColor? container,
  CoreColor? onContainer,
) {
  final chips = <Component>[
    if (fill != null && onFill != null) _chip('$label 채움', fill, onFill),
    if (container != null && onContainer != null) _chip('$label 컨테이너', container, onContainer),
  ];
  if (chips.isEmpty) return const Component.empty();

  return div(classes: 'flex flex-row gap-${CoreSpace.scale.space8}', chips);
}

Component _chip(String label, CoreColor background, CoreColor foreground) {
  return div(
    classes:
        'flex px-${CoreSpace.scale.space12} py-${CoreSpace.scale.space4} '
        'rounded-${CoreRadius.scale.radius8} '
        'bg-$background text-$foreground',
    [Text(label).labelMedium],
  );
}''';

// text/text_colors_surface_example.dart
const _textColorsSurfaceExample = r'''
class TextColorsSurfaceExample extends StatelessComponent {
  const TextColorsSurfaceExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        // Surface tokens are background colors — visualised as filled
        // swatches with an on-surface label.
        _swatch(context, 'Surface', cs.surface?.toString()),
        _swatch(
          context,
          'Surface container',
          cs.surfaceContainer?.toString(),
        ),
        _swatch(context, 'Surface tint', cs.surfaceTint?.toString()),
        _swatch(
          context,
          'Inverse surface',
          cs.inverseSurface?.toString(),
          foreground: cs.inverseOnSurface?.toString(),
        ),
        Text('On surface').onSurface,
        Text('Outline').outline,
      ],
    );
  }

  Component _swatch(
    BuildContext context,
    String label,
    String? backgroundColor, {
    String? foreground,
  }) {
    final outlineVariant = context.colorScheme.outlineVariant ?? 'outline-variant';
    return div(
      classes:
          'inline-flex items-center self-start '
          'px-${CoreSpace.scale.space12} py-${CoreSpace.scale.space8} '
          'rounded-${CoreRadius.scale.radius4} '
          'border border-$outlineVariant '
          'bg-${backgroundColor ?? 'surface'}',
      [
        Text(label, style: TextStyle(color: foreground ?? 'on-surface')),
      ],
    );
  }
}''';

// text/text_modifiers_example.dart
const _textModifiersExample = r'''
class TextModifiersExample extends StatelessComponent {
  const TextModifiersExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('스타일 수식').titleSmall.semiBold.onSurfaceVariant,
        Text('기울임 텍스트').italic,
        Text('밑줄 텍스트').underline,
        Text('취소선 텍스트').lineThrough,
        Text('윗줄 텍스트').overline,
      ],
    );
  }
}''';

// text/text_wrap_example.dart
const _textWrapExample = r'''
class TextWrapExample extends StatelessComponent {
  const TextWrapExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col w-full gap-${CoreSpace.scale.space24} p-${CoreSpace.scale.space16}',
      [
        _section('overflow / maxLines', [
          Text(
            '컨테이너 폭을 넘으면 말줄임표로 잘려야 하는 긴 문장이에요. '
            '다람쥐 헌 쳇바퀴에 타고파, 다람쥐 헌 쳇바퀴에 타고파, '
            '말줄임표가 보일 때까지 같은 문장을 되풀이해요.',
            overflow: CoreTextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(fontSize: CoreFontSize.s14),
          ),
          Text(
            'maxLines 2 로 줄 수를 제한한 긴 문장이에요. 다람쥐 헌 쳇바퀴에 타고파, '
            '다람쥐 헌 쳇바퀴에 타고파, 둘째 줄에서 줄 수 제한이 걸리면 '
            '말줄임표로 잘려요.',
            overflow: CoreTextOverflow.ellipsis,
            maxLines: 2,
            style: TextStyle(fontSize: CoreFontSize.s14),
          ),
        ]),
        _section('textAlign', [
          Text('가운데 정렬', textAlign: CoreTextAlign.center).bodyMedium,
          Text('끝 정렬', textAlign: CoreTextAlign.end).bodyMedium,
        ]),
      ],
    );
  }

  Component _section(String title, List<Component> children) {
    return div(
      classes: 'flex flex-col w-full gap-${CoreSpace.scale.space8}',
      [
        Text(title).titleSmall.semiBold.onSurfaceVariant,
        ...children,
      ],
    );
  }
}''';

// text/text_textstyle_example.dart
const _textTextstyleExample = r'''
class TextTextstyleExample extends StatelessComponent {
  const TextTextstyleExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('bodyLarge + semiBold').bodyLarge.semiBold,
        Text('bodyMedium + primary').bodyMedium.onPrimaryContainer,
        Text('bodySmall + error + underline').bodySmall.onErrorContainer.underline,
        Text('s14 + semiBold + primary').s14.semiBold.onPrimaryContainer,
      ],
    );
  }
}''';

// text/text_opacity_example.dart
const _textOpacityExample = r'''
class TextOpacityExample extends StatelessComponent {
  const TextOpacityExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8} p-${CoreSpace.scale.space16}',
      [
        Text('opacity 1.0 (default)').bodyMedium,
        Text('opacity 0.7').bodyMedium.opacity(0.7),
        Text('opacity 0.5').bodyMedium.opacity(0.5),
        Text('opacity 0.3').bodyMedium.opacity(0.3),
        Text('primary @ opacity 0.5').bodyMedium.onPrimaryContainer.opacity(0.5),
        Text('error @ opacity 0.7').bodyMedium.onErrorContainer.opacity(0.7),
      ],
    );
  }
}''';

// text/text_rich_example.dart
const _textRichExample = r'''
class TextRichExample extends StatelessComponent {
  const TextRichExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    return div(
      classes: 'p-${CoreSpace.scale.space16}',
      [
        Text.rich(
          TextSpan(
            text: '섞어 쓰기: ',
            children: [
              TextSpan(
                text: '기본색 ',
                style: TextStyle(
                  color: '${cs.primary}',
                  fontWeight: CoreFontWeight.scale.semibold,
                ),
              ),
              const TextSpan(text: '+ '),
              TextSpan(
                text: '기울인 오류색',
                style: TextStyle(
                  color: '${cs.error}',
                  fontStyle: FontStyle.italic,
                ),
              ),
              const TextSpan(text: ' + '),
              const TextSpan(
                text: '밑줄',
                style: TextStyle(decoration: CoreTextDecoration.underline),
              ),
            ],
          ),
        ).bodyMedium,
      ],
    );
  }
}''';

// text/text_keep_all_example.dart
const _textKeepAllExample = r'''
class TextKeepAllExample extends StatelessComponent {
  const TextKeepAllExample({super.key});

  static const _title = '리포머 심화 플로우와 회복 스트레칭';

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space24} p-${CoreSpace.scale.space16}',
      [
        _section('기본 줄바꿈 — 음절 사이', const Text(_title).bodyMedium),
        _section('.keepAll — 어절 사이', const Text(_title).bodyMedium.keepAll),
      ],
    );
  }

  Component _section(String title, Component text) {
    return div(
      classes: 'flex flex-col gap-${CoreSpace.scale.space8}',
      [
        Text(title).labelMedium.onSurfaceVariant,
        div(
          styles: Styles(raw: {'width': '${CoreSpace.space200}px'}),
          [text],
        ),
      ],
    );
  }
}''';

// text/text_default_example.dart
const _textDefaultExample = '''
class TextDefaultExample extends StatelessComponent {
  const TextDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Text('다람쥐 헌 쳇바퀴에 타고파').bodyMedium;
  }
}''';
