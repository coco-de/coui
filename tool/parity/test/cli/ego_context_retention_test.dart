import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/cli/ego_capture_driver.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/property_field.dart';
import '../../src/web/docs_context_read.dart';
import '../../src/web/docs_context_request_head.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

// Synthetic record integrity/IO controls, not browser ownership evidence.
void main() {
  late Directory work;
  final request = syntheticCaptureRequest();
  final entry = MatrixEntry.fromJson(request.descriptor);
  final source = request.sampled(
    platform: 'web',
    values: {PropertyField.widthPx: 10.0},
    unproved: {
      for (final field in PropertyField.values)
        if (field != PropertyField.widthPx) field: 'Synthetic unavailable role',
    },
    raw: {'width': 10.0},
    ownerEvidence: {'origin': 'synthetic-data-integrity-control'},
    actualPhase: 'synthetic-read',
  );
  setUp(() {
    work = Directory.systemTemp.createTempSync('ego-context-retention-');
    Directory('${work.path}/${entry.key}').createSync();
  });
  tearDown(() => work.deleteSync(recursive: true));
  void write(String name, Map<String, Object?> data) => File(
    '${work.path}/${entry.key}/$name',
  ).writeAsStringSync(jsonEncode(data));
  Map<String, Object?> sourcePacket(DocsSurfaceCaptureRecord record) => {
    'schemaVersion': 1,
    'requestValueSha256': request.sha256,
    'sourceRecord': record.toJson(),
  };
  void retain(
    Map<String, DocsSurfaceCaptureRecord> records,
    Map<String, DocsContextRead> contexts,
    Map<String, String> failures, {
    bool required = true,
  }) => retainDocsContextRead(
    entry: entry,
    request: request,
    work: work,
    records: records,
    contexts: contexts,
    failures: failures,
    requireArtifacts: required,
  );

  test('later missing context artifact retains original scalar read', () {
    write(kDocsContextSourceReadFilename, sourcePacket(source));
    final records = <String, DocsSurfaceCaptureRecord>{};
    final failures = <String, String>{};
    retain(records, {}, failures);
    expect(records[entry.key]!.toJson(), source.toJson());
    expect(failures[entry.key], contains('context-read artifact is missing'));
  });
  test(
    'explicit context read failure preserves source and unavailable reason',
    () {
      write(kDocsContextSourceReadFilename, sourcePacket(source));
      write(kDocsContextReadFilename, {
        ...sourcePacket(source),
        'context': null,
        'reason': 'Actual context failed',
      });
      final records = <String, DocsSurfaceCaptureRecord>{};
      final contexts = <String, DocsContextRead>{};
      final failures = <String, String>{};
      retain(records, contexts, failures);
      expect(records[entry.key]!.toJson(), source.toJson());
      expect(contexts[entry.key]!.context, null);
      expect(failures[entry.key], 'Actual context failed');
    },
  );
  test('foreign durable record cannot replace a returned source record', () {
    final foreign = syntheticCaptureRequest(
      theme: ParityTheme.dark,
    ).unproved(platform: 'web', reason: 'Foreign fixture');
    write(kDocsContextSourceReadFilename, sourcePacket(foreign));
    final records = <String, DocsSurfaceCaptureRecord>{entry.key: source};
    final failures = <String, String>{};
    retain(records, {}, failures);
    expect(records[entry.key], same(source));
    expect(failures, contains(entry.key));
  });
  test('no completed packet after early source failure invents no read', () {
    final records = <String, DocsSurfaceCaptureRecord>{};
    final failures = <String, String>{};
    retain(records, {}, failures, required: false);
    expect(records, isEmpty);
    expect(failures, isEmpty);
  });
}
