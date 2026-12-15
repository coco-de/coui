import 'dart:convert';

import '../source/docs_original_button_role.dart';
import 'docs_surface_capture_request.dart';

/// Historical reads indexed by the original entry and its source-declared role.
/// This envelope validates data correspondence, never a live owner or proof.
final class DocsOriginalButtonRoleCapture {
  DocsOriginalButtonRoleCapture._(
    this.roleCase,
    this.platform,
    Map<String, DocsSurfaceCaptureRecord> records,
  ) : records = Map.unmodifiable(records),
      _caseLiteral = jsonEncode(roleCase.toJson()),
      _roleNames = List.unmodifiable(roleCase.roles.map((role) => role.role));

  factory DocsOriginalButtonRoleCapture.complete({
    required DocsOriginalButtonRoleCase roleCase,
    required String platform,
    required Map<String, DocsSurfaceCaptureRecord> records,
    Map<String, String> failures = const {},
  }) {
    roleCase.requireCurrent();
    if (platform != 'flutter' && platform != 'web') {
      throw const FormatException('Original role platform required.');
    }
    final roles = roleCase.roles.map((role) => role.role).toSet();
    if (!roles.containsAll(records.keys) ||
        !roles.containsAll(failures.keys) ||
        failures.values.any((reason) => reason.trim().isEmpty)) {
      throw const FormatException(
        'Foreign original role rows or empty failure.',
      );
    }
    final completed = <String, DocsSurfaceCaptureRecord>{};
    for (final role in roleCase.roles) {
      final record = records[role.role];
      final value = record == null
          ? role.request.unproved(
              platform: platform,
              reason:
                  failures[role.role] ??
                  'Original role was not attempted because capture stopped.',
            )
          : DocsSurfaceCaptureRecord.fromJson(
              record.toJson(),
              request: role.request,
            );
      if (value.observation.platform != platform) {
        throw const FormatException('Original role platform changed.');
      }
      completed[role.role] = value;
    }
    return DocsOriginalButtonRoleCapture._(roleCase, platform, completed);
  }

  factory DocsOriginalButtonRoleCapture.fromJson(
    Object? value, {
    required DocsOriginalButtonRoleCase roleCase,
    required String platform,
  }) {
    if (value is! Map ||
        value.length != 4 ||
        !value.keys.toSet().containsAll({
          'schemaVersion',
          'case',
          'platform',
          'records',
        }) ||
        value['schemaVersion'] is! int ||
        value['schemaVersion'] != 1 ||
        value['platform'] != platform ||
        value['records'] is! List ||
        docsSurfaceJsonSha256(value['case']) !=
            docsSurfaceJsonSha256(roleCase.toJson())) {
      throw const FormatException('Closed original role capture required.');
    }
    final rows = value['records']! as List;
    if (rows.length != roleCase.roles.length) {
      throw const FormatException('Complete original role roster required.');
    }
    final records = <String, DocsSurfaceCaptureRecord>{};
    for (final (index, role) in roleCase.roles.indexed) {
      final row = rows[index];
      if (row is! Map ||
          row.length != 2 ||
          !row.containsKey('sourceRole') ||
          !row.containsKey('record') ||
          row['sourceRole'] != role.role) {
        throw const FormatException(
          'Original role order or namespace changed.',
        );
      }
      records[role.role] = DocsSurfaceCaptureRecord.fromJson(
        row['record'],
        request: role.request,
      );
    }
    return DocsOriginalButtonRoleCapture.complete(
      roleCase: roleCase,
      platform: platform,
      records: records,
    );
  }

  final DocsOriginalButtonRoleCase roleCase;
  final String platform;
  final Map<String, DocsSurfaceCaptureRecord> records;
  final String _caseLiteral;
  final List<String> _roleNames;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'case': jsonDecode(_caseLiteral),
    'platform': platform,
    'records': [
      for (final role in _roleNames)
        {'sourceRole': role, 'record': records[role]!.toJson()},
    ],
  };
}
