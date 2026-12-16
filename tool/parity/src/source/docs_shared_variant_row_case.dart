import 'dart:convert';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

import '../model/docs_surface_capture_request.dart';
import '../model/docs_variant_row_body.dart';
import 'docs_live_source_case.dart';
import 'docs_variant_row_surface.dart';

/// Original source declarations, not authentication or renderer observations.
/// Resolving visits the whole book and never constructs a component or a value.
final class DocsSharedVariantRowCaseRegistry
    implements DocsLiveSourceCaseRegistry {
  /// Resolves every original case from its actual retained parsed scene.
  factory DocsSharedVariantRowCaseRegistry({
    required DocsVariantRowBodyBook book,
    required Map<String, DocsScene> scenesByVariant,
  }) {
    final variants = book.cases
        .map((bodyCase) => bodyCase.originalRequest.descriptor['variant'])
        .toSet();
    if (scenesByVariant.length != variants.length ||
        !variants.containsAll(scenesByVariant.keys)) {
      throw const FormatException('Whole original scene roster required.');
    }
    final registry = DocsSharedVariantRowCaseRegistry._(book);
    for (final bodyCase in book.cases) {
      final scene =
          scenesByVariant[bodyCase.originalRequest.descriptor['variant']]!;
      bodyCase.requireScene(scene);
      if (!bodyCase.supportsBody) continue;
      final recipe = DocsVariantRowSurfaceRecipe(
        bodyCase: bodyCase,
        scene: scene,
      );
      final selection = scene.selections.single;
      if (selection.kind != PreviewSelectionKind.props ||
          selection.component != 'button' ||
          selection.name != null ||
          PreviewSelection.attributes(scene.attributes).identity !=
              selection.identity) {
        throw const FormatException('Original singleton selection changed.');
      }
      final declaration = <String, Object?>{
        'schemaVersion': 1,
        'kind': 'original-VariantRow-Button-source-declaration',
        'scene': jsonDecode(scene.identity),
        'selection': selection.toJson(),
        'recipe': DocsVariantRowSurfaceRecipe.recipe,
        'normalSources': {
          for (final source in book.sources.entries)
            source.key: source.value.toJson(),
        },
        'roles': _kRoles,
      };
      final binding = DocsSharedVariantRowCase._(
        registry,
        bodyCase,
        scene,
        recipe,
        docsSurfaceJsonSha256(declaration),
        jsonEncode(declaration),
      );
      registry._bindings[bodyCase.key] = binding;
    }
    return registry;
  }

  DocsSharedVariantRowCaseRegistry._(this.book);

  /// The unchanged whole body book, including every unsupported original row.
  final DocsVariantRowBodyBook book;
  final _bindings = <String, DocsSharedVariantRowCase>{};

  @override
  Iterable<DocsSurfaceCaptureRequest> get originalRequests =>
      book.originalBook.requests;

  /// Supported declarations in original order; this is not an execution filter.
  List<DocsSharedVariantRowCase> get supportedCases =>
      List.unmodifiable(_bindings.values);

  /// Resolves only an original object belonging to this exact registry/book.
  DocsSharedVariantRowCase bindingForCase(DocsVariantRowBodyCase bodyCase) {
    final binding = forKey(bodyCase.key);
    if (!identical(binding.bodyCase, bodyCase)) {
      throw StateError('DOCS_SHARED_VARIANT_ROW_FOREIGN_CASE');
    }
    return binding;
  }

  /// Looks up an existing declaration; it cannot enroll an endpoint or a read.
  DocsSharedVariantRowCase forKey(String key) {
    final binding = _bindings[key];
    if (binding == null) {
      throw StateError('DOCS_SHARED_VARIANT_ROW_UNSUPPORTED');
    }
    binding.requireCurrent();
    return binding;
  }

  /// Checks identity before any live transaction uses this source declaration.
  @override
  void requireBinding(DocsSharedVariantRowCase binding) {
    requireBindingIdentity(binding);
    binding.requireCurrent();
  }

  /// Historical lookup retains identity without asserting current source state.
  @override
  void requireBindingIdentity(DocsSharedVariantRowCase binding) {
    if (!identical(binding.registry, this) ||
        !identical(_bindings[binding.key], binding)) {
      throw StateError('DOCS_SHARED_VARIANT_ROW_FOREIGN_REGISTRY');
    }
  }
}

/// A non-JSON binding to the original parsed scene and request objects.
final class DocsSharedVariantRowCase implements DocsLiveSourceCaseDeclaration {
  DocsSharedVariantRowCase._(
    this.registry,
    this.bodyCase,
    this.originalScene,
    this._recipe,
    this.declarationSha256,
    this._declaration,
  );

  /// The controller-selected source registry, compared by actual identity.
  @override
  final DocsSharedVariantRowCaseRegistry registry;

  /// The exact original case retained by that registry.
  final DocsVariantRowBodyCase bodyCase;

  /// The exact parsed scene to pass into the sole normal factory.
  final DocsScene originalScene;
  final DocsVariantRowSurfaceRecipe _recipe;

  /// A declaration digest only; matching it never grants live authority.
  @override
  final String declarationSha256;
  final String _declaration;

  /// Original request identity; no reconstructed equal request is accepted.
  @override
  DocsSurfaceCaptureRequest get request => bodyCase.originalRequest;

  /// The unchanged original row key, including theme and style.
  @override
  String get key => bodyCase.key;

  @override
  String? get sourceRole => null;

  /// Revalidates original source inputs without replaying their factory.
  @override
  void requireCurrent() {
    _recipe.requireFor(bodyCase, originalScene);
    _recipe.requireRequest(request);
  }

  /// Historical declaration data has no enrollment or acceptance method.
  Map<String, Object?> declaration() => {
    'declarationSha256': declarationSha256,
    'declaration': jsonDecode(_declaration),
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'pairEligible': false,
  };
}

// These are the existing normal role recipes, never design/scalar defaults.
const _kRoles = <String, Object?>{
  'web': {
    'normalEntry': 'renderWebScene',
    'geometry': 'original-Button-DomElement',
    'paint': 'same-original-Button-DomElement',
    'text': 'original-Button.child-Text-own-leaf',
  },
  'flutter': {
    'normalEntry': 'renderFlutterScene',
    'geometry': 'original-Button-RenderBox',
    'paint': 'unique-production-DecoratedBox',
    'padding': 'actual-retained-RenderPadding',
    'text': 'original-Button.child-Text-RichText-RenderParagraph',
  },
};
