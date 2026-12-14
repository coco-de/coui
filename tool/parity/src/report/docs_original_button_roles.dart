import '../diff/comparator.dart';
import '../model/docs_original_button_role_capture.dart';
import '../model/docs_surface_observation.dart';
import '../model/docs_surface_pair.dart';
import '../model/property_field.dart';
import '../model/property_snapshot.dart';
import '../source/docs_original_button_role.dart';
import 'property_diff_codec.dart';

/// Compares the measured subset without promoting it to an authenticated pair.
/// Every original role and all17 statuses remain in the report denominator.
Map<String, Object?> compareDocsOriginalButtonRoles({
  required List<DocsOriginalButtonRoleCase> expected,
  required Iterable<DocsOriginalButtonRoleCapture> flutter,
  required Iterable<DocsOriginalButtonRoleCapture> web,
}) {
  if (expected.isEmpty ||
      expected.map((c) => c.originalKey).toSet().length != expected.length) {
    throw const FormatException('Unique original entry roster required.');
  }
  final rosterIssues = <String>[];
  Map<String, List<DocsOriginalButtonRoleCapture>> index(
    Iterable<DocsOriginalButtonRoleCapture> captures,
    String platform,
  ) {
    final result = <String, List<DocsOriginalButtonRoleCapture>>{};
    for (final capture in captures) {
      if (capture.platform != platform ||
          !expected.any((c) => c.originalKey == capture.roleCase.originalKey)) {
        rosterIssues.add(
          '$platform:UNEXPECTED_CAPTURE:'
          '${capture.roleCase.originalKey}',
        );
      }
      (result[capture.roleCase.originalKey] ??= []).add(capture);
    }
    return result;
  }

  final native = index(flutter, 'flutter');
  final browser = index(web, 'web');
  final rows = <Map<String, Object?>>[];
  for (final roleCase in expected) {
    DocsOriginalButtonRoleCapture select(
      Map<String, List<DocsOriginalButtonRoleCapture>> byKey,
      String platform,
    ) {
      final matches = byKey[roleCase.originalKey] ?? const [];
      if (matches.length != 1 || matches.single.platform != platform) {
        final reason =
            '$platform:MISSING_OR_DUPLICATE_ORIGINAL_CAPTURE:'
            '${roleCase.originalKey}';
        rosterIssues.add(reason);
        return DocsOriginalButtonRoleCapture.complete(
          roleCase: roleCase,
          platform: platform,
          records: {},
          failures: {
            for (final role in roleCase.roles) role.role: reason,
          },
        );
      }
      return DocsOriginalButtonRoleCapture.fromJson(
        matches.single.toJson(),
        roleCase: roleCase,
        platform: platform,
      );
    }

    final n = select(native, 'flutter');
    final w = select(browser, 'web');
    for (final role in roleCase.roles) {
      final nr = n.records[role.role]!;
      final wr = w.records[role.role]!;
      final gate = docsSurfacePairGate(
        expected: DocsSurfacePairRequest(
          key: role.originalKey,
          identity: role.request.identity,
          context: role.request.context,
          dependencies: role.request.dependencies,
        ),
        flutter: nr.observation,
        web: wr.observation,
      );
      final observed = <PropertyField>{
        for (final field in PropertyField.values)
          if (nr.observation.fields[field.index] is DocsObservedField &&
              wr.observation.fields[field.index] is DocsObservedField)
            field,
      };
      // A missing dependency remains unknown, rather than becoming a zero-width
      // context through PropertySnapshot's nullable legacy fields.
      bool supported(PropertyField field, Set<PropertyField> path) =>
          observed.contains(field) &&
          !path.contains(field) &&
          role.request.dependencies[field]!.every(
            (dependency) => supported(dependency, {...path, field}),
          );
      final comparable = observed
          .where((field) => supported(field, {}))
          .toSet();
      final diff = comparable.isEmpty
          ? null
          : compareEntry(
              key: role.originalKey,
              probeRole: role.role,
              signal: ComparisonSignal.property,
              flutterProperty: _snapshot(nr.observation, role.role),
              webProperty: _snapshot(wr.observation, role.role),
              propertyFields: comparable,
            ).propertyDiff!;
      rows.add({
        'originalEntryKey': role.originalKey,
        'sourceRole': role.role,
        'declaration': role.declaration(),
        'flutter': nr.toJson(),
        'web': wr.toJson(),
        'fields': [
          for (final field in PropertyField.values)
            {
              'field': field.name,
              'flutter': nr.observation.fields[field.index].toJson(),
              'web': wr.observation.fields[field.index].toJson(),
              'numericCompared': comparable.contains(field),
              'structuralIssues': gate.fields[field.index].structuralIssues,
              'authenticationIssues':
                  gate.fields[field.index].authenticationIssues,
            },
        ],
        'numericComparison': diff == null
            ? null
            : propertyDiffResultToJson(diff),
        'numericComparedFieldCount': comparable.length,
        'numericMismatchCount': diff?.failures.length,
        'structuralReady': gate.structuralReady,
        'sourceAuthenticatedEligible': gate.sourceAuthenticatedEligible,
        'pairEligible': false,
      });
    }
  }
  return {
    'schemaVersion': 1,
    'kind': 'original-docs-Button-role-property-diagnostics-v1',
    'quantityId': DocsOriginalButtonRoleRecipe.quantity,
    'rosterIssues': rosterIssues,
    'originalEntryCount': expected.length,
    'sourceRoleCount': rows.length,
    'fieldStatusCountPerPlatform': rows.length * PropertyField.values.length,
    'rows': rows,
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

PropertySnapshot _snapshot(DocsSurfaceObservation observation, String role) =>
    PropertySnapshot.fromJson({
      'key': observation.key,
      'platform': observation.platform,
      'probeRole': role,
      for (final field in observation.fields)
        if (field is DocsObservedField)
          field.field.name: field.toJson()['value'],
    });
