import 'dart:convert';

import '../source/docs_original_button_role_registry.dart';
import 'docs_authored_button_declaration.dart';
import 'docs_original_role_source_origin_group.dart';
import 'docs_surface_capture_request.dart';

/// Prefactory declarations for exact original role tuples, never live proof.
/// The original groups, cases, requests and role order remain unchanged.
final class DocsOriginalRoleAuthoredCaseBook {
  factory DocsOriginalRoleAuthoredCaseBook({
    required List<DocsOriginalRoleSourceOriginGroup> originalGroups,
  }) {
    if (originalGroups.isEmpty ||
        originalGroups.map((group) => group.slot).toSet().length !=
            originalGroups.length ||
        originalGroups.map((group) => group.originalKey).toSet().length !=
            originalGroups.length ||
        originalGroups.indexed.any(
          (row) => row.$1 > 0 && row.$2.slot <= originalGroups[row.$1 - 1].slot,
        )) {
      throw const FormatException('Distinct ordered original groups required.');
    }
    return DocsOriginalRoleAuthoredCaseBook._([
      for (final group in originalGroups)
        DocsOriginalRoleAuthoredCaseGroup._fromOriginal(group),
    ]);
  }

  /// Frozen historical comparison does not re-run retired live input guards.
  factory DocsOriginalRoleAuthoredCaseBook.fromJson(
    Object? value, {
    required DocsOriginalRoleAuthoredCaseBook expectedBook,
  }) {
    _requireBookSelectorTypes(value);
    if (docsSurfaceJsonSha256(value) !=
        docsSurfaceJsonSha256(expectedBook.toJson())) {
      throw const FormatException('Changed original-role authored-case book.');
    }
    return DocsOriginalRoleAuthoredCaseBook._(expectedBook.groups);
  }

  DocsOriginalRoleAuthoredCaseBook._(
    Iterable<DocsOriginalRoleAuthoredCaseGroup> groups,
  ) : groups = List.unmodifiable(groups);

  static const profile = 'original-button-role-authored-cases-v1';
  static const namespace = 'docs-original-role-authored-case-control-v1';
  static const kind = 'original-docs-button-role-authored-case-book-v1';
  final List<DocsOriginalRoleAuthoredCaseGroup> groups;

  DocsOriginalRoleAuthoredCaseGroup forGroup(
    DocsOriginalRoleSourceOriginGroup actual,
  ) {
    final matches = groups.where((group) => group.slot == actual.slot).toList();
    if (matches.length != 1) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_FOREIGN_GROUP');
    }
    return matches.single..requireFor(actual);
  }

  String get sha256 => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': kind,
    'profile': profile,
    'groups': [for (final group in groups) group.toJson()],
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

// Semantic digests normalize integer-valued doubles. Wire selectors must still
// retain their exact integer types, including inside frozen group snapshots.
void _requireBookSelectorTypes(Object? value) {
  if (value is! Map ||
      value['schemaVersion'] is! int ||
      value['groups'] is! List) {
    throw const FormatException('Typed original authored-case book required.');
  }
  for (final raw in value['groups']! as List) {
    if (raw is! Map ||
        raw['schemaVersion'] is! int ||
        raw['roles'] is! List ||
        raw['originalGroup'] is! Map) {
      throw const FormatException(
        'Typed original authored-case group required.',
      );
    }
    final original = raw['originalGroup']! as Map;
    if (original['schemaVersion'] is! int ||
        original['slot'] is! int ||
        original['roles'] is! List) {
      throw const FormatException('Typed original source group required.');
    }
    for (final role in original['roles']! as List) {
      if (role is! Map || role['roleSlot'] is! int) {
        throw const FormatException('Integer original source role required.');
      }
    }
    for (final role in raw['roles']! as List) {
      if (role is! Map ||
          role['groupSlot'] is! int ||
          role['roleSlot'] is! int) {
        throw const FormatException('Integer original authored role required.');
      }
    }
  }
}

