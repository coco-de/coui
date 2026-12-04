import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_surface_context_audit.dart';

/// Offline data-integrity audit only.
/// Never captures, authenticates or compares.
void main(List<String> args) {
  try {
    _audit(args);
  } on Object catch (error) {
    stderr.writeln('[docs_context_audit] $error');
    exitCode = 1;
  }
}

void _audit(List<String> args) {
  const names = {'requests', 'records', 'contexts', 'platform', 'output'};
  final flags = <String, String>{};
  for (var i = 0; i < args.length; i += 2) {
    if (i + 1 >= args.length ||
        !args[i].startsWith('--') ||
        !names.contains(args[i].substring(2)) ||
        flags.containsKey(args[i].substring(2))) {
      throw const FormatException('Expected each named input exactly once.');
    }
    flags[args[i].substring(2)] = args[i + 1];
  }
  if (flags.length != names.length) {
    throw const FormatException(
      'Use --requests BOOK --records RECORDS --contexts CONTEXTS '
      '--platform web|flutter --output NEW_EXTERNAL_JSON.',
    );
  }
  final inputs = <String, List<int>>{};
  Object? read(String name) {
    final file = File(flags[name]!);
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Each input must be a regular JSON file.');
    }
    final bytes = file.readAsBytesSync();
    inputs[file.resolveSymbolicLinksSync()] = bytes;
    return jsonDecode(utf8.decode(bytes));
  }

  final requests = DocsSurfaceCaptureBook.fromJson(read('requests'));
  final recordInput = _object(read('records'));
  final contexts = _object(read('contexts'));
  if (recordInput.keys.length != 1 ||
      recordInput['records'] is! List ||
      contexts.keys.length != 1 ||
      contexts['rows'] is! List) {
    throw const FormatException('Expected records and explicit context rows.');
  }
  final byKey = {for (final r in requests.requests) r.key: r};
  final records = <String, DocsSurfaceCaptureRecord>{};
  for (final raw in recordInput['records']! as List) {
    final record = _object(raw);
    final key = _object(record['observation'])['key'];
    if (key is! String || !byKey.containsKey(key) || records.containsKey(key)) {
      throw const FormatException('Foreign or duplicate source record.');
    }
    records[key] = DocsSurfaceCaptureRecord.fromJson(
      raw,
      request: byKey[key]!,
    );
  }
  final rawRows = contexts['rows']! as List;
  if (rawRows.length != requests.requests.length) {
    throw const FormatException('Every original requested row is required.');
  }
  final rows = <DocsSurfaceContextAuditRow>[];
  for (final (i, request) in requests.requests.indexed) {
    final raw = _object(rawRows[i]);
    if (raw.length != 4 ||
        !raw.keys.toSet().containsAll({
          'key',
          'sourceReadStatus',
          'context',
          'reason',
        }) ||
        raw['key'] != request.key) {
      throw const FormatException('Context rows changed original order/shape.');
    }
    final statuses = DocsContextAuditStatus.values.where(
      (s) => s.name == raw['sourceReadStatus'],
    );
    if (statuses.length != 1 ||
        (raw['reason'] != null && raw['reason'] is! String)) {
      throw const FormatException('Explicit context progress/reason required.');
    }
    rows.add(
      DocsSurfaceContextAuditRow(
        request: request,
        sourceRecord: records[request.key],
        platform: flags['platform']!,
        status: statuses.single,
        context: raw['context'] == null
            ? null
            : DocsSurfaceContextFacts.fromJson(raw['context']),
        reason: raw['reason'] as String?,
      ),
    );
  }
  final audit = DocsSurfaceContextAuditBook(
    requests: requests,
    platform: flags['platform']!,
    rows: rows,
  );
  DocsSurfaceContextAuditBook.fromJson(
    audit.toJson(),
    requests: requests,
    sourceRecords: records,
  );
  final output = File(p.absolute(flags['output']!));
  final parent = output.parent.resolveSymbolicLinksSync();
  final target = p.join(parent, p.basename(output.path));
  final source = File.fromUri(
    Platform.script,
  ).parent.parent.parent.resolveSymbolicLinksSync();
  if (p.isWithin(source, target) ||
      target == source ||
      inputs.containsKey(target) ||
      FileSystemEntity.typeSync(target, followLinks: false) !=
          FileSystemEntityType.notFound) {
    throw const FormatException('A fresh external output path is required.');
  }
  for (final input in inputs.entries) {
    if (docsSurfaceBytesSha256(File(input.key).readAsBytesSync()) !=
        docsSurfaceBytesSha256(input.value)) {
      throw const FormatException('Original input changed during audit.');
    }
  }
  File(target).createSync(exclusive: true);
  File(target).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(audit.toJson())}\n',
    flush: true,
  );
  for (final input in inputs.entries) {
    if (docsSurfaceBytesSha256(File(input.key).readAsBytesSync()) !=
        docsSurfaceBytesSha256(input.value)) {
      throw const FormatException('Input changed while publishing audit.');
    }
  }
  stdout.writeln(
    '[docs_context_audit] ${rows.length} original rows/all17 fields; '
    'sourceAuthenticated=false, pairEligible=false; no numeric verdict.',
  );
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a string-key object.');
  }
  return Map<String, Object?>.from(value);
}
