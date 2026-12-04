import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_surface_pair.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/property_field.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

void main() {
  Object? jsObjectKinds(Object? value) => switch (value) {
    Map<Object?, Object?> m => <Object?, Object?>{
      for (final e in m.entries) e.key: jsObjectKinds(e.value),
    },
    List<Object?> values => values.map(jsObjectKinds).toList(),
    _ => value,
  };
  DocsSurfaceCaptureBook book() => DocsSurfaceCaptureBook(
    manifestSha256: 'e' * 64,
    captureId: 'synthetic-capture',
    requests: [
      syntheticCaptureRequest(),
      syntheticCaptureRequest(theme: ParityTheme.dark),
    ],
  );
  Map<String, Object?> copy(Object? v) =>
      (jsonDecode(jsonEncode(v)) as Map).cast<String, Object?>();

  test('nested dartify maps normalize by actual string keys', () {
    final original = book();
    final wire = jsObjectKinds(original.toJson());
    final decoded = DocsSurfaceCaptureBook.fromJson(wire);
    expect(decoded.toJson(), original.toJson());
    expect(
      docsSurfaceJsonSha256(wire),
      docsSurfaceJsonSha256(original.toJson()),
    );
    final probe =
        (decoded.requests.first.descriptor['probes']! as List).single as Map;
    expect(() => probe['foreign'] = true, throwsUnsupportedError);
  });
  test('nested non-string keys and non-JSON values remain rejected', () {
    for (final invalid in [
      <Object?, Object?>{1: 'foreign'},
      <Object?, Object?>{'nested': Object()},
      <Object?, Object?>{'value': double.nan},
    ]) {
      expect(() => docsSurfaceJsonSha256(invalid), throwsFormatException);
      expect(
        () => syntheticCaptureRequest().sampled(
          platform: 'web',
          values: {},
          unproved: {for (final f in PropertyField.values) f: 'Not sampled'},
          raw: {'nested': invalid},
          ownerEvidence: {},
          actualPhase: 'synthetic',
        ),
        throwsFormatException,
      );
    }
  });

  test(
    'book roundtrip preserves full ordered descriptors, not selected keys',
    () {
      final b = DocsSurfaceCaptureBook.fromJson(book().toJson());
      final entries = b.requests
          .map((r) => MatrixEntry.fromJson(r.descriptor))
          .toList();
      b.requireEntries(entries, actualManifestSha256: 'e' * 64);
      expect(
        () =>
            b.requireEntries(entries.reversed, actualManifestSha256: 'e' * 64),
        throwsFormatException,
      );
      expect(
        () => b.requireEntries(entries.take(1), actualManifestSha256: 'e' * 64),
        throwsFormatException,
      );
      expect(
        () => b.requireEntries(entries, actualManifestSha256: 'f' * 64),
        throwsFormatException,
      );
      expect(
        b.requests.first.descriptor['probes'],
        entries.first.toJson()['probes'],
      );
    },
  );
  test(
    'changed selector or requested field cannot shrink original descriptor',
    () {
      final r = syntheticCaptureRequest();
      for (final field in ['webSelector', 'fields']) {
        final entry = copy(r.descriptor);
        ((entry['probes']! as List).single as Map)[field] = field == 'fields'
            ? ['widthPx']
            : '.foreign';
        expect(
          () => r.requireEntry(MatrixEntry.fromJson(entry)),
          throwsFormatException,
        );
      }
    },
  );
  test(
    'closed request rejects self-auth flags and omitted canonical dependency',
    () {
      final wire = copy(syntheticCaptureRequest().toJson())
        ..['validated'] = true;
      expect(
        () => DocsSurfaceCaptureRequest.fromJson(wire),
        throwsFormatException,
      );
      wire.remove('validated');
      (wire['dependencies']! as Map)['borderColor'] = <String>[];
      expect(
        () => DocsSurfaceCaptureRequest.fromJson(wire),
        throwsFormatException,
      );
    },
  );
  test(
    'scene bindings reject mismatched and malformed typed evidence',
    () {
      final r = syntheticCaptureRequest();
      final a = syntheticCaptureAuthority(r);
      expect(
        r
            .requireScene(
              scene: syntheticCaptureScene(),
              authority: a,
              manifestSha256: 'e' * 64,
            )
            .supportsButtonPlayground,
        true,
      );
      for (final k in a.keys) {
        final changed = Map.of(a)..[k] = k == 'documentPath' ? '' : 'foreign';
        expect(
          () => r.requireScene(
            scene: syntheticCaptureScene(),
            authority: changed,
            manifestSha256: 'e' * 64,
          ),
          throwsFormatException,
          reason: k,
        );
      }
      expect(
        () => r.requireScene(
          scene: syntheticCaptureScene(),
          authority: {...a, 'validated': 'true'},
          manifestSha256: 'e' * 64,
        ),
        throwsFormatException,
      );
      // A well-shaped foreign source hash is not authenticated by this DTO.
      r.requireScene(
        scene: syntheticCaptureScene(),
        authority: {...a, 'documentSha256': 'f' * 64},
        manifestSha256: 'e' * 64,
      );
      expect(
        r
            .unproved(platform: 'web', reason: 'No verifier')
            .observation
            .localEvidence
            .sourceProofId,
        null,
      );
    },
  );
  test(
    'partial run retains all17 failed/unattempted fields without fake read IDs',
    () {
      final b = book();
      final rows = b.completeRecords(
        platform: 'web',
        records: {},
        failures: {b.requests.first.key: 'actual failure'},
      );
      expect(rows.map((r) => r.observation.key), b.requests.map((r) => r.key));
      for (final row in rows) {
        expect(row.observation.fields, hasLength(17));
        expect(
          row.observation.fields.every((f) => f is DocsUnprovedField),
          true,
        );
        expect(row.readEvent, null);
        expect(row.observation.localEvidence.frameId, null);
        expect(row.observation.localEvidence.sourceProofId, null);
      }
      expect(
        (rows.first.observation.fields.first as DocsUnprovedField).reason,
        contains('actual failure'),
      );
      expect(
        (rows.last.observation.fields.first as DocsUnprovedField).reason,
        contains('not attempted'),
      );
    },
  );
  DocsSurfaceCaptureRecord sampled() => syntheticCaptureRequest().sampled(
    platform: 'web',
    values: {PropertyField.widthPx: 10.0},
    unproved: {
      for (final f in PropertyField.values.where(
        (f) => f != PropertyField.widthPx,
      ))
        f: 'Synthetic unsupported channel',
    },
    raw: {'width': 10.0},
    ownerEvidence: {'testOnly': 'synthetic-owner'},
    actualPhase: 'synthetic-phase',
  );
  test(
    'event references roundtrip without authenticated eligibility',
    () {
      final r = syntheticCaptureRequest();
      final row = DocsSurfaceCaptureRecord.fromJson(
        sampled().toJson(),
        request: r,
      );
      expect(row.observation[PropertyField.widthPx], isA<DocsObservedField>());
      expect(row.observation.localEvidence.hasReferences, false);
      final gate = docsSurfacePairGate(
        expected: DocsSurfacePairRequest(
          key: r.key,
          identity: r.identity,
          context: r.context,
          dependencies: r.dependencies,
        ),
        flutter: r.unproved(platform: 'flutter', reason: 'Not run').observation,
        web: row.observation,
      );
      expect(gate.sourceAuthenticatedEligible, false);
    },
  );
  test('event/value/ref and false frame/auth claims reject independently', () {
    final r = syntheticCaptureRequest();
    for (final mutation in ['event', 'value', 'frame', 'source', 'absence']) {
      final wire = copy(sampled().toJson());
      final o = wire['observation']! as Map;
      final fields = o['fields']! as List;
      switch (mutation) {
        case 'event':
          (wire['readEvent']! as Map)['raw'] = {'width': 11};
        case 'value':
          (fields[PropertyField.widthPx.index] as Map)['value'] = 11;
        case 'frame':
          (o['localEvidence']! as Map)['frameId'] = 3;
        case 'source':
          (o['localEvidence']! as Map)['sourceProofId'] = 'self-asserted';
        case 'absence':
          (fields[PropertyField.widthPx.index] as Map)
            ..['status'] = 'verifiedAbsent'
            ..remove('value');
      }
      expect(
        () => DocsSurfaceCaptureRecord.fromJson(wire, request: r),
        throwsFormatException,
        reason: mutation,
      );
    }
  });
  test('literal byte SHA is separate from typed JSON event digest', () {
    expect(
      docsSurfaceBytesSha256(utf8.encode('abc')),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(
      docsSurfaceBytesSha256(utf8.encode('abc')),
      isNot(docsSurfaceJsonSha256('abc')),
    );
    expect(
      () => docsSurfaceJsonSha256(-9223372036854775808),
      throwsFormatException,
    );
  });
  test('typed digest preserves exact numbers and distinguishes node kinds', () {
    expect(docsSurfaceJsonSha256(1), docsSurfaceJsonSha256(1.0));
    expect(docsSurfaceJsonSha256(-0.0), docsSurfaceJsonSha256(0));
    expect(
      docsSurfaceJsonSha256(1.5),
      isNot(docsSurfaceJsonSha256(1.5000000000000002)),
    );
    expect(docsSurfaceJsonSha256(1), isNot(docsSurfaceJsonSha256('1')));
    expect(
      docsSurfaceJsonSha256(['number', '0000000000000000']),
      isNot(docsSurfaceJsonSha256(0)),
    );
    for (final number in [
      double.nan,
      double.infinity,
      9007199254740992,
      1e100,
      -1e100,
    ]) {
      expect(() => docsSurfaceJsonSha256(number), throwsFormatException);
    }
  });
  test(
    'actual JS JSON roundtrip retains event refs and tiny fractions',
    () async {
      final r = syntheticCaptureRequest();
      final row = r.sampled(
        platform: 'web',
        values: {PropertyField.widthPx: 1.0},
        unproved: {
          for (final f in PropertyField.values)
            if (f != PropertyField.widthPx) f: 'Synthetic unsupported',
        },
        raw: {
          'positive': 1.0,
          'negativeZero': -0.0,
          'tiny': 1e-200,
          'fraction': 1.5000000000000002,
        },
        ownerEvidence: {'testOnly': 'synthetic'},
        actualPhase: 'synthetic',
      );
      final result = await Process.run('node', [
        '-e',
        'process.stdout.write(JSON.stringify(JSON.parse(process.argv[1])))',
        jsonEncode(row.toJson()),
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      final transported = (jsonDecode(result.stdout as String) as Map)
          .cast<String, Object?>();
      final decoded = DocsSurfaceCaptureRecord.fromJson(
        transported,
        request: r,
      );
      expect(
        decoded.observation[PropertyField.widthPx],
        isA<DocsObservedField>(),
      );
      final changed = copy(transported);
      ((changed['readEvent']! as Map)['raw']! as Map)['fraction'] = 1.5;
      expect(
        () => DocsSurfaceCaptureRecord.fromJson(changed, request: r),
        throwsFormatException,
      );
    },
  );
  test('record requires exact partition and immutable actual channel data', () {
    final r = syntheticCaptureRequest();
    expect(
      () => r.sampled(
        platform: 'web',
        values: {},
        unproved: {},
        raw: {},
        ownerEvidence: {},
        actualPhase: 'test',
      ),
      throwsFormatException,
    );
    final row = sampled();
    expect(() => row.readEvent!['raw'] = {}, throwsUnsupportedError);
    expect(
      () => book().completeRecords(
        platform: 'flutter',
        records: {r.key: row},
        failures: {},
      ),
      throwsFormatException,
    );
  });
}
