import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/property_field.dart';
import '../../src/web/docs_surface_request_head.dart';
import '../../src/web/web_capture_backend.dart';
import '../fixtures/docs_surface_capture_fixture.dart'
    show syntheticCaptureRequest;

void main() {
  late Directory directory;
  setUp(
    () => directory = Directory.systemTemp.createTempSync(
      'docs-surface-writer-test-',
    ),
  );
  tearDown(() => directory.deleteSync(recursive: true));

  test(
    'opt-in writer adds separate record while canonical bytes remain identical',
    () {
      final request = syntheticCaptureRequest();
      final entry = MatrixEntry.fromJson(request.descriptor);
      final record = request.unproved(
        platform: 'web',
        reason: 'Synthetic unsupported fixture',
      );
      final plain = Directory('${directory.path}/plain');
      final additive = Directory('${directory.path}/additive');
      final sidecars = Directory('${directory.path}/sidecars');
      WebCaptureResult result({bool sidecar = false}) => WebCaptureResult(
        pngBytes: Uint8List.fromList([1, 2, 3]),
        rawPropertyByRole: const {
          'root': {'width': '10px'},
        },
        chromeVersion: 'synthetic-browser',
        docsSurface: sidecar ? record : null,
      );
      writeWebCaptureArtifacts(result: result(), entry: entry, outDir: plain);
      writeWebCaptureArtifacts(
        result: result(sidecar: true),
        entry: entry,
        outDir: additive,
        docsSurfaceOutDir: sidecars,
      );
      for (final suffix in ['web.json', 'web.png']) {
        expect(
          File('${plain.path}/${entry.key}.$suffix').readAsBytesSync(),
          File('${additive.path}/${entry.key}.$suffix').readAsBytesSync(),
        );
      }
      expect(plain.listSync(), hasLength(2));
      final file = File(
        '${sidecars.path}/${entry.key}.web.docs-surface.v1.json',
      );
      final parsed = DocsSurfaceCaptureRecord.fromJson(
        jsonDecode(file.readAsStringSync()),
        request: request,
      );
      expect(parsed.observation.fields, hasLength(17));
      expect(parsed.readEvent, null);
    },
  );
  test(
    'missing new record refuses opt-in without legacy fallback',
    () {
      final entry = MatrixEntry.fromJson(syntheticCaptureRequest().descriptor);
      expect(
        () => writeWebCaptureArtifacts(
          result: WebCaptureResult(
            pngBytes: Uint8List(0),
            rawPropertyByRole: const {
              'root': {'width': '500px'},
            },
            chromeVersion: 'synthetic',
          ),
          entry: entry,
          outDir: Directory('${directory.path}/canonical'),
          docsSurfaceOutDir: Directory('${directory.path}/sidecars'),
        ),
        throwsStateError,
      );
    },
  );
  test(
    'normal-head versioned request escapes script termination',
    () {
      final script = docsSurfaceRequestHeadScript({
        'schemaVersion': 1,
        'testOnly': '</script><script>foreign</script>',
      });
      expect(script, contains('Object.defineProperty(globalThis'));
      expect(script, contains(kDocsSurfaceHeadRequest));
      expect(script, contains('writable:false,configurable:false'));
      expect(script.split('</script>'), hasLength(2));
      expect(script, contains(r'\u003c/script>'));
    },
  );
  test('actual recorded read survives a later canonical artifact failure', () {
    final request = syntheticCaptureRequest();
    final b = DocsSurfaceCaptureBook(
      manifestSha256: 'a' * 64,
      captureId: request.captureId,
      requests: [request],
    );
    final actual = request.sampled(
      platform: 'web',
      values: {PropertyField.widthPx: 10.0},
      unproved: {
        for (final f in PropertyField.values)
          if (f != PropertyField.widthPx) f: 'Synthetic unsupported channel',
      },
      raw: {'width': 10.0},
      ownerEvidence: {'testOnly': 'synthetic-owned-read'},
      actualPhase: 'synthetic-phase',
    );
    final completed = b.completeRecords(
      platform: 'web',
      records: {request.key: actual},
      failures: {request.key: 'PNG write failed'},
    );
    expect(completed.single.toJson(), actual.toJson());
    expect(completed.single.readEvent, isNotNull);
    // The separate artifact failure cannot erase a recorded read.
  });
}
