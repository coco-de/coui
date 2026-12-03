import 'package:test/test.dart';

import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_surface_pair.dart';
import '../../src/model/property_field.dart';
import 'docs_surface_observation_test.dart' show syntheticDocsObservation;

DocsSurfaceObservation _observation(String platform) =>
    DocsSurfaceObservation.fromJson(
      syntheticDocsObservation(platform: platform),
    );

DocsSurfacePairRequest _request(DocsSurfaceObservation o) =>
    DocsSurfacePairRequest(
      key: o.key,
      identity: o.identity,
      context: o.context,
      dependencies: {for (final f in o.fields) f.field: f.dependencies},
    );

/// Explicit synthetic trusted adapter for gate plumbing, never real evidence.
final class _SyntheticAuthenticator implements DocsSurfaceProofAuthenticator {
  _SyntheticAuthenticator({this.reject});
  final PropertyField? reject;
  @override
  String? rejectionReason({
    required DocsSurfacePairRequest request,
    required DocsSurfaceObservation observation,
    required DocsFieldObservation field,
  }) => field.field == reject ? 'SYNTHETIC_REJECTED_PROOF' : null;
}

DocsSurfaceObservation _change(
  String platform,
  void Function(Map<String, Object?>) edit,
) {
  final wire = syntheticDocsObservation(platform: platform);
  edit(wire);
  return DocsSurfaceObservation.fromJson(wire);
}

