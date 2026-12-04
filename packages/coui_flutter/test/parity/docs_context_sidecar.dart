import 'dart:convert';
import 'dart:io';

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';

/// Separate diagnostic output; it never rewrites a source observation.
final class NativeDocsContextSidecars {
  NativeDocsContextSidecars._(this.book, this.output);

  factory NativeDocsContextSidecars.open({
    required DocsSurfaceCaptureBook book,
    required Directory output,
  }) {
    final actual = output.absolute;
    if (FileSystemEntity.typeSync(actual.path, followLinks: false) ==
            FileSystemEntityType.link ||
        (actual.existsSync() && actual.listSync().isNotEmpty)) {
      throw const FileSystemException(
        'Context output must be a fresh directory.',
      );
    }
    actual.createSync(recursive: true);
    return NativeDocsContextSidecars._(book, actual);
  }

  final DocsSurfaceCaptureBook book;
  final Directory output;
  final Map<String, DocsSurfaceContextFacts> _facts = {};
  final Map<String, String> _failures = {};
  final Map<String, DocsSurfaceCaptureRecord> _records = {};

  void observed(String key, DocsSurfaceContextFacts actual) {
    _facts[key] = actual;
  }

  void failed(String key, Object error) {
    _failures[key] = '$error';
  }

  void sourceFailed(String key, Object error) {
    final record = _records[key];
    if (record == null) return;
    this.record(
      record,
      noReadStatus: DocsContextAuditStatus.notCompleted,
      noReadReason: 'The actual source read failed: $error',
    );
  }

  void record(
    DocsSurfaceCaptureRecord source, {
    required DocsContextAuditStatus noReadStatus,
    required String noReadReason,
  }) {
    final key = source.observation.key;
    _records[key] = source;
    final request = book.requests.singleWhere((request) => request.key == key);
    final actual = source.readEvent != null;
    final context = actual ? _facts[key] : null;
    final row = DocsSurfaceContextAuditRow(
      request: request,
      sourceRecord: source,
      platform: 'flutter',
      status: actual ? DocsContextAuditStatus.sampled : noReadStatus,
      context: context,
      reason: context != null
          ? null
          : actual
          ? _failures[key] ??
                'Phase1 actual context is unavailable for this selected recipe.'
          : noReadReason,
    );
    final file = File('${output.path}/$key.flutter.docs-context.v1.json');
    if (file.parent.absolute.path != output.path) {
      throw const FormatException('Context key is not a single filename.');
    }
    File('${file.path}.writing')
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(row.toJson())}\n',
        flush: true,
      )
      ..renameSync(file.path);
  }
}
