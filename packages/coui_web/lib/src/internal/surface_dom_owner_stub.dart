import 'package:jaspr/jaspr.dart';

/// Rejects client-only registration on the VM/server platform.
///
/// The common owner emits normal attributes on SSR and never calls this bridge.
void Function() registerSurfaceDomComponent(
  BuildContext context,
  DomComponent declaration,
  void Function() requireCommitCurrent,
) => throw UnsupportedError('Normal surface DOM registration is client-only.');
