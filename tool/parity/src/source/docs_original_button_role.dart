import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_observation.dart';
import '../model/property_field.dart';
import 'docs_capture_surface.dart';

/// One source-declared original Button role. No expected measured values.
/// The original descriptor and the legacy Playground contract stay unchanged.
final class DocsOriginalButtonRoleRecipe {
  factory DocsOriginalButtonRoleRecipe({
    required DocsSurfaceCaptureRequest originalRequest,
    required DocsScene scene,
    required int selectionIndex,
  }) {
    final count = switch (scene.tag) {
      'SizeSpec' => 6,
      'Card' => 1,
      'VariantRow' => 1,
      _ => throw const FormatException(
        'Original SizeSpec, Card or declared VariantRow required.',
      ),
    };
    if (scene.attributes['component'] != 'button' ||
        scene.selections.length != count ||
        selectionIndex < 0 ||
        selectionIndex >= count ||
        originalRequest.descriptor['component'] != 'button' ||
        originalRequest.descriptor['variant'] != scene.reference) {
      throw const FormatException('Original Button scene and role required.');
    }
    if (scene.tag == 'VariantRow' &&
        originalButtonVariantRowName(scene) == null) {
      throw const FormatException(
        'Only original declared Button VariantRows are supported.',
      );
    }
    final selection = scene.selections[selectionIndex];
    if (selection.kind != PreviewSelectionKind.props ||
        selection.component != 'button' ||
        (scene.tag == 'VariantRow' &&
            selection.props['variant'] !=
                originalButtonVariantRowName(scene))) {
      throw const FormatException('Original Button props selection required.');
    }
    // Original ProbeSpec.toJson serializes its field set in name order.
    final fields = PropertyField.values.map((field) => field.name).toList()
      ..sort();
    final probes = originalRequest.descriptor['probes'];
    if (probes is! List ||
        probes.isEmpty ||
        probes.any(
          (probe) =>
              probe is! Map ||
              docsSurfaceJsonSha256(probe['fields']) !=
                  docsSurfaceJsonSha256(fields),
        )) {
      throw const FormatException(
        'Original complete ordered field17 required.',
      );
    }
    final id = originalRequest.identity.toJson();
    final valueSha = DocsCaptureSurface(
      scene,
      sourceComponent: 'button',
    ).sceneValueSha256;
    if (id['quantityId'] != quantity ||
        id['recipeVersion'] != 1 ||
        id['sceneValueSha256'] != valueSha) {
      throw const FormatException(
        'Original selected-surface request required.',
      );
    }
    final role = switch (scene.tag) {
      'SizeSpec' => 'size-row:$selectionIndex.preview',
      'VariantRow' => 'variant-${originalButtonVariantRowName(scene)!}.preview',
      _ => 'card-preview',
    };
    final path = List<int>.unmodifiable([
      if (scene.tag == 'SizeSpec') selectionIndex else 0,
      0,
    ]);
    final parentContext = originalRequest.context.toJson();
    final request = DocsSurfaceCaptureRequest(
      captureId: originalRequest.captureId,
      descriptor: originalRequest.descriptor,
      identity: DocsSurfaceIdentity(
        quantityId: quantity,
        recipeVersion: 1,
        sceneValueSha256: valueSha,
        descriptorSha256: _text(id['descriptorSha256']),
        sourceHead: _text(id['sourceHead']),
        sourceTree: _text(id['sourceTree']),
        // A parent's case reference does not authenticate a selected role.
        sharedCaseId: null,
        sharedCaseSha256: null,
      ),
      context: DocsSurfaceContext(
        themeMode: _text(parentContext['themeMode']),
        style: _text(parentContext['style']),
        interactionCase: _text(parentContext['interactionCase']),
        semanticCheckpoint: _text(parentContext['semanticCheckpoint']),
        settlingPolicy: _text(parentContext['settlingPolicy']),
        constraintPolicyId: 'original-docs-button-role-layout-v1',
        constraintParameters: {
          'originalContext': parentContext,
          'sceneReference': scene.reference,
          'sceneTag': scene.tag,
          'selectionIndex': selectionIndex,
          'sourceRole': role,
          'pathFromFrame': path,
          if (scene.tag == 'VariantRow')
            'pathScope':
                'source-role-path-not-Native-responsive-render-child-indices',
          'selection': selection.toJson(),
        },
      ),
      dependencies: originalRequest.dependencies,
    );
    return DocsOriginalButtonRoleRecipe._(
      originalRequest,
      scene,
      selectionIndex,
      selection,
      role,
      path,
      request,
    );
  }

  DocsOriginalButtonRoleRecipe._(
    this.originalRequest,
    this.scene,
    this.selectionIndex,
    this.selection,
    this.role,
    this.pathFromFrame,
    this.request,
  ) : _selections = scene.selections,
      _sceneSha = docsSurfaceJsonSha256(scene.toJson()),
      _originalRequestSha = originalRequest.sha256,
      _requestSha = request.sha256;

