import 'package:coui_core/coui_core.dart' show CoreSurfaceRole;
import 'package:docs_core/internal/preview/selection.dart';

/// Expected constructor inputs of the existing plain-text Button factories.
/// Values are compared with a retained normal return.
/// They are never applied to the component.
/// This data helper grants no source, case, frame or pair authority.
Map<String, Object?> docsAuthoredButtonDeclaration(
  PreviewSelection selection,
) {
  final props = selection.props;
  if (selection.kind != PreviewSelectionKind.props ||
      selection.component != 'button' ||
      selection.name != null ||
      !props.keys.every(
        const {'variant', 'size', 'shape', 'leading', 'trailing'}.contains,
      ) ||
      (props['variant'] != null &&
          !const {
            'primary',
            'secondary',
            'tonal',
            'outline',
            'ghost',
            'plain',
            'destructive',
          }.contains(props['variant'])) ||
      (props['size'] != null &&
          !const {
            'xs',
            'sm',
            'md',
            'lg',
            'xl',
            'xl2',
          }.contains(props['size'])) ||
      (props['shape'] != null && props['shape'] != 'rectangle') ||
      (props['leading'] != null && props['leading'] != 'trash-2') ||
      props['trailing'] != null) {
    throw const FormatException('Current plain-text authored Button required.');
  }
  return {
    'component': 'button',
    'variant': props['variant'] ?? 'primary',
    'size': props['size'] ?? 'md',
    'shape': props['shape'] ?? 'rectangle',
    'role': CoreSurfaceRole.defaultRole.name,
    'enabledDeclaration': null,
    'expanded': false,
    'href': null,
    'external': false,
    'hasOnPressed': true,
    'hasButtonStyleOverride': false,
    'hasAlignmentOverride': false,
    'hasMarginAlignmentOverride': false,
    'disableTransition': false,
    'disableFocusOutline': false,
    'disableHoverEffect': false,
    'leadingIconId': props['leading'] == null ? null : 'lucide:trash-2',
    'trailingIconId': null,
    'childKind': 'plain-CoUI-Text',
    'childText': selection.label ?? '버튼',
    // Common exposed constructor inputs, without resolved typography.
    'childDeclaredInputs': {
      'style': null,
      'textSpan': null,
      'softWrap': null,
      'overflow': null,
      'maxLines': null,
      'textAlign': null,
      'textDirection': null,
      'locale': null,
      'semanticsLabel': null,
      'textScaler': null,
    },
  };
}
