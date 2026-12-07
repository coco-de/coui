// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `badge`, by variant.
String badgeCode(String? variant) {
  return switch (variant) {
    'tones' => _badgeTonesExample,
    'variants' => _badgeVariantsExample,
    'status' => _badgeStatusExample,
    'count' => _badgeCountExample,
    'dot' => _badgeDotExample,
    'chain' => _badgeChainExample,
    _ => _badgeDefaultExample,
  };
}

// badge/badge_tones_example.dart
const _badgeTonesExample = r'''
class BadgeTonesExample extends StatelessComponent {
  const BadgeTonesExample({super.key});

  @override
  Component build(BuildContext context) {
    // The tone says what the colour means — the same tonal label in each.
    return div([
      Badge(child: Text('중립')),
      Badge(tone: CoreBadgeTone.primary, child: Text('주요')),
      Badge(tone: CoreBadgeTone.info, child: Text('정보')),
      Badge(tone: CoreBadgeTone.success, child: Text('성공')),
      Badge(tone: CoreBadgeTone.warning, child: Text('경고')),
      Badge(tone: CoreBadgeTone.destructive, child: Text('위험')),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space12}');
  }
}''';

// badge/badge_variants_example.dart
const _badgeVariantsExample = r'''
class BadgeVariantsExample extends StatelessComponent {
  const BadgeVariantsExample({super.key});

  @override
  Component build(BuildContext context) {
    // The variant says how loud one tone is — a fill, a tint, or a line.
    return div([
      Badge(tone: CoreBadgeTone.primary, variant: CoreBadgeVariant.filled, child: Text('채움')),
      Badge(tone: CoreBadgeTone.primary, variant: CoreBadgeVariant.tonal, child: Text('톤')),
      Badge(tone: CoreBadgeTone.primary, variant: CoreBadgeVariant.outlined, child: Text('외곽선')),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space12}');
  }
}''';

// badge/badge_status_example.dart
const _badgeStatusExample = r'''
class BadgeStatusExample extends StatelessComponent {
  const BadgeStatusExample({super.key});

  @override
  Component build(BuildContext context) {
    // A status label — the tone's colour plus a leading dot in the label colour.
    return div([
      Badge(tone: CoreBadgeTone.info, showDot: true, child: Text('검토 중')),
      Badge(tone: CoreBadgeTone.success, showDot: true, child: Text('승인됨')),
      Badge(tone: CoreBadgeTone.warning, showDot: true, child: Text('대기 중')),
      Badge(tone: CoreBadgeTone.destructive, showDot: true, child: Text('반려됨')),
      Badge(showDot: true, child: Text('임시 저장')),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space12}');
  }
}''';

// badge/badge_count_example.dart
const _badgeCountExample = r'''
class BadgeCountExample extends StatelessComponent {
  const BadgeCountExample({super.key});

  @override
  Component build(BuildContext context) {
    // A number sits in a pill that is never narrower than it is tall.
    return div([
      Badge(
        tone: CoreBadgeTone.info,
        variant: CoreBadgeVariant.filled,
        form: CoreBadgeForm.count,
        size: CoreComponentSize.xs,
        child: Text('3'),
      ),
      Badge(
        variant: CoreBadgeVariant.filled,
        form: CoreBadgeForm.count,
        size: CoreComponentSize.xs,
        child: Text('12'),
      ),
      Badge(
        tone: CoreBadgeTone.info,
        variant: CoreBadgeVariant.filled,
        form: CoreBadgeForm.count,
        size: CoreComponentSize.sm,
        child: Text('8'),
      ),
      Badge(
        tone: CoreBadgeTone.destructive,
        variant: CoreBadgeVariant.filled,
        form: CoreBadgeForm.count,
        size: CoreComponentSize.sm,
        child: Text('99+'),
      ),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space12}');
  }
}''';

// badge/badge_dot_example.dart
const _badgeDotExample = r'''
class BadgeDotExample extends StatelessComponent {
  const BadgeDotExample({super.key});

  @override
  Component build(BuildContext context) {
    // A dot holds nothing, yet it still wears its tone — the form says
    // what is inside, not which colour it is.
    return div([
      Badge(form: CoreBadgeForm.dot),
      Badge(tone: CoreBadgeTone.primary, form: CoreBadgeForm.dot),
      Badge(tone: CoreBadgeTone.info, form: CoreBadgeForm.dot),
      Badge(tone: CoreBadgeTone.success, form: CoreBadgeForm.dot),
      Badge(tone: CoreBadgeTone.warning, form: CoreBadgeForm.dot),
      Badge(tone: CoreBadgeTone.destructive, form: CoreBadgeForm.dot),
    ], classes: 'flex items-center gap-${CoreSpace.scale.space12}');
  }
}''';

// badge/badge_chain_example.dart
const _badgeChainExample = '''
class BadgeChainExample extends StatelessComponent {
  const BadgeChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        Badge(
          tone: CoreBadgeTone.primary,
          variant: CoreBadgeVariant.filled,
          child: Text('주요'),
        ).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // 여러 속성을 한 스타일로 지정합니다.
        Badge(
          child: Text('직접 지정'),
        ).withStyle(
          const CoreBadgeStyle(
            backgroundColor: .tertiaryContainer,
            foregroundColor: .onTertiaryContainer,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space12),
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}''';

// badge/badge_default_example.dart
const _badgeDefaultExample = '''
class BadgeDefaultExample extends StatelessComponent {
  const BadgeDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    // Every default — a neutral tone, tonal strength, a word, md.
    return Badge(child: Text('신규'));
  }
}''';