  static const quantity = 'docs-selected-component-surface-v1';
  static const recipe = 'original-docs-Button-plainText-role-v1';
  final DocsSurfaceCaptureRequest originalRequest;
  final DocsScene scene;
  final int selectionIndex;
  final PreviewSelection selection;
  final String role;
  final List<int> pathFromFrame;
  final DocsSurfaceCaptureRequest request;
  final List<PreviewSelection> _selections;
  final String _sceneSha;
  final String _originalRequestSha;
  final String _requestSha;
  bool _retired = false;
  String get originalKey => originalRequest.key;

  void requireCurrent() {
    try {
      if (_retired ||
          !identical(scene.selections, _selections) ||
          !identical(scene.selections[selectionIndex], selection) ||
          docsSurfaceJsonSha256(scene.toJson()) != _sceneSha ||
          originalRequest.sha256 != _originalRequestSha ||
          request.sha256 != _requestSha) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED');
      }
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  void requireFor(DocsScene actualScene, String actualRole) {
    requireCurrent();
    if (!identical(actualScene, scene) || actualRole != role) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_INPUT');
    }
  }

  void requireRequest(DocsSurfaceCaptureRequest actual) {
    requireCurrent();
    if (!identical(actual, request) || actual.sha256 != _requestSha) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_REQUEST');
    }
  }

  Map<String, Object?> declaration() {
    requireCurrent();
    final parent = originalRequest.identity.toJson();
    return {
      'recipe': recipe,
      'quantityId': quantity,
      'originalEntryKey': originalKey,
      'sourceRole': role,
      'selectionIndex': selectionIndex,
      'pathFromFrame': pathFromFrame,
      if (scene.tag == 'VariantRow')
        'pathScope':
            'source-role-path-not-Native-responsive-render-child-indices',
      'selection': selection.toJson(),
      'sceneReference': scene.reference,
      'sceneMetadataSha256': _sceneSha,
      'originalRequestSha256': _originalRequestSha,
      'requestSha256': _requestSha,
      'originalSharedCaseId': parent['sharedCaseId'],
      'originalSharedCaseSha256': parent['sharedCaseSha256'],
      'roleSharedCaseAvailable': false,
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
}

/// Per-parent role requests; original MatrixEntry keys are never replaced.
/// Collector rows keep (originalKey, role) tuples, never replacement cases.
final class DocsOriginalButtonRoleCase {
  factory DocsOriginalButtonRoleCase({
    required DocsSurfaceCaptureRequest originalRequest,
    required DocsScene scene,
  }) => DocsOriginalButtonRoleCase._(originalRequest, scene, [
    for (var i = 0; i < (scene.tag == 'SizeSpec' ? 6 : 1); i++)
      DocsOriginalButtonRoleRecipe(
        originalRequest: originalRequest,
        scene: scene,
        selectionIndex: i,
      ),
  ]);

  DocsOriginalButtonRoleCase._(
    this.originalRequest,
    this.scene,
    List<DocsOriginalButtonRoleRecipe> roles,
  ) : roles = List.unmodifiable(roles);

  factory DocsOriginalButtonRoleCase.fromJson(Object? value) {
    if (value is! Map ||
        value.length != 4 ||
        !value.keys.toSet().containsAll({
          'schemaVersion',
          'originalRequest',
          'originalScene',
          'roles',
        }) ||
        value['schemaVersion'] != 1 ||
        value['originalScene'] is! Map) {
      throw const FormatException('Closed original Button role case required.');
    }
    final result = DocsOriginalButtonRoleCase(
      originalRequest: DocsSurfaceCaptureRequest.fromJson(
        value['originalRequest'],
      ),
      scene: DocsScene.fromJson((value['originalScene']! as Map).cast()),
    );
    if (docsSurfaceJsonSha256(value) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Original Button role case changed.');
    }
    return result;
  }

  final DocsSurfaceCaptureRequest originalRequest;
  final DocsScene scene;
  final List<DocsOriginalButtonRoleRecipe> roles;
  String get originalKey => originalRequest.key;

  void requireCurrent() {
    for (final role in roles) {
      role.requireFor(scene, role.role);
    }
  }

  /// Bind once during initialization to the actual normal factory scene.
  /// Equality here is declared input correspondence, never source proof.
  DocsOriginalButtonRoleCase forActualScene(DocsScene actualScene) {
    requireCurrent();
    if (docsSurfaceJsonSha256(actualScene.toJson()) !=
        docsSurfaceJsonSha256(scene.toJson())) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_SCENE_CHANGED');
    }
    return DocsOriginalButtonRoleCase(
      originalRequest: originalRequest,
      scene: actualScene,
    );
  }

  Map<String, Object?> toJson() {
    requireCurrent();
    return {
      'schemaVersion': 1,
      'originalRequest': originalRequest.toJson(),
      'originalScene': scene.toJson(),
      'roles': [for (final role in roles) role.declaration()],
    };
  }
}

