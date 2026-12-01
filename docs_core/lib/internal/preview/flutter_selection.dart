import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/flutter_registry.dart';
import '../../previews/props/flutter_doc_demos.dart';
import '../../previews/props/flutter_prop_previews.dart';
import 'flutter_playground_controls.dart';
import 'selection.dart';

/// Renders a selection and forwards edits from interactive playgrounds when hosted.
Widget? renderFlutterSelection(PreviewSelection selection, {ValueChanged<Map<String, String>>? onPropsChanged}) {
  final child = switch (selection.kind) {
    PreviewSelectionKind.empty => const SizedBox.shrink(),
    PreviewSelectionKind.demo => kFlutterDocDemos[selection.name]?.call(),
    PreviewSelectionKind.example => kFlutterPreviewRegistry[selection.component]?.call(selection.name),
    PreviewSelectionKind.props => kFlutterPropPreviews[selection.component]?.call(selection.props, selection.label),
  };
  if (onPropsChanged != null && child != null && selection.kind == PreviewSelectionKind.props) {
    return FlutterPlaygroundControls(onChanged: onPropsChanged, child: child);
  }
  return child;
}
