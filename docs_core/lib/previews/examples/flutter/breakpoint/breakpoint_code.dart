// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `breakpoint`, by variant.
String breakpointCode(String? variant) => _breakpointDefaultExample;

// breakpoint/breakpoint_default_example.dart
const _breakpointDefaultExample = r'''
class BreakpointDefaultExample extends StatelessWidget {
  const BreakpointDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final breakpoint = Breakpoint(context);
    return Container(
      width: double.infinity,
      padding: const CoreEdgeInsets.all(CoreSpace.space16).toValue(geometry: Theme.of(context).geometry),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer.toValue(),
        borderRadius: BorderRadius.circular(CoreRadius.radius8),
      ),
      child: Text(
        'width=${breakpoint.width.toStringAsFixed(0)} '
        'tier=${breakpoint.tier.name} '
        'coreBreakpoint=${breakpoint.coreBreakpoint.name}',
      ).bodyMedium.onSurface,
    );
  }
}''';
