import 'dart:convert';

import '../model/docs_surface_capture_request.dart';
import 'docs_live_source_case.dart';
import 'docs_original_button_role.dart';

/// Source declarations retaining the original prefactory cases and recipes.
/// The roster retains every original SizeSpec, Card and VariantRow role.
final class DocsOriginalButtonRoleRegistry
    implements DocsLiveSourceCaseRegistry {
  factory DocsOriginalButtonRoleRegistry({
    required List<DocsOriginalButtonRoleCase> cases,
  }) {
    if (cases.isEmpty) {
      throw const FormatException('Original Button role roster required.');
    }
    final registry = DocsOriginalButtonRoleRegistry._(List.unmodifiable(cases));
    final keys = <String>{};
    for (final roleCase in registry.cases) {
      roleCase.requireCurrent();
      if (!keys.add(roleCase.originalKey)) {
        throw const FormatException('Duplicate original Button role case.');
      }
      final declarations = <DocsOriginalButtonRoleDeclaration>[];
      for (final recipe in roleCase.roles) {
        final declaration = recipe.declaration();
        declarations.add(
          DocsOriginalButtonRoleDeclaration._(
            registry,
            roleCase,
            recipe,
            docsSurfaceJsonSha256(declaration),
            jsonEncode(declaration),
          ),
        );
      }
      registry._byCase[roleCase] = List.unmodifiable(declarations);
      for (final binding in declarations) {
        registry._bindings[(binding.key, binding.sourceRole)] = binding;
      }
    }
    return registry;
  }

  DocsOriginalButtonRoleRegistry._(this.cases)
    : originalRequests = List.unmodifiable([
        for (final roleCase in cases)
          for (final recipe in roleCase.roles) recipe.request,
      ]);

  /// Exact original case objects in unchanged catalog order.
  final List<DocsOriginalButtonRoleCase> cases;
  @override
  final List<DocsSurfaceCaptureRequest> originalRequests;
  final _byCase =
      Map<
        DocsOriginalButtonRoleCase,
        List<DocsOriginalButtonRoleDeclaration>
      >.identity();
  final _bindings =
      <DocsLiveSourceSlotKey, DocsOriginalButtonRoleDeclaration>{};

  /// Every retained source declaration in original case and role order.
  List<DocsOriginalButtonRoleDeclaration> get supportedCases =>
      List.unmodifiable(_bindings.values);

  /// Exact original declarations, retaining each case's complete role order.
  List<DocsOriginalButtonRoleDeclaration> bindingsForCase(
    DocsOriginalButtonRoleCase roleCase,
  ) {
    final declarations = _byCase[roleCase];
    if (declarations == null) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION');
    }
    declarations.forEach(requireBinding);
    return declarations;
  }

  /// Single-role convenience lookup; a SizeSpec requires an explicit role.
  DocsOriginalButtonRoleDeclaration bindingForCase(
    DocsOriginalButtonRoleCase roleCase,
  ) {
    final declarations = bindingsForCase(roleCase);
    if (declarations.length != 1) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_AMBIGUOUS_DECLARATION');
    }
    return declarations.single;
  }

  DocsOriginalButtonRoleDeclaration bindingForRole(
    DocsOriginalButtonRoleCase roleCase,
    DocsOriginalButtonRoleRecipe recipe,
  ) {
    final declarations = _byCase[roleCase];
    if (declarations == null ||
        !roleCase.roles.any((value) => identical(value, recipe))) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION');
    }
    final binding = _bindings[(roleCase.originalKey, recipe.role)];
    if (binding == null) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_UNSUPPORTED_ORIGIN');
    }
    requireBinding(binding);
    return binding;
  }

  @override
  void requireBinding(DocsOriginalButtonRoleDeclaration binding) {
    requireBindingIdentity(binding);
    binding.requireCurrent();
  }

  @override
  void requireBindingIdentity(DocsOriginalButtonRoleDeclaration binding) {
    if (!identical(binding.registry, this) ||
        !identical(_bindings[(binding.key, binding.sourceRole)], binding) ||
        !_byCase[binding.roleCase]!.any(
          (value) => identical(value, binding),
        )) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_REGISTRY');
    }
  }
}

/// Exact original selected-role input, without a synthetic shared-body case.
final class DocsOriginalButtonRoleDeclaration
    implements DocsLiveSourceCaseDeclaration {
  DocsOriginalButtonRoleDeclaration._(
    this.registry,
    this.roleCase,
    this.recipe,
    this.declarationSha256,
    this._declaration,
  );

  @override
  final DocsOriginalButtonRoleRegistry registry;
  final DocsOriginalButtonRoleCase roleCase;
  final DocsOriginalButtonRoleRecipe recipe;
  @override
  final String declarationSha256;
  final String _declaration;

  @override
  String get key => roleCase.originalKey;
  @override
  String get sourceRole => recipe.role;
  @override
  DocsSurfaceCaptureRequest get request => recipe.request;

  @override
  void requireCurrent() {
    roleCase.requireCurrent();
    recipe.requireFor(roleCase.scene, sourceRole);
    recipe.requireRequest(request);
  }

  /// Historical declaration data carries no enrollment or acceptance operation.
  Map<String, Object?> declaration() => {
    'declarationSha256': declarationSha256,
    'declaration': jsonDecode(_declaration),
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
    'pairEligible': false,
  };
}
