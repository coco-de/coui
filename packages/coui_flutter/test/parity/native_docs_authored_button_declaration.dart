import 'package:coui_flutter/coui_flutter.dart' as coui;

/// Actual exposed constructor inputs of an already retained normal Button.
/// The caller guards its own original owner before and after serialization.
/// This data helper never mounts, selects, accepts or authenticates an owner.
Map<String, Object?> nativeDocsAuthoredButtonDeclaration(coui.Button original) {
  final child = original.child;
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
  if (declaredTextInputs.values.any((value) => value != null)) {
    throw StateError('DOCS_AUTHORED_CASE_TEXT_OVERRIDE_UNSUPPORTED');
  }
  String? iconId(Object? value) {
    if (value == null) return null;
    if (value is! coui.Icon || value.iconStyle != null) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_ICON_REQUIRED');
    }
    return value.icon.id;
  }

  final facts = <String, Object?>{
    'component': 'button',
    'variant': original.variant.name,
    'size': original.size.name,
    'shape': original.shape.name,
    'role': original.role.name,
    'enabledDeclaration': original.enabled,
    'expanded': original.expanded,
    'href': original.href,
    'external': original.external,
    'hasOnPressed': original.onPressed != null,
    'hasButtonStyleOverride': original.buttonStyle != null,
    'hasAlignmentOverride': original.alignment != null,
    'hasMarginAlignmentOverride': original.marginAlignment != null,
    'disableTransition': original.disableTransition,
    'disableFocusOutline': original.disableFocusOutline,
    'disableHoverEffect': original.disableHoverEffect,
    'leadingIconId': iconId(original.leading),
    'trailingIconId': iconId(original.trailing),
    'childKind': 'plain-CoUI-Text',
    'childText': child.data,
    'childDeclaredInputs': declaredTextInputs,
  };
  return facts;
}
