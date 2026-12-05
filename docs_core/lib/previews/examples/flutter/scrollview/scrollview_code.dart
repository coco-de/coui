// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `scrollview`, by variant.
String scrollviewCode(String? variant) {
  return switch (variant) {
    'chain' => _scrollViewInterceptorChainExample,
    _ => _scrollViewInterceptorDefaultExample,
  };
}

// scrollview/scrollview_chain_example.dart
const _scrollViewInterceptorChainExample = r'''
class ScrollViewInterceptorChainExample extends StatelessWidget {
  const ScrollViewInterceptorChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child:
          ScrollViewInterceptor(
            child: ScrollArea(
              scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Theme.of(context).geometry.space(CoreSpace.space8),
                children: [
                  for (var i = 1; i <= 20; i += 1) Text('항목 $i').bodyMedium,
                ],
              ),
            ),
          ).withStyle(
            const CoreScrollViewInterceptorStyle(
              dragSpeed: 0.05,
              maxScrollSpeed: 24,
            ),
          ),
    );
  }
}''';

// scrollview/scrollview_default_example.dart
const _scrollViewInterceptorDefaultExample = r'''
class ScrollViewInterceptorDefaultExample extends StatelessWidget {
  const ScrollViewInterceptorDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: ScrollViewInterceptor(
        child: ScrollArea(
          scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: 160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Theme.of(context).geometry.space(CoreSpace.space8),
            children: [
              for (var i = 1; i <= 20; i += 1) Text('항목 $i').bodyMedium,
            ],
          ),
        ),
      ),
    );
  }
}''';
