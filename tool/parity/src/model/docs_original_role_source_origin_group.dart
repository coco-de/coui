import 'dart:convert';

import '../source/docs_live_source_run.dart' show DocsLiveSourceHistory;
import '../source/docs_original_button_role.dart';
import '../source/docs_original_button_role_registry.dart';
import 'docs_source_origin_projection.dart';
import 'docs_surface_capture_request.dart';
import 'property_field.dart';

/// Frozen prefactory correlation data. No decoded value grants live admission.
final class DocsOriginalRoleSourceOriginGroup {
  factory DocsOriginalRoleSourceOriginGroup.fromCase(
    DocsOriginalButtonRoleCase roleCase, {
    required int slot,
  }) {
    roleCase.requireCurrent();
    return DocsOriginalRoleSourceOriginGroup._(
      roleCase,
      slot,
      roleCase.originalKey,
      [
        for (final (index, recipe) in roleCase.roles.indexed)
          DocsOriginalRoleSourceOriginRoleSlot._(
            index,
            recipe.role,
            recipe.request.sha256,
            docsSurfaceJsonSha256(recipe.declaration()),
            recipe.request.dependencies,
          ),
      ],
    );
  }

  /// Uses the exact complete bindings already chosen by Root before a factory.
  factory DocsOriginalRoleSourceOriginGroup.fromBindings(
    List<DocsOriginalButtonRoleDeclaration> bindings, {
    required int slot,
  }) {
    if (bindings.isEmpty) {
      throw const FormatException('Complete original role bindings required.');
    }
    final roleCase = bindings.first.roleCase;
    final registry = bindings.first.registry;
    if (bindings.length != roleCase.roles.length) {
      throw const FormatException('Complete original role bindings required.');
    }
    roleCase.requireCurrent();
    for (final (index, binding) in bindings.indexed) {
      registry.requireBindingIdentity(binding);
      if (!identical(binding.roleCase, roleCase) ||
          !identical(binding.recipe, roleCase.roles[index]) ||
          !identical(binding.request, roleCase.roles[index].request)) {
        throw StateError('DOCS_ORIGINAL_ROLE_GROUP_FOREIGN_BINDING');
      }
    }
    return DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: slot);
  }

  /// Compares retained snapshot data, including after owner retirement.
  factory DocsOriginalRoleSourceOriginGroup.fromJson(
    Object? value, {
    required DocsOriginalRoleSourceOriginGroup expectedGroup,
  }) {
    final data = _object(value);
    final expected = expectedGroup.toJson();
    _keys(data, expected.keys.toSet());
    if (data['schemaVersion'] is! int ||
        data['slot'] is! int ||
        data['roles'] is! List ||
        (data['roles']! as List).length != expectedGroup.roles.length ||
        docsSurfaceJsonSha256(data) != docsSurfaceJsonSha256(expected)) {
      throw const FormatException('Original role group snapshot changed.');
    }
    for (final (index, value) in (data['roles']! as List).indexed) {
      final row = _object(value);
      _keys(row, expectedGroup.roles[index].toJson().keys.toSet());
      _requireRole(row, expectedGroup.roles[index]);
    }
    return DocsOriginalRoleSourceOriginGroup._(
      expectedGroup.originalCase,
      expectedGroup.slot,
      expectedGroup.originalKey,
      expectedGroup.roles,
    );
  }

  DocsOriginalRoleSourceOriginGroup._(
    this.originalCase,
    this.slot,
    this.originalKey,
    Iterable<DocsOriginalRoleSourceOriginRoleSlot> roles,
  ) : roles = List.unmodifiable(roles) {
    _slot(slot);
    _text(originalKey);
    if (this.roles.isEmpty ||
        this.roles.map((role) => role.sourceRole).toSet().length !=
            this.roles.length ||
        this.roles.indexed.any((row) => row.$2.roleSlot != row.$1)) {
      throw const FormatException('Complete ordered role slots required.');
    }
  }

  static const profile = 'original-button-role-groups-v1';
  static const kind = 'original-docs-button-role-source-origin-group-v2';
  static const maximumWireBytes = 16777216;

  /// Retained setup input only; decoding never constructs or guards a case.
  final DocsOriginalButtonRoleCase originalCase;
  final int slot;
  final String originalKey;
  final List<DocsOriginalRoleSourceOriginRoleSlot> roles;

  Map<String, Object?> toJson() => {
    'schemaVersion': 2,
    'kind': kind,
    'profile': profile,
    'slot': slot,
    'originalKey': originalKey,
    'roles': [for (final role in roles) role.toJson()],
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// Original role correlation and frozen dependency data, never an owner slot.
final class DocsOriginalRoleSourceOriginRoleSlot {
  DocsOriginalRoleSourceOriginRoleSlot._(
    this.roleSlot,
    this.sourceRole,
    this.requestSha256,
    this.declarationSha256,
    Map<PropertyField, Set<PropertyField>> dependencies,
  ) : dependencies = Map.unmodifiable({
        for (final entry in dependencies.entries)
          entry.key: Set.unmodifiable(entry.value),
      });

  final int roleSlot;
  final String sourceRole;
  final String requestSha256;
  final String declarationSha256;
  final Map<PropertyField, Set<PropertyField>> dependencies;

  Map<String, Object?> toJson() => {
    'roleSlot': roleSlot,
    'sourceRole': sourceRole,
    'requestSha256': requestSha256,
    'declarationSha256': declarationSha256,
  };
}

/// One historical role's completed bytes and optional core transaction history.
final class DocsOriginalRoleSourceOriginSource {
  DocsOriginalRoleSourceOriginSource({
    required this.role,
    required this.status,
    this.sourceLiteral,
    Map<String, Object?>? history,
    this.failure,
  }) : _history = history == null
           ? null
           : jsonEncode(DocsLiveSourceHistory.fromJson(history).toJson()) {
    if (!const {
      'not-attempted',
      'registered',
      'completed',
      'pending',
      'accepted',
      'failed',
    }.contains(status)) {
      throw const FormatException('Closed role source status required.');
    }
    if (sourceLiteral != null) _text(sourceLiteral);
    if (failure != null) _text(failure);
    final held = this.history;
    if (held != null &&
        (held['sourceRole'] != role.sourceRole ||
            held['requestValueSha256'] != role.requestSha256 ||
            held['declarationSha256'] != role.declarationSha256 ||
            (held['sourceLiteral'] != null &&
                held['sourceLiteral'] != sourceLiteral))) {
      throw const FormatException('Original role source history changed.');
    }
    if ((status == 'not-attempted' &&
            (sourceLiteral != null || held != null || failure != null)) ||
        (status == 'completed' && sourceLiteral == null) ||
        (status == 'pending' &&
            (sourceLiteral == null || held?['status'] != 'pending')) ||
        (status == 'accepted' &&
            (sourceLiteral == null ||
                held?['status'] != 'accepted' ||
                failure != null))) {
      throw const FormatException('Original role source status changed.');
    }
  }

  final DocsOriginalRoleSourceOriginRoleSlot role;
  final String status;
  final String? sourceLiteral;
  final String? _history;
  final String? failure;

  Map<String, Object?>? get history => _history == null
      ? null
      : (jsonDecode(_history) as Map).cast<String, Object?>();

  Map<String, Object?> toJson() => {
    ...role.toJson(),
    'status': status,
    'sourceLiteral': sourceLiteral,
    'history': history,
    'failure': failure,
  };
}

/// The same full-roster envelope is used before and after group acceptance.
/// Parent must retain the raw literal before decoding this historical data.
final class DocsOriginalRoleSourceOriginSources {
  DocsOriginalRoleSourceOriginSources({
    required this.group,
    required this.runId,
    required this.platform,
    required Iterable<DocsOriginalRoleSourceOriginSource> roles,
    this.failure,
  }) : roles = List.unmodifiable(roles) {
    _text(runId);
    _platform(platform);
    if (failure != null) _text(failure);
    _roleRoster(group, this.roles.map((row) => row.role));
    for (final row in this.roles) {
      final history = row.history;
      if (history != null &&
          (history['runId'] != runId ||
              history['key'] != group.originalKey ||
              history['platform'] != platform)) {
        throw const FormatException('Foreign original group transaction.');
      }
    }
  }

  factory DocsOriginalRoleSourceOriginSources.fromJson(
    Object? value, {
    required DocsOriginalRoleSourceOriginGroup expectedGroup,
  }) {
    final data = _envelope(value, expectedGroup, kind, const {'failure'});
    final rows = data['roles']! as List;
    final roles = <DocsOriginalRoleSourceOriginSource>[];
    for (final (index, value) in rows.indexed) {
      final row = _object(value);
      _keys(row, const {
        'roleSlot',
        'sourceRole',
        'requestSha256',
        'declarationSha256',
        'status',
        'sourceLiteral',
        'history',
        'failure',
      });
      final role = expectedGroup.roles[index];
      _requireRole(row, role);
      roles.add(
        DocsOriginalRoleSourceOriginSource(
          role: role,
          status: _text(row['status']),
          sourceLiteral: _nullableText(row['sourceLiteral']),
          history: row['history'] == null ? null : _object(row['history']),
          failure: _nullableText(row['failure']),
        ),
      );
    }
    return DocsOriginalRoleSourceOriginSources(
      group: expectedGroup,
      runId: _text(data['runId']),
      platform: _text(data['platform']),
      roles: roles,
      failure: _nullableText(data['failure']),
    );
  }

  static const kind = 'historical-docs-original-role-source-origin-sources-v2';
  final DocsOriginalRoleSourceOriginGroup group;
  final String runId;
  final String platform;
  final List<DocsOriginalRoleSourceOriginSource> roles;
  final String? failure;

  Map<String, Object?> toJson() => {
    ..._header(group, runId, platform, kind),
    'roles': [for (final role in roles) role.toJson()],
    'failure': failure,
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

/// Reuses the existing field17 disposition codec; hashes remain correlation.
final class DocsOriginalRoleSourceOriginRoleProjection {
  DocsOriginalRoleSourceOriginRoleProjection({
    required this.role,
    required this.sourceSha256,
    required Iterable<DocsSourceOriginFieldResult> fields,
  }) : fields = List.unmodifiable(fields) {
    _hash(sourceSha256);
    if (this.fields.length != PropertyField.values.length ||
        this.fields.indexed.any(
          (row) =>
              row.$2.field != PropertyField.values[row.$1] ||
              row.$2.dependencies.length !=
                  role.dependencies[row.$2.field]!.length ||
              !row.$2.dependencies.containsAll(
                role.dependencies[row.$2.field]!,
              ),
        )) {
      throw const FormatException('Ordered original field17 required.');
    }
  }

  final DocsOriginalRoleSourceOriginRoleSlot role;
  final String sourceSha256;
  final List<DocsSourceOriginFieldResult> fields;

  Map<String, Object?> toJson() => {
    'roleSlot': role.roleSlot,
    'sourceRole': role.sourceRole,
    'requestSha256': role.requestSha256,
    'sourceSha256': sourceSha256,
    'fields': [for (final field in fields) field.toJson()],
  };
}

/// Data returned by a known live query. It cannot recreate that invocation.
final class DocsOriginalRoleSourceOriginProjection {
  DocsOriginalRoleSourceOriginProjection({
    required this.group,
    required this.runId,
    required this.platform,
    required Iterable<DocsOriginalRoleSourceOriginRoleProjection> roles,
  }) : roles = List.unmodifiable(roles) {
    _text(runId);
    _platform(platform);
    _roleRoster(group, this.roles.map((row) => row.role));
  }

  factory DocsOriginalRoleSourceOriginProjection.fromJson(
    Object? value, {
    required DocsOriginalRoleSourceOriginGroup expectedGroup,
  }) {
    final data = _envelope(value, expectedGroup, kind, const {'scope'});
    if (data['scope'] != scope) {
      throw const FormatException('Source-only original role scope required.');
    }
    final roles = <DocsOriginalRoleSourceOriginRoleProjection>[];
    for (final (index, value) in (data['roles']! as List).indexed) {
      final row = _object(value);
      _keys(row, const {
        'roleSlot',
        'sourceRole',
        'requestSha256',
        'sourceSha256',
        'fields',
      });
      final role = expectedGroup.roles[index];
      _requireRole(row, role, declaration: false);
      if (row['fields'] is! List) {
        throw const FormatException('Original role field17 array required.');
      }
      roles.add(
        DocsOriginalRoleSourceOriginRoleProjection(
          role: role,
          sourceSha256: _hash(row['sourceSha256']),
          fields: (row['fields']! as List).map(
            DocsSourceOriginFieldResult.fromJson,
          ),
        ),
      );
    }
    return DocsOriginalRoleSourceOriginProjection(
      group: expectedGroup,
      runId: _text(data['runId']),
      platform: _text(data['platform']),
      roles: roles,
    );
  }

  static const kind = 'historical-docs-original-role-source-origin-group-v2';
  static const scope = 'accepted-source-origin-only';
  final DocsOriginalRoleSourceOriginGroup group;
  final String runId;
  final String platform;
  final List<DocsOriginalRoleSourceOriginRoleProjection> roles;

  Map<String, Object?> toJson() => {
    ..._header(group, runId, platform, kind),
    'scope': scope,
    'roles': [for (final role in roles) role.toJson()],
    ...kDocsOriginalRoleSourceOriginUnprovedGates,
  };
}

const kDocsOriginalRoleSourceOriginUnprovedGates = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

Map<String, Object?> _header(
  DocsOriginalRoleSourceOriginGroup group,
  String runId,
  String platform,
  String kind,
) => {
  'schemaVersion': 2,
  'kind': kind,
  'profile': DocsOriginalRoleSourceOriginGroup.profile,
  'runId': runId,
  'slot': group.slot,
  'originalKey': group.originalKey,
  'platform': platform,
};

Map<String, Object?> _envelope(
  Object? value,
  DocsOriginalRoleSourceOriginGroup group,
  String kind,
  Set<String> extra,
) {
  final data = _object(value);
  _keys(data, {
    'schemaVersion',
    'kind',
    'profile',
    'runId',
    'slot',
    'originalKey',
    'platform',
    'roles',
    ...extra,
    ...kDocsOriginalRoleSourceOriginUnprovedGates.keys,
  });
  if (data['schemaVersion'] is! int ||
      data['schemaVersion'] != 2 ||
      data['kind'] != kind ||
      data['profile'] != DocsOriginalRoleSourceOriginGroup.profile ||
      data['slot'] is! int ||
      data['slot'] != group.slot ||
      data['originalKey'] != group.originalKey ||
      data['roles'] is! List ||
      (data['roles']! as List).length != group.roles.length ||
      kDocsOriginalRoleSourceOriginUnprovedGates.keys.any(
        (key) => data[key] != false,
      )) {
    throw const FormatException('Closed role group envelope required.');
  }
  _text(data['runId']);
  _platform(_text(data['platform']));
  return data;
}

void _roleRoster(
  DocsOriginalRoleSourceOriginGroup group,
  Iterable<DocsOriginalRoleSourceOriginRoleSlot> roles,
) {
  final selected = roles.toList(growable: false);
  if (selected.length != group.roles.length ||
      selected.indexed.any(
        (row) =>
            docsSurfaceJsonSha256(row.$2.toJson()) !=
            docsSurfaceJsonSha256(group.roles[row.$1].toJson()),
      )) {
    throw const FormatException('Complete original role order required.');
  }
}

void _requireRole(
  Map<String, Object?> row,
  DocsOriginalRoleSourceOriginRoleSlot role, {
  bool declaration = true,
}) {
  if (row['roleSlot'] is! int ||
      row['roleSlot'] != role.roleSlot ||
      row['sourceRole'] != role.sourceRole ||
      row['requestSha256'] != role.requestSha256 ||
      (declaration && row['declarationSha256'] != role.declarationSha256)) {
    throw const FormatException('Original role slot correlation changed.');
  }
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Original role object required.');
  }
  return value.cast<String, Object?>();
}

void _keys(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !keys.every(value.containsKey)) {
    throw const FormatException('Closed original role fields required.');
  }
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Original role text required.');
  }
  return value;
}

String? _nullableText(Object? value) => value == null ? null : _text(value);
String _hash(Object? value) {
  final text = _text(value);
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(text)) {
    throw const FormatException('Original role SHA-256 required.');
  }
  return text;
}

void _slot(int value) {
  if (value < 0 || value > 9007199254740991) {
    throw const FormatException('Original global group slot required.');
  }
}

void _platform(String value) {
  if (value != 'web' && value != 'flutter') {
    throw const FormatException('Original source platform required.');
  }
}
