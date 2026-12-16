import 'package:coui_web/coui_web.dart' as coui;

/// Actual public constructor facts only. Owning readers guard their retained
/// Button and child before and after calling this data-only extraction.
Map<String, Object?> webAuthoredButtonConstructorFacts(coui.Button button) {
  final child = button.child;
  if (child is! coui.Text) {
    throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_TEXT_REQUIRED');
  }
  final declaredTextInputs = <String, Object?>{
    'style': child.style,
    'textSpan': child.textSpan,
    'softWrap': child.softWrap,
    'overflow': child.overflow,
    'maxLines': child.maxLines,
    'textAlign': child.textAlign,
    'textDirection': child.textDirection,
    'locale': child.locale,
    'semanticsLabel': child.semanticsLabel,
    'textScaler': child.textScaler,
  };
  // These are actual public constructor facts of this exact held child.
  // No computed style, private SDK access or inferred font/frame proof.
  if (declaredTextInputs.values.any((value) => value != null) ||
      child.styleBuilder != null) {
    throw StateError('DOCS_AUTHORED_CASE_TEXT_OVERRIDE_UNSUPPORTED');
  }
  String? iconId(Object? value) {
    if (value == null) return null;
    if (value is! coui.Icon || value.iconStyle != null) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_ICON_REQUIRED');
    }
    return value.icon.id;
  }

  return <String, Object?>{
    'component': 'button',
    'variant': button.variant.name,
    'size': button.size.name,
    'shape': button.shape.name,
    'role': button.role.name,
    'enabledDeclaration': button.enabled,
    'expanded': button.expanded,
    'href': button.href,
    'external': button.external,
    'hasOnPressed': button.onPressed != null,
    'hasButtonStyleOverride': button.buttonStyle != null,
    'hasAlignmentOverride': button.alignment != null,
    'hasMarginAlignmentOverride': button.marginAlignment != null,
    'disableTransition': button.disableTransition,
    'disableFocusOutline': button.disableFocusOutline,
    'disableHoverEffect': button.disableHoverEffect,
    'leadingIconId': iconId(button.leading),
    'trailingIconId': iconId(button.trailing),
    'childKind': 'plain-CoUI-Text',
    'childText': child.data,
    'childDeclaredInputs': declaredTextInputs,
  };
}
