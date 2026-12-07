// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `refresh-trigger`, by variant.
String refreshTriggerCode(String? variant) {
  return switch (variant) {
    'chain' => _refreshTriggerChainExample,
    _ => _refreshTriggerDefaultExample,
  };
}

// refresh_trigger/refresh_trigger_chain_example.dart
const _refreshTriggerChainExample = '''
class RefreshTriggerChainExample extends StatefulComponent {
  const RefreshTriggerChainExample({super.key});

  @override
  State<RefreshTriggerChainExample> createState() => _RefreshTriggerChainExampleState();
}

class _RefreshTriggerChainExampleState extends State<RefreshTriggerChainExample> {
  // A GlobalStateKey lets us access the RefreshTrigger's state so we
  // can trigger a programmatic refresh (via the button) in addition to
  // the pull gesture.
  final _refreshTriggerKey = GlobalStateKey<RefreshTriggerState>();

  @override
  Component build(BuildContext context) {
    return OutlinedContainer(
      classes: 'w-full',
      child:
          RefreshTrigger(
            key: _refreshTriggerKey,
            css: const Styles(raw: {'height': 'var(--coui-space-256)'}),
            onRefresh: () async {
              await Future<void>.delayed(const Duration(seconds: 1));
            },
            child: div(
              [
                const Text('당겨 보세요'),
                const Gap.space16(),
                Button(
                  onPressed: () => _refreshTriggerKey.currentState?.refresh(),
                  variant: .primary,
                  child: const Text('새로고침'),
                ),
              ],
              classes: 'flex w-full flex-col items-center',
              styles: const Styles(
                raw: {
                  'height': 'calc(var(--coui-space-256) * 2)',
                  'padding-top': 'var(--coui-space-32)',
                },
              ),
            ),
          ).withStyle(
            const CoreRefreshTriggerStyle(
              indicatorBackgroundColor: CoreColor.token(CoreColors.secondaryContainer),
              indicatorBorderRadius: CoreBorderRadius.all(CoreRadius.radius24),
              indicatorPadding: CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space20,
                vertical: CoreSpace.space12,
              ),
              indicatorGapStyle: CoreGapStyle(size: CoreSpace.space12),
            ),
          ),
    );
  }
}''';

// refresh_trigger/refresh_trigger_default_example.dart
const _refreshTriggerDefaultExample = '''
class RefreshTriggerDefaultExample extends StatefulComponent {
  const RefreshTriggerDefaultExample({super.key});

  @override
  State<RefreshTriggerDefaultExample> createState() => _RefreshTriggerDefaultExampleState();
}

class _RefreshTriggerDefaultExampleState extends State<RefreshTriggerDefaultExample> {
  // A GlobalStateKey lets us access the RefreshTrigger's state so we
  // can trigger a programmatic refresh (via the button) in addition to
  // the pull gesture.
  final _refreshTriggerKey = GlobalStateKey<RefreshTriggerState>();

  @override
  Component build(BuildContext context) {
    return OutlinedContainer(
      classes: 'w-full',
      child: RefreshTrigger(
        key: _refreshTriggerKey,
        css: const Styles(raw: {'height': 'var(--coui-space-256)'}),
        onRefresh: () async {
          await Future<void>.delayed(const Duration(seconds: 1));
        },
        child: div(
          [
            const Text('당겨 보세요'),
            const Gap.space16(),
            Button(
              onPressed: () => _refreshTriggerKey.currentState?.refresh(),
              variant: .primary,
              child: const Text('새로고침'),
            ),
          ],
          classes: 'flex w-full flex-col items-center',
          styles: const Styles(
            raw: {
              'height': 'calc(var(--coui-space-256) * 2)',
              'padding-top': 'var(--coui-space-32)',
            },
          ),
        ),
      ),
    );
  }
}''';
