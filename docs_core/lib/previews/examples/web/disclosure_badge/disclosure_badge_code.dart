// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `disclosure-badge`, by variant.
String disclosureBadgeCode(String? variant) {
  return switch (variant) {
    'chain' => _disclosureBadgeChainExample,
    'commitment' => _disclosureBadgeCommitmentExample,
    'private' => _disclosureBadgePrivateExample,
    _ => _disclosureBadgeDefaultExample,
  };
}

// disclosure_badge/disclosure_badge_chain_example.dart
const _disclosureBadgeChainExample = '''
class DisclosureBadgeChainExample extends StatelessComponent {
  const DisclosureBadgeChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.commitment,
      label: '킥오프 시 제공',
    ).withStyle(
      const CoreDisclosureBadgeStyle(
        foregroundColor: CoreColor.token(CoreColors.primary),
        borderColor: CoreColor.token(CoreColors.primary),
        borderWidth: CoreStrokeWidth.stroke2,
        borderRadius: CoreBorderRadius.all(CoreRadius.radius8),
        padding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space8,
          vertical: CoreSpace.space4,
        ),
        labelStyle: CoreTextStyle.token(CoreTextStyles.labelMedium),
        markerSize: CoreSize.size6,
        markerSpacing: CoreSpace.space6,
      ),
    );
  }
}''';

// disclosure_badge/disclosure_badge_commitment_example.dart
const _disclosureBadgeCommitmentExample = '''
class DisclosureBadgeCommitmentExample extends StatelessComponent {
  const DisclosureBadgeCommitmentExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.commitment,
      label: '계약 시 제공',
    );
  }
}''';

// disclosure_badge/disclosure_badge_private_example.dart
const _disclosureBadgePrivateExample = '''
class DisclosureBadgePrivateExample extends StatelessComponent {
  const DisclosureBadgePrivateExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.private,
      label: '비공개 · NDA',
    );
  }
}''';

// disclosure_badge/disclosure_badge_default_example.dart
const _disclosureBadgeDefaultExample = '''
class DisclosureBadgeDefaultExample extends StatelessComponent {
  const DisclosureBadgeDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const DisclosureBadge(
      kind: CoreDisclosureKind.open,
      label: '근거 공개',
    );
  }
}''';
