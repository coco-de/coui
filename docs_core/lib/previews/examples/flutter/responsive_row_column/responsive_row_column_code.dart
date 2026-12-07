// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `responsive-row-column`, by variant.
String responsiveRowColumnCode(String? variant) {
  return switch (variant) {
    'chain' => _responsiveRowColumnChainExample,
    'desktop' => _responsiveRowColumnDesktopExample,
    _ => _responsiveRowColumnDefaultExample,
  };
}

// responsive_row_column/responsive_row_column_chain_example.dart
const _responsiveRowColumnChainExample = '''
class ResponsiveRowColumnChainExample extends StatelessWidget {
  const ResponsiveRowColumnChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveRowColumn(
      children: [
        _StatCard(label: '조회수', value: '1,204'),
        _StatCard(label: '좋아요', value: '86'),
        _StatCard(label: '댓글', value: '12'),
      ],
    ).withStyle(
      const CoreResponsiveRowColumnStyle(
        spacing: CoreSpace.space24,
        mainAxisAlignment: CoreMainAxisAlignment.center,
        crossAxisAlignment: CoreCrossAxisAlignment.start,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      cardStyle: const CoreCardStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(value).titleMedium.semiBold.onSurface,
          Text(label).bodyMedium.onSurfaceVariant,
        ],
      ),
    );
  }
}''';

// responsive_row_column/responsive_row_column_desktop_example.dart
const _responsiveRowColumnDesktopExample = '''
class ResponsiveRowColumnDesktopExample extends StatelessWidget {
  const ResponsiveRowColumnDesktopExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveRowColumn(
      switchAt: .desktop,
      responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(
        spacing: CoreSpace.space12,
      ),
      children: [
        _StatCard(label: '조회수', value: '1,204'),
        _StatCard(label: '좋아요', value: '86'),
        _StatCard(label: '댓글', value: '12'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      cardStyle: const CoreCardStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(value).titleMedium.semiBold.onSurface,
          Text(label).bodyMedium.onSurfaceVariant,
        ],
      ),
    );
  }
}''';

// responsive_row_column/responsive_row_column_default_example.dart
const _responsiveRowColumnDefaultExample = '''
class ResponsiveRowColumnDefaultExample extends StatelessWidget {
  const ResponsiveRowColumnDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveRowColumn(
      responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(
        spacing: CoreSpace.space12,
      ),
      children: [
        _StatCard(label: '조회수', value: '1,204'),
        _StatCard(label: '좋아요', value: '86'),
        _StatCard(label: '댓글', value: '12'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      cardStyle: const CoreCardStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(value).titleMedium.semiBold.onSurface,
          Text(label).bodyMedium.onSurfaceVariant,
        ],
      ),
    );
  }
}''';