final class DocsOriginalRoleAuthoredCaseGroup {
  factory DocsOriginalRoleAuthoredCaseGroup._fromOriginal(
    DocsOriginalRoleSourceOriginGroup original,
  ) {
    original.originalCase.requireCurrent();
    if (original.roles.length != original.originalCase.roles.length) {
      throw const FormatException('Complete original role group required.');
    }
    final originalLiteral = jsonEncode(original.toJson());
    final roles = <DocsOriginalRoleAuthoredCase>[];
    for (final (index, recipe) in original.originalCase.roles.indexed) {
      final role = original.roles[index];
      if (role.roleSlot != index ||
          role.sourceRole != recipe.role ||
          role.requestSha256 != recipe.request.sha256 ||
          role.declarationSha256 !=
              docsSurfaceJsonSha256(recipe.declaration())) {
        throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_CHANGED_GROUP');
      }
      roles.add(
        DocsOriginalRoleAuthoredCase._(
          original,
          role,
          jsonEncode(docsAuthoredButtonDeclaration(recipe.selection)),
        ),
      );
    }
    return DocsOriginalRoleAuthoredCaseGroup._(
      original,
      originalLiteral,
      roles,
    );
  }

  DocsOriginalRoleAuthoredCaseGroup._(
    this.original,
    this._originalLiteral,
    Iterable<DocsOriginalRoleAuthoredCase> roles,
  ) : roles = List.unmodifiable(roles);

  final DocsOriginalRoleSourceOriginGroup original;
  final String _originalLiteral;
  final List<DocsOriginalRoleAuthoredCase> roles;
  int get slot => original.slot;
  String get originalKey => original.originalKey;

  void requireFor(DocsOriginalRoleSourceOriginGroup actual) {
    actual.originalCase.requireCurrent();
    if (!identical(original.originalCase, actual.originalCase) ||
        docsSurfaceJsonSha256(actual.toJson()) !=
            docsSurfaceJsonSha256(jsonDecode(_originalLiteral))) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_FOREIGN_GROUP');
    }
  }

  DocsOriginalRoleAuthoredCase forBinding(
    DocsOriginalButtonRoleDeclaration binding,
  ) {
    binding.registry.requireBinding(binding);
    final matches = roles
        .where((role) => role.sourceRole == binding.sourceRole)
        .toList();
    if (!identical(binding.roleCase, original.originalCase) ||
        matches.length != 1) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_FOREIGN_BINDING');
    }
    final role = matches.single;
    if (!identical(
          binding.recipe,
          original.originalCase.roles[role.roleSlot],
        ) ||
        binding.request.sha256 != role.requestSha256 ||
        binding.declarationSha256 != role.declarationSha256) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_CHANGED_BINDING');
    }
    return role;
  }

  String get sha256 => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'original-docs-button-role-authored-case-group-v1',
    'originalGroup': jsonDecode(_originalLiteral),
    'roles': [for (final role in roles) role.toJson()],
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// Immutable constructor-input data for one original (key, sourceRole) tuple.
final class DocsOriginalRoleAuthoredCase {
  DocsOriginalRoleAuthoredCase._(
    this.originalGroup,
    this.originalRole,
    this._semanticLiteral,
  ) : sceneTag = originalGroup.originalCase.scene.tag;

  final DocsOriginalRoleSourceOriginGroup originalGroup;
  final DocsOriginalRoleSourceOriginRoleSlot originalRole;
  final String _semanticLiteral;
  final String sceneTag;
  String get originalKey => originalGroup.originalKey;
  int get groupSlot => originalGroup.slot;
  int get roleSlot => originalRole.roleSlot;
  String get sourceRole => originalRole.sourceRole;
  String get requestSha256 => originalRole.requestSha256;
  String get declarationSha256 => originalRole.declarationSha256;
  Map<String, Object?> get semanticDeclaration =>
      (jsonDecode(_semanticLiteral) as Map).cast<String, Object?>();