void main() {
  test('no authenticator means no source eligibility', () {
    final n = _observation('flutter');
    final w = _observation('web');
    final result = docsSurfacePairGate(
      expected: _request(n),
      flutter: n,
      web: w,
    );
    expect(result.structuralReady, isTrue);
    expect(result.fields, hasLength(17));
    expect(result.sourceAuthenticatedEligible, isFalse);
    expect(
      result.fields.every(
        (f) => f.authenticationIssues.contains('MISSING_SOURCE_AUTHENTICATOR'),
      ),
      isTrue,
    );
  });

  test('local IDs and measured equality do not decide readiness', () {
    final n = _observation('flutter');
    final w = _change('web', (v) {
      (v['fields']! as List<Map<String, Object?>>)[1]['value'] = 700;
    });
    expect(n.localEvidence.frameId, isNot(w.localEvidence.frameId));
    final result = docsSurfacePairGate(
      expected: _request(n),
      flutter: n,
      web: w,
      authenticator: _SyntheticAuthenticator(),
    );
    expect(result.structuralReady, isTrue);
    // This asserts adapter plumbing only, not actual producer eligibility.
    expect(result.sourceAuthenticatedEligible, isTrue);
  });

  for (final field in PropertyField.values) {
    test('unproved ${field.name} never becomes a null pass', () {
      for (final platforms in [
        {'flutter'},
        {'web'},
        {'flutter', 'web'},
      ]) {
        DocsSurfaceObservation make(String p) => _change(p, (v) {
          if (platforms.contains(p)) {
            (v['fields']! as List<Map<String, Object?>>)[field.index] = {
              'field': field.name,
              'status': 'unproved',
              'reason': 'NO_ACTUAL_OWNER',
            };
          }
        });
        final result = docsSurfacePairGate(
          expected: _request(_observation('flutter')),
          flutter: make('flutter'),
          web: make('web'),
          authenticator: _SyntheticAuthenticator(),
        );
        expect(result.fields, hasLength(17));
        expect(result.structuralReady, isFalse);
        expect(result.sourceAuthenticatedEligible, isFalse);
        expect(result.fields[field.index].bothDeclareAbsence, isFalse);
      }
    });
  }

  test('absence needs authentication and matching presence', () {
    DocsSurfaceObservation absent(String p) => _change(p, (v) {
      (v['fields']!
          as List<Map<String, Object?>>)[PropertyField.color.index] = {
        'field': 'color',
        'status': 'verifiedAbsent',
        'proofId': 'synthetic-$p-absence',
        'dependencies': <String>[],
      };
    });
    final request = _request(_observation('flutter'));
    final both = docsSurfacePairGate(
      expected: request,
      flutter: absent('flutter'),
      web: absent('web'),
    );
    expect(both.structuralReady, isTrue);
    expect(both.fields[PropertyField.color.index].bothDeclareAbsence, isTrue);
    expect(both.sourceAuthenticatedEligible, isFalse);
    final rejected = docsSurfacePairGate(
      expected: request,
      flutter: absent('flutter'),
      web: absent('web'),
      authenticator: _SyntheticAuthenticator(reject: .color),
    );
    expect(rejected.sourceAuthenticatedEligible, isFalse);
    final mixed = docsSurfacePairGate(
      expected: request,
      flutter: absent('flutter'),
      web: _observation('web'),
    );
    expect(
      mixed.fields[PropertyField.color.index].structuralIssues,
      contains('PRESENCE_MISMATCH'),
    );
  });

  test('all declared identity dimensions are checked', () {
    final n = _observation('flutter');
    final replacements = <String, Object?>{
      'quantityId': 'legacy-root',
      'recipeVersion': 2,
      'sceneValueSha256': 'f' * 64,
      'descriptorSha256': 'f' * 64,
      'sourceHead': 'f' * 40,
      'sourceTree': 'f' * 40,
      'sharedCaseId': 'different-body',
      'sharedCaseSha256': 'f' * 64,
    };
    for (final entry in replacements.entries) {
      final w = _change(
        'web',
        (v) => (v['identity']! as Map)[entry.key] = entry.value,
      );
      final result = docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: w,
        authenticator: _SyntheticAuthenticator(),
      );
      expect(result.structuralReady, isFalse, reason: entry.key);
    }
  });

  test('same opaque key without shared authored cases remains unproved', () {
    DocsSurfaceObservation make(String p) => _change(p, (v) {
      (v['identity']! as Map)
        ..['sharedCaseId'] = null
        ..['sharedCaseSha256'] = null;
    });
    final n = make('flutter');
    final result = docsSurfacePairGate(
      expected: _request(n),
      flutter: n,
      web: make('web'),
      authenticator: _SyntheticAuthenticator(),
    );
    expect(result.structuralReady, isFalse);
    expect(
      result.fields.first.structuralIssues,
      contains('UNPROVED_SHARED_AUTHORED_CASE'),
    );
  });

  test('semantic context matches without local frame equality', () {
    final n = _observation('flutter');
    for (final name in [
      'themeMode',
      'style',
      'interactionCase',
      'semanticCheckpoint',
      'settlingPolicy',
      'constraintPolicyId',
    ]) {
      final w = _change('web', (v) => (v['context']! as Map)[name] = 'other');
      expect(
        docsSurfacePairGate(
          expected: _request(n),
          flutter: n,
          web: w,
        ).structuralReady,
        isFalse,
        reason: name,
      );
    }
    final changed = _change('web', (v) {
      ((v['context']! as Map)['constraintParameters']! as Map)['maxWidth'] =
          400.0;
    });
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: changed,
      ).structuralReady,
      isFalse,
    );
    final reordered = _change(
      'web',
      (v) => (v['context']! as Map)['constraintParameters'] = {
        'textScale': 1.0,
        'maxWidth': 800.0,
      },
    );
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: reordered,
      ).structuralReady,
      isTrue,
    );
    final numeric = _change('web', (v) {
      (v['context']! as Map)['constraintParameters'] = {
        'textScale': 1,
        'maxWidth': 800,
      };
    });
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: numeric,
      ).structuralReady,
      isTrue,
    );
  });

  test('canonical paint dependencies cannot be omitted from the request', () {
    final n = _observation('flutter');
    for (final field in const <PropertyField>[.borderColor, .outlineOffsetPx]) {
      final graph = {for (final f in n.fields) f.field: f.dependencies};
      graph[field] = {};
      expect(
        () => DocsSurfacePairRequest(
          key: n.key,
          identity: n.identity,
          context: n.context,
          dependencies: graph,
        ),
        throwsFormatException,
      );
    }
  });

  test('observed values with cyclic claimed dependencies are not ready', () {
    final n = _observation('flutter');
    final w = _change('web', (v) {
      final fields = v['fields']! as List<Map<String, Object?>>;
      fields[PropertyField.color.index]['dependencies'] = ['backgroundColor'];
      fields[PropertyField.backgroundColor.index]['dependencies'] = ['color'];
    });
    final result = docsSurfacePairGate(
      expected: _request(n),
      flutter: n,
      web: w,
      authenticator: _SyntheticAuthenticator(),
    );
    expect(result.structuralReady, isFalse);
    expect(result.sourceAuthenticatedEligible, isFalse);
    expect(
      result.fields[PropertyField.color.index].structuralIssues,
      contains('web:DEPENDENCY_DECLARATION_MISMATCH'),
    );
    expect(
      result.fields[PropertyField.backgroundColor.index].structuralIssues,
      contains('web:DEPENDENCY_DECLARATION_MISMATCH'),
    );
  });

  test('rejected source and dependency proofs block eligibility', () {
    final n = _observation('flutter');
    final w = _observation('web');
    for (final dependency in const <PropertyField>[
      PropertyField.borderWidthPx,
      .outlineWidthPx,
      .fontSizePx,
    ]) {
      final result = docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: w,
        authenticator: _SyntheticAuthenticator(reject: dependency),
      );
      expect(result.sourceAuthenticatedEligible, isFalse);
      final dependent = switch (dependency) {
        PropertyField.borderWidthPx => PropertyField.borderColor,
        PropertyField.outlineWidthPx => PropertyField.outlineOffsetPx,
        _ => PropertyField.lineHeightPx,
      };
      expect(
        result.fields[dependent.index].authenticationIssues,
        contains('UNAUTHENTICATED_DEPENDENCY:${dependency.name}'),
      );
    }
    final missing = _change('web', (v) {
      (v['localEvidence']! as Map)['sourceProofId'] = null;
    });
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: missing,
      ).structuralReady,
      isFalse,
    );
  });

  test('dependent fields require their declared proven inputs', () {
    final n = _observation('flutter');
    final w = _change('web', (v) {
      (v['fields']! as List<Map<String, Object?>>)[PropertyField
              .borderColor
              .index]['dependencies'] =
          <String>[];
    });
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: w,
      ).fields[PropertyField.borderColor.index].structuralReady,
      isFalse,
    );
    final unproved = _change('web', (v) {
      (v['fields']!
          as List<Map<String, Object?>>)[PropertyField.borderWidthPx.index] = {
        'field': 'borderWidthPx',
        'status': 'unproved',
        'reason': 'NO_WIDTH_OWNER',
      };
    });
    expect(
      docsSurfacePairGate(
        expected: _request(n),
        flutter: n,
        web: unproved,
      ).fields[PropertyField.borderColor.index].structuralIssues,
      contains('UNPROVED_DEPENDENCY:borderWidthPx'),
    );
  });

  test('request dependency declarations are complete and acyclic', () {
    final n = _observation('flutter');
    final graph = {for (final f in n.fields) f.field: f.dependencies}
      ..remove(PropertyField.color);
    expect(
      () => DocsSurfacePairRequest(
        key: n.key,
        identity: n.identity,
        context: n.context,
        dependencies: graph,
      ),
      throwsFormatException,
    );
    graph[.color] = {.backgroundColor};
    graph[.backgroundColor] = {.color};
    expect(
      () => DocsSurfacePairRequest(
        key: n.key,
        identity: n.identity,
        context: n.context,
        dependencies: graph,
      ),
      throwsFormatException,
    );
  });

  test('matrix retains missing and duplicate keys with17 fields', () {
    final n = _observation('flutter');
    final w = _observation('web');
    final second = _change('flutter', (v) => v['key'] = 'unsupported');
    final missing = _change('flutter', (v) => v['key'] = 'missing');
    final duplicate = _change('web', (v) => v['key'] = 'unsupported');
    final extra = _change('web', (v) => v['key'] = 'extra');
    final result = docsSurfaceMatrixPairGate(
      expected: [_request(n), _request(second), _request(missing)],
      flutter: [n, second, missing],
      web: [w, duplicate, duplicate, extra],
      authenticator: _SyntheticAuthenticator(),
    );
    expect(result.byKey.keys, [n.key, 'unsupported', 'missing']);
    expect(result.byKey.values.every((r) => r.fields.length == 17), isTrue);
    expect(result.byKey[n.key]!.structuralReady, isTrue);
    expect(result.structuralReady, isFalse);
    expect(result.sourceAuthenticatedEligible, isFalse);
    expect(result.rosterIssues, contains('web:UNEXPECTED_KEY:extra'));
    expect(
      () => docsSurfaceMatrixPairGate(expected: [], flutter: [], web: []),
      throwsFormatException,
    );
  });
}
