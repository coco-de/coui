// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `media-query`, by variant.
String mediaQueryCode(String? variant) => _mediaQueryDefaultExample;

// media_query/media_query_default_example.dart
const _mediaQueryDefaultExample = '''
class MediaQueryDefaultExample extends StatelessWidget {
  const MediaQueryDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ts = theme.typography;
    return MediaQueryVisibility(
      minBreakpoint: .md,
      alternateChild: Container(
        width: double.infinity,
        padding: const CoreEdgeInsets.all(CoreSpace.space12).toValue(geometry: Theme.of(context).geometry),
        color: cs.surfaceContainer.toValue(),
        child: DefaultTextStyle.merge(
          style: ts.bodyMedium.toValue(theme: Theme.of(context)).copyWith(color: cs.onSurface.toValue()),
          child: const Text('md 미만에서 보여요'),
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const CoreEdgeInsets.all(CoreSpace.space12).toValue(geometry: Theme.of(context).geometry),
        color: cs.primaryContainer.toValue(),
        child: DefaultTextStyle.merge(
          style: ts.bodyMedium.toValue(theme: Theme.of(context)).copyWith(color: cs.onPrimaryContainer.toValue()),
          child: const Text('md 이상에서 보여요'),
        ),
      ),
    );
  }
}''';
