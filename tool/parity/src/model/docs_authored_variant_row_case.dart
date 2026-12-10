import 'dart:convert';

import 'package:coui_core/coui_core.dart' show CoreSurfaceRole;
import 'package:docs_core/internal/preview/selection.dart';

import 'docs_surface_capture_request.dart';
import 'docs_variant_row_body.dart';

/// Pure current source declarations. No constructor here grants live authority.
/// The receiving Root must retain its actual actor/query invocation separately.
final class DocsAuthoredVariantRowCaseBook {
  factory DocsAuthoredVariantRowCaseBook({
    required DocsVariantRowBodyBook original,
  }) => DocsAuthoredVariantRowCaseBook._(
    original,
    [
      for (var slot = 0; slot < original.cases.length; slot++)
        DocsAuthoredVariantRowCase._(original.cases[slot], slot),
    ],
  );

  factory DocsAuthoredVariantRowCaseBook.fromJson(
    Object? value, {
    required DocsVariantRowBodyBook original,
  }) {
    final result = DocsAuthoredVariantRowCaseBook(original: original);
    if (docsSurfaceJsonSha256(value) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Changed or unknown authored-case book.');
    }
    return result;
  }

  DocsAuthoredVariantRowCaseBook._(
    this.original,
    List<DocsAuthoredVariantRowCase> rows,
  ) : rows = List.unmodifiable(rows);

  static const quantity = 'docs-original-variant-row-authored-button-case-v1';
  final DocsVariantRowBodyBook original;
  final List<DocsAuthoredVariantRowCase> rows;

  /// Equal JSON from a different parsed book is not this Root's original input.
  void requireOriginal(DocsVariantRowBodyBook actual) {
    if (!identical(original, actual)) {
      throw StateError('DOCS_AUTHORED_CASE_FOREIGN_ORIGINAL_BOOK');
    }
  }

  DocsAuthoredVariantRowCase forOriginal(DocsVariantRowBodyCase actual) {
    final found = rows.where((row) => identical(row.original, actual)).toList();
    if (found.length != 1 || !found.single.supported) {
      throw StateError('DOCS_AUTHORED_CASE_FOREIGN_OR_UNSUPPORTED_ORIGINAL');
    }
    return found.single;
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': quantity,
    'originalBodyBookValueSha256': docsSurfaceJsonSha256(original.toJson()),
    'originalRows': rows.map((row) => row.toJson()).toList(),
    ...kDocsAuthoredCaseUnprovedGates,
  };
}

/// Retains the exact original row. This object is a declaration, not a proof.
final class DocsAuthoredVariantRowCase {
  DocsAuthoredVariantRowCase._(this.original, this.slot) {
    if (supported) {
      final selection = original.originalScene.selections.single;
      if (selection.kind != PreviewSelectionKind.props ||
          selection.component != 'button' ||
          selection.name != null ||
          !selection.props.keys.every(const {'variant', 'leading'}.contains) ||
          !const {
            'primary',
            'secondary',
            'tonal',
            'outline',
            'ghost',
            'plain',
            'destructive',
          }.contains(selection.props['variant']) ||
          (selection.props['leading'] != null &&
              selection.props['leading'] != 'trash-2')) {
        // Never reduce the supported roster or silently infer a new recipe.
        throw const FormatException('Current authored Button recipe changed.');
      }
      _semanticLiteral = jsonEncode({
        'component': 'button',
        'variant': selection.props['variant'],
        // These are checks of the ordinary preview factories' explicit inputs.
        // They are never supplied as component/style overrides by this model.
        'size': 'md',
        'shape': 'rectangle',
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
        'leadingIconId': selection.props['leading'] == null
            ? null
            : 'lucide:trash-2',
        'trailingIconId': null,
        'childKind': 'plain-CoUI-Text',
        'childText': selection.label ?? '버튼',
        // Only common exposed constructor inputs; never resolved typography.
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
      });
    } else {
      _semanticLiteral = null;
    }
  }

  final DocsVariantRowBodyCase original;
  final int slot;
  late final String? _semanticLiteral;
  bool get supported => original.supportsBody;
  String get key => original.key;
  DocsSurfaceCaptureRequest get request => original.originalRequest;

  Map<String, Object?> get semanticDeclaration {
    final literal = _semanticLiteral;
    if (literal == null) {
      throw StateError('DOCS_AUTHORED_CASE_UNSUPPORTED');
    }
    return (jsonDecode(literal) as Map).cast<String, Object?>();
  }

  /// Compares data only. Calling this with fabricated facts grants nothing.
  void requireSemanticFacts(Map<String, Object?> actual) {
    if (docsSurfaceJsonSha256(actual) !=
        docsSurfaceJsonSha256(semanticDeclaration)) {
      throw StateError('DOCS_AUTHORED_CASE_NORMAL_DECLARATION_CHANGED');
    }
  }

  String get sha256 => docsSurfaceJsonSha256(_declaration());

  Map<String, Object?> _declaration() => {
    'quantityId': DocsAuthoredVariantRowCaseBook.quantity,
    'originalKey': key,
    'slot': slot,
    'originalRequestValueSha256': request.sha256,
    'originalBodyCaseValueSha256': original.caseSha256,
    'originalSelection': supported
        ? original.originalScene.selections.single.toJson()
        : null,
    'semanticDeclaration': supported ? semanticDeclaration : null,
    'unsupportedReason': original.unsupportedReason,
  };

  Map<String, Object?> toJson() => {
    ..._declaration(),
    'authoredCaseSha256': sha256,
    'supported': supported,
    ...kDocsAuthoredCaseUnprovedGates,
  };
}

const kDocsAuthoredCaseUnprovedGates = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};