  /// Pure data comparison; callers must separately retain actual live guards.
  void requireSemanticFacts(Map<String, Object?> actual) {
    if (docsSurfaceJsonSha256(actual) !=
        docsSurfaceJsonSha256(semanticDeclaration)) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_DECLARATION_CHANGED');
    }
  }

  String get sha256 => docsSurfaceJsonSha256(_declaration());

  Map<String, Object?> _declaration() => {
    'quantityId': 'docs-original-button-role-authored-case-v1',
    'originalKey': originalKey,
    'groupSlot': groupSlot,
    'roleSlot': roleSlot,
    'sourceRole': sourceRole,
    'sceneTag': sceneTag,
    'requestSha256': requestSha256,
    'declarationSha256': declarationSha256,
    'semanticDeclaration': semanticDeclaration,
  };

  Map<String, Object?> toJson() => {
    ..._declaration(),
    'authoredCaseSha256': sha256,
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// Retained data from the known actor's accepted-role read, never a capability.
final class DocsOriginalRoleAuthoredCaseProjection {
  DocsOriginalRoleAuthoredCaseProjection({
    required this.authoredCase,
    required this.runId,
    required this.platform,
    required this.sourceSha256,
    required Map<String, Object?> actualSemanticDeclaration,
    required this.normalSceneFactoryCalls,
  }) : _actualLiteral = jsonEncode(actualSemanticDeclaration) {
    if (runId.trim().isEmpty ||
        !const {'flutter', 'web'}.contains(platform) ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sourceSha256) ||
        normalSceneFactoryCalls != 1) {
      throw const FormatException('Exact accepted original role required.');
    }
    authoredCase.requireSemanticFacts(
      (jsonDecode(_actualLiteral) as Map).cast<String, Object?>(),
    );
  }

  factory DocsOriginalRoleAuthoredCaseProjection.fromJson(
    Object? value, {
    required DocsOriginalRoleAuthoredCase authoredCase,
  }) {
    if (value is! Map ||
        value['schemaVersion'] is! int ||
        value['groupSlot'] is! int ||
        value['roleSlot'] is! int ||
        value['runId'] is! String ||
        value['platform'] is! String ||
        value['sourceSha256'] is! String ||
        value['semanticDeclaration'] is! Map ||
        value['normalSceneFactoryCalls'] is! int) {
      throw const FormatException('Literal original authored role required.');
    }
    final result = DocsOriginalRoleAuthoredCaseProjection(
      authoredCase: authoredCase,
      runId: value['runId']! as String,
      platform: value['platform']! as String,
      sourceSha256: value['sourceSha256']! as String,
      actualSemanticDeclaration: (value['semanticDeclaration']! as Map)
          .cast<String, Object?>(),
      normalSceneFactoryCalls: value['normalSceneFactoryCalls']! as int,
    );
    if (docsSurfaceJsonSha256(value) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Changed original authored-role projection.');
    }
    return result;
  }

  final DocsOriginalRoleAuthoredCase authoredCase;
  final String runId;
  final String platform;
  final String sourceSha256;
  final int normalSceneFactoryCalls;
  final String _actualLiteral;
  String get sha256 => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'historical-docs-original-role-authored-case-projection-v1',
    'namespace': DocsOriginalRoleAuthoredCaseBook.namespace,
    'scope': 'accepted-normal-original-role-authored-case-only',
    'runId': runId,
    'originalKey': authoredCase.originalKey,
    'groupSlot': authoredCase.groupSlot,
    'roleSlot': authoredCase.roleSlot,
    'sourceRole': authoredCase.sourceRole,
    'platform': platform,
    'authoredCaseSha256': authoredCase.sha256,
    'requestSha256': authoredCase.requestSha256,
    'declarationSha256': authoredCase.declarationSha256,
    'sourceSha256': sourceSha256,
    'normalEntry': platform == 'flutter'
        ? 'NativeDocsSceneFrameMount._mount'
        : authoredCase.sceneTag == 'VariantRow'
        ? 'buildWebDocsVariantRow'
        : 'renderWebScene',
    'normalSceneFactoryCalls': normalSceneFactoryCalls,
    'internalPropsFactoryCalls': 'unobserved',
    'semanticDeclaration': jsonDecode(_actualLiteral),
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// One retained role outcome; a failed later read never erases its prefix.
final class DocsOriginalRoleAuthoredCaseResult {
  DocsOriginalRoleAuthoredCaseResult({
    required this.authoredCase,
    required this.status,
    DocsOriginalRoleAuthoredCaseProjection? projection,
    this.failure,
  }) : _projectionLiteral = projection == null
           ? null
           : jsonEncode(projection.toJson()) {
    if (!const {'not-attempted', 'completed', 'failed'}.contains(status) ||
        (projection != null &&
            !identical(projection.authoredCase, authoredCase)) ||
        (status == 'completed' && (projection == null || failure != null)) ||
        (status == 'not-attempted' &&
            (projection != null || failure != null)) ||
        (status == 'failed' && (failure == null || failure!.trim().isEmpty))) {
      throw const FormatException(
        'Exact original authored-role outcome required.',
      );
    }
  }

  final DocsOriginalRoleAuthoredCase authoredCase;
  final String status;
  final String? _projectionLiteral;
  final String? failure;

  DocsOriginalRoleAuthoredCaseProjection? get projection =>
      _projectionLiteral == null
      ? null
      : DocsOriginalRoleAuthoredCaseProjection.fromJson(
          jsonDecode(_projectionLiteral),
          authoredCase: authoredCase,
        );

  Map<String, Object?> toJson() => {
    'roleSlot': authoredCase.roleSlot,
    'sourceRole': authoredCase.sourceRole,
    'requestSha256': authoredCase.requestSha256,
    'declarationSha256': authoredCase.declarationSha256,
    'authoredCaseSha256': authoredCase.sha256,
    'status': status,
    'projectionLiteral': _projectionLiteral,
    'failure': failure,
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// Historical complete-order envelope, including every unattempted suffix.
final class DocsOriginalRoleAuthoredCaseProjectionGroup {
  DocsOriginalRoleAuthoredCaseProjectionGroup({
    required this.group,
    required this.runId,
    required this.platform,
    required Iterable<DocsOriginalRoleAuthoredCaseResult> roles,
    this.failure,
  }) : roles = List.unmodifiable(roles) {
    if (runId.trim().isEmpty ||
        !const {'flutter', 'web'}.contains(platform) ||
        this.roles.length != group.roles.length) {
      throw const FormatException(
        'Complete ordered authored-role results required.',
      );
    }
    var prefixEnded = false;
    var sawFailure = false;
    for (final (index, result) in this.roles.indexed) {
      final projection = result.projection;
      if (!identical(result.authoredCase, group.roles[index]) ||
          (projection != null &&
              (projection.runId != runId || projection.platform != platform)) ||
          (result.status == 'completed' && prefixEnded) ||
          (result.status == 'failed' && (prefixEnded || sawFailure))) {
        throw const FormatException(
          'Authored-role prefix or identity changed.',
        );
      }
      if (result.status != 'completed') prefixEnded = true;
      if (result.status == 'failed') sawFailure = true;
    }
    if (prefixEnded != (failure != null && failure!.trim().isNotEmpty) ||
        (!prefixEnded && failure != null)) {
      throw const FormatException(
        'Incomplete authored-role failure must remain explicit.',
      );
    }
  }

  factory DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
    Object? value, {
    required DocsOriginalRoleAuthoredCaseGroup expectedGroup,
  }) {
    if (value is! Map ||
        value['schemaVersion'] is! int ||
        value['slot'] is! int ||
        value['runId'] is! String ||
        value['platform'] is! String ||
        value['roles'] is! List ||
        (value['roles']! as List).length != expectedGroup.roles.length ||
        (value['failure'] != null && value['failure'] is! String)) {
      throw const FormatException(
        'Literal ordered authored-role group required.',
      );
    }
    final results = <DocsOriginalRoleAuthoredCaseResult>[];
    for (final (index, raw) in (value['roles']! as List).indexed) {
      if (raw is! Map ||
          raw['roleSlot'] is! int ||
          raw['status'] is! String ||
          (raw['projectionLiteral'] != null &&
              raw['projectionLiteral'] is! String) ||
          (raw['failure'] != null && raw['failure'] is! String)) {
        throw const FormatException(
          'Literal original authored-role result required.',
        );
      }
      final literal = raw['projectionLiteral'] as String?;
      results.add(
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: expectedGroup.roles[index],
          status: raw['status']! as String,
          projection: literal == null
              ? null
              : DocsOriginalRoleAuthoredCaseProjection.fromJson(
                  jsonDecode(literal),
                  authoredCase: expectedGroup.roles[index],
                ),
          failure: raw['failure'] as String?,
        ),
      );
    }
    final result = DocsOriginalRoleAuthoredCaseProjectionGroup(
      group: expectedGroup,
      runId: value['runId']! as String,
      platform: value['platform']! as String,
      roles: results,
      failure: value['failure'] as String?,
    );
    if (docsSurfaceJsonSha256(value) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException(
        'Changed original authored-role group snapshot.',
      );
    }
    return result;
  }

  final DocsOriginalRoleAuthoredCaseGroup group;
  final String runId;
  final String platform;
  final List<DocsOriginalRoleAuthoredCaseResult> roles;
  final String? failure;
  String get sha256 => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'historical-docs-original-role-authored-case-group-v1',
    'namespace': DocsOriginalRoleAuthoredCaseBook.namespace,
    'scope': 'accepted-normal-original-role-authored-case-only',
    'runId': runId,
    'slot': group.slot,
    'originalKey': group.originalKey,
    'platform': platform,
    'authoredGroupSha256': group.sha256,
    'roles': [for (final role in roles) role.toJson()],
    'failure': failure,
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}