String _text(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('Closed original role input required.');
  }
  return value;
}

/// A source catalog identity, not a replacement MatrixEntry or measured value.
const kOriginalPrimaryVariantRowReference =
    'docs-v2-daf0078dab52b7a9b88d2e26e188ae75';

/// Exact source catalog declarations, not replacement entries or body data.
const kOriginalButtonVariantRowReferences = <String, String>{
  'primary': 'docs-v2-daf0078dab52b7a9b88d2e26e188ae75',
  'secondary': 'docs-v2-b5495d591ac22f93ed0eabfacdb69c47',
  'tonal': 'docs-v2-376457f4ad0ed032af6c02b5e1fbd5af',
  'outline': 'docs-v2-a0616c418022e4819ec914ef6bce898d',
  'ghost': 'docs-v2-a488004db2bc500ca7c56478ada0d01c',
  'plain': 'docs-v2-2d10a7a08f04f42006c440db2e99cd1f',
  'destructive': 'docs-v2-a4d3c6aba02ee641150f017faa679605',
};

/// Check the complete original scene reference and its declared props role.
/// Supplied icon slots remain the original normal factory's declarations.
String? originalButtonVariantRowName(DocsScene scene) {
  final name = scene.attributes['name'];
  final reference = kOriginalButtonVariantRowReferences[name];
  if (name == null ||
      reference == null ||
      scene.tag != 'VariantRow' ||
      scene.reference != reference ||
      scene.attributes['component'] != 'button' ||
      scene.selections.length != 1) {
    return null;
  }
  final selection = scene.selections.single;
  final expected = name == 'destructive'
      ? const {'variant': 'destructive', 'leading': 'trash-2'}
      : {'variant': name};
  if (selection.kind != PreviewSelectionKind.props ||
      selection.component != 'button' ||
      docsSurfaceJsonSha256(selection.props) !=
          docsSurfaceJsonSha256(expected)) {
    return null;
  }
  return name;
}

/// New execution cohorts are declared before observing either platform.
/// Existing SizeSpec/Card callers keep their existing input validation.
void requireOriginalVariantRowRoleCohort(
  List<DocsOriginalButtonRoleCase> cases,
) {
  if (!cases.any((c) => c.scene.tag == 'VariantRow')) {
    return;
  }
  final refs = [
    'docs-v2-46269d9ade25d02d3b65b1a8f35b3b70',
    'docs-v2-a37bdf19d0d983e7c0027788f76202f1',
    ...kOriginalButtonVariantRowReferences.values,
  ];
  final full = [
    for (final reference in refs)
      for (final theme in ['light', 'dark'])
        for (final style in [
          'defaultStyle',
          'liquidGlass',
          'neoBrutalism',
          'claymorphism',
          'neumorphism',
        ])
          'button-$reference-$theme-$style',
  ];
  final expected = switch (cases.length) {
    10 => full.sublist(20, 30),
    30 => full.sublist(0, 30),
    90 => full,
    _ => throw const FormatException(
      'Original primary10, expanded30 or allVariant90 cohort required.',
    ),
  };
  if (cases.indexed.any((row) => row.$2.originalKey != expected[row.$1]) ||
      cases.indexed.any(
        (row) =>
            row.$2.scene.tag !=
            (cases.length == 10 || row.$1 >= 20
                ? 'VariantRow'
                : row.$1 < 10
                ? 'SizeSpec'
                : 'Card'),
      )) {
    throw const FormatException(
      'Original ordered theme/style role cohort changed.',
    );
  }
  if (cases.map((c) => c.originalRequest.captureId).toSet().length != 1 ||
      cases
              .map((c) => c.originalRequest.identity.toJson()['sourceHead'])
              .toSet()
              .length !=
          1 ||
      cases
              .map((c) => c.originalRequest.identity.toJson()['sourceTree'])
              .toSet()
              .length !=
          1) {
    throw const FormatException(
      'One original role capture/source epoch required.',
    );
  }
  const styles = [
    'defaultStyle',
    'liquidGlass',
    'neoBrutalism',
    'claymorphism',
    'neumorphism',
  ];
  for (final (i, roleCase) in cases.indexed) {
    roleCase.requireCurrent();
    final axis = i % 10;
    final descriptor = roleCase.originalRequest.descriptor;
    final referenceIndex = cases.length == 10 ? 2 : i ~/ 10;
    if (descriptor['variant'] != refs[referenceIndex] ||
        descriptor['theme'] != (axis < 5 ? 'light' : 'dark') ||
        descriptor['surfaceStyle'] != styles[axis % 5]) {
      throw const FormatException(
        'Declared original theme/style order changed.',
      );
    }
  }
}
