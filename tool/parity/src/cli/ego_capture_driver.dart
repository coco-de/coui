/// Shared explicit Ego capture driver; ordinary defaults remain unchanged.
library;

import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart'
    show resolveDocsScene;
import 'package:docs_core/internal/preview/scenes.dart' show docsScenePrefix;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;

import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';
import '../model/matrix_entry.dart';
import '../source/docs_capture_surface.dart';
import '../web/docs_context_read.dart';
import '../web/docs_context_request_head.dart';
import '../web/ego_capture_backend.dart';
import '../web/local_fonts.dart';
import '../web/local_icons.dart';
import '../web/offline_tailwind_harness.dart';
import '../web/web_capture_backend.dart';
import 'docs_surface_output.dart';
import 'flags.dart';

Future<void> runEgoCapture(
  List<String> args, {
  Directory? docsContextAuditOut,
}) async {
  try {
    await _capture(args, docsContextAuditOut: docsContextAuditOut);
  } on Object catch (error) {
    stderr.writeln('Ego capture infrastructure failure: $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

Future<void> _capture(
  List<String> args, {
  Directory? docsContextAuditOut,
}) async {
  final flags = parseFlags(args);
  final boxOutPath = flags['box-observations'];
  if (boxOutPath != null && boxOutPath.isEmpty) {
    throw ArgumentError(
      '--box-observations requires an owned output directory',
    );
  }
  final boxOut = boxOutPath == null ? null : Directory(boxOutPath);
  final surfaceOutPath = flags['docs-surface-observations'];
  final surfaceBookPath = flags['docs-surface-request-book'];
  if ((surfaceOutPath == null) != (surfaceBookPath == null) ||
      surfaceOutPath?.isEmpty == true ||
      surfaceBookPath?.isEmpty == true) {
    throw ArgumentError(
      'Docs surface observations require an output directory '
      'and original request book.',
    );
  }
  if (docsContextAuditOut != null && surfaceBookPath == null) {
    throw ArgumentError(
      'Context audit requires the original surface book/output.',
    );
  }
  final space = int.tryParse(flags['space'] ?? '');
  if (space == null ||
      ['manifest', 'out', 'work', 'page'].any((key) => flags[key] == null)) {
    stderr.writeln(
      'Required: --manifest=PATH --out=DIR --work=OWNED_DIR '
      '--space=ID --page=LABEL',
    );
    exitCode = ParityExitCode.infraFailed;
    return;
  }
  final decoded =
      jsonDecode(File(flags['manifest']!).readAsStringSync()) as Map;
  final entries = [
    for (final raw in decoded['entries'] as List)
      MatrixEntry.fromJson((raw as Map).cast<String, Object?>()),
  ];
  final surfaceBook = surfaceBookPath == null
      ? null
      : DocsSurfaceCaptureBook.fromJson(
          jsonDecode(File(surfaceBookPath).readAsStringSync()),
        );
  surfaceBook?.requireEntries(
    entries,
    actualManifestSha256: sha256
        .convert(File(flags['manifest']!).readAsBytesSync())
        .toString(),
  );
  final surfaceOut = surfaceOutPath == null
      ? null
      : prepareDocsSurfaceOutputDirectory(
          output: Directory(surfaceOutPath),
          canonicalOutput: Directory(flags['out']!),
          sourceRoot: findRepoRoot(),
          requestBook: File(surfaceBookPath!),
        );
  final contextOut = docsContextAuditOut == null
      ? null
      : prepareDocsSurfaceOutputDirectory(
          output: docsContextAuditOut,
          canonicalOutput: Directory(flags['out']!),
          sourceRoot: findRepoRoot(),
          requestBook: File(surfaceBookPath!),
          additionalDisjointDirectories: [
            surfaceOut!,
            Directory(flags['work']!),
          ],
        );
  final out = Directory(flags['out']!)..createSync(recursive: true);
  final work = Directory(flags['work']!)..createSync(recursive: true);
  final config = ThemeConfig.defaults();
  final tailwind = loadVendoredTailwindScript();
  final fonts = buildLocalFontFaceCss();
  final icons = buildLocalIconifyHeadHtml();
  final failures = <String, String>{};
  final boxCounts = <String, int>{};
  final surfaceRecords = <String, DocsSurfaceCaptureRecord>{};
  final surfaceReads = <String, String>{};
  final surfaceArtifacts = <String, String>{};
  final contexts = <String, DocsContextRead>{};
  final contextFailures = <String, String>{};
  var done = 0;
  for (final entry in entries) {
    done++;
    var contextExpected = false;
    if (surfaceBook != null) {
      surfaceReads[entry.key] = 'notCompleted';
      surfaceArtifacts[entry.key] = 'notAttempted';
    }
    try {
      contextExpected =
          contextOut != null &&
          entry.variant.startsWith(docsScenePrefix) &&
          DocsCaptureSurface(
            resolveDocsScene(entry.component, entry.variant),
            sourceComponent: entry.component,
          ).supportsButtonPlayground;
      final result = await captureEgoEntry(
        entry: entry,
        additiveBoxObservations: boxOut != null,
        docsSurfaceRequest: surfaceBook?.requestFor(entry),
        docsSurfaceManifestSha256: surfaceBook?.manifestSha256,
        docsContextAudit: contextOut != null,
        sourceManifest: File(flags['manifest']!),
        space: space,
        page: flags['page']!,
        workDir: Directory('${work.path}/${entry.key}'),
        themeConfig: config,
        vendoredTailwindScript: tailwind,
        fontFaceCss: fonts,
        iconifyHeadHtml: icons,
      );
      if (result.docsSurface case final record?) {
        surfaceRecords[entry.key] = record;
        surfaceReads[entry.key] = record.readEvent == null
            ? 'unsupported'
            : 'sampled';
      }
      if (contextExpected && result.docsSurface?.readEvent != null) {
        retainDocsContextRead(
          entry: entry,
          request: surfaceBook!.requestFor(entry),
          work: work,
          records: surfaceRecords,
          contexts: contexts,
          failures: contextFailures,
          requireArtifacts: true,
        );
      } else if (contextOut != null && result.docsSurface?.readEvent != null) {
        contexts[entry.key] = const DocsContextRead(
          null,
          'The context reader currently has a normal Button recipe only.',
        );
      }
      if (surfaceBook != null) {
        surfaceArtifacts[entry.key] = 'writing';
      }
      writeWebCaptureArtifacts(
        result: result,
        entry: entry,
        outDir: out,
        boxObservationOutDir: boxOut,
        docsSurfaceOutDir: surfaceOut,
      );
      if (surfaceBook != null) {
        surfaceArtifacts[entry.key] = 'written';
      }
      for (final observation in result.boxPaddingByRole.values) {
        final status = observation['status']! as String;
        boxCounts.update(status, (count) => count + 1, ifAbsent: () => 1);
      }
    } on Object catch (error) {
      failures[entry.key] = '$error';
      if (contextExpected) {
        retainDocsContextRead(
          entry: entry,
          request: surfaceBook!.requestFor(entry),
          work: work,
          records: surfaceRecords,
          contexts: contexts,
          failures: contextFailures,
          requireArtifacts: false,
        );
        if (surfaceRecords[entry.key]?.readEvent != null) {
          surfaceReads[entry.key] = 'sampled';
        }
      }
      if (surfaceArtifacts[entry.key] == 'writing') {
        surfaceArtifacts[entry.key] = 'writeFailed';
      }
      stderr.writeln('${entry.key}: $error');
      // A native failure may mean control was handed back to the user.
      // Stop rather than retrying another entry against that page.
      break;
    }
    if (done % 25 == 0 || done == entries.length) {
      stdout.writeln('[capture_egolite] $done/${entries.length}');
    }
  }
  if (surfaceBook != null) {
    surfaceOut!.createSync(recursive: true);
    for (final record in surfaceBook.completeRecords(
      platform: 'web',
      records: surfaceRecords,
      failures: failures,
    )) {
      File(
        '${surfaceOut.path}/${record.observation.key}.web.docs-surface.v1.json',
      ).writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(record.toJson()),
      );
    }
    File(
      '${surfaceOut.path}/docs-surface-completeness.v1.json',
    ).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': 1,
        'entriesExpected': entries.length,
        'recordsWritten': entries.length,
        'actualReadEvents': surfaceRecords.values
            .where((r) => r.readEvent != null)
            .length,
        'captureFailures': failures,
        'rows': [
          for (final entry in entries)
            {
              'key': entry.key,
              'readOutcome': surfaceReads[entry.key] ?? 'unattempted',
              'artifactOutcome': surfaceArtifacts[entry.key] ?? 'notAttempted',
              if (failures.containsKey(entry.key)) 'error': failures[entry.key],
            },
        ],
        'sourceAuthenticatedEligible': false,
        'pairGateEvaluated': false,
        'canonicalCutover': false,
      }),
    );
  }
  if (boxOut != null) {
    boxOut.createSync(recursive: true);
    File('${boxOut.path}/box-observation-completeness.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'entriesExpected': entries.length,
        'sourceCompleteWeb': boxCounts['source-complete'] ?? 0,
        'incomplete': boxCounts['incomplete'] ?? 0,
        'notRequested': boxCounts['not-requested'] ?? 0,
        'captureFailures': failures.keys.toList(),
        'pairGateEvaluated': false,
        'sameQuantityEligibleValidated': 0,
        'canonicalCutover': false,
      }),
    );
  }
  File('${out.path}/egolite-capture-exit.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'entries': entries.length,
      'attempted': done,
      'succeeded': done - failures.length,
      'unattempted': entries.length - done,
      'failures': failures,
      'backend': 'Native Ego Lite; existing space/page only',
      'space': space,
      'page': flags['page'],
    }),
  );
  if (contextOut != null) {
    final completed = {
      for (final r in surfaceBook!.completeRecords(
        platform: 'web',
        records: surfaceRecords,
        failures: failures,
      ))
        r.observation.key: r,
    };
    final rows = <DocsSurfaceContextAuditRow>[];
    for (final request in surfaceBook.requests) {
      final source = completed[request.key]!;
      final status = source.readEvent != null
          ? DocsContextAuditStatus.sampled
          : switch (surfaceReads[request.key]) {
              'unsupported' => DocsContextAuditStatus.unsupported,
              'notCompleted' => DocsContextAuditStatus.notCompleted,
              _ => DocsContextAuditStatus.unattempted,
            };
      final context = contexts[request.key];
      final row = DocsSurfaceContextAuditRow(
        request: request,
        sourceRecord: source,
        platform: 'web',
        status: status,
        context: context?.context,
        reason: context?.context != null
            ? null
            : context?.reason ??
                  contextFailures[request.key] ??
                  failures[request.key] ??
                  (status == DocsContextAuditStatus.unsupported
                      ? 'The original source has no supported selected owner.'
                      : status == DocsContextAuditStatus.unattempted
                      ? 'This original request was not attempted.'
                      : 'The requested context read did not complete.'),
      );
      rows.add(row);
      final file = File(
        '${contextOut.path}/${request.key}.web.docs-context.v1.json',
      );
      if (file.parent.absolute.path != contextOut.path) {
        throw const FormatException('Context key is not a single filename.');
      }
      file.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(row.toJson())}\n',
      );
    }
    final audit = DocsSurfaceContextAuditBook(
      requests: surfaceBook,
      platform: 'web',
      rows: rows,
    );
    File('${contextOut.path}/docs-context-audit.v1.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(audit.toJson())}\n',
    );
    File(
      '${contextOut.path}/docs-context-artifact-status.v1.json',
    ).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': 1,
        'entriesExpected': entries.length,
        'sourceReadOutcomes': surfaceReads,
        'canonicalArtifactOutcomes': surfaceArtifacts,
        'contextArtifactFailures': contextFailures,
        'captureFailures': failures,
        'sourceAuthenticated': false,
        'pairEligible': false,
      })}\n',
    );
  }
  exitCode = failures.isEmpty && contextFailures.isEmpty
      ? ParityExitCode.ok
      : ParityExitCode.infraFailed;
}

/// Uses only the normal worker's separately persisted actual read. A later
/// context/PNG/write failure never manufactures or erases a scalar read.
void retainDocsContextRead({
  required MatrixEntry entry,
  required DocsSurfaceCaptureRequest request,
  required Directory work,
  required Map<String, DocsSurfaceCaptureRecord> records,
  required Map<String, DocsContextRead> contexts,
  required Map<String, String> failures,
  required bool requireArtifacts,
}) {
  final base = '${work.path}/${entry.key}';
  final sourceFile = File('$base/$kDocsContextSourceReadFilename');
  final contextFile = File('$base/$kDocsContextReadFilename');
  try {
    if (!sourceFile.existsSync()) {
      if (requireArtifacts) {
        throw const FormatException('Actual source-read artifact is missing.');
      }
      return;
    }
    final source = validateDocsContextSourceRead(
      jsonDecode(sourceFile.readAsStringSync()),
      request: request,
    );
    final prior = records[entry.key];
    if (prior != null &&
        docsSurfaceJsonSha256(prior.toJson()) !=
            docsSurfaceJsonSha256(source.toJson())) {
      throw const FormatException(
        'Returned and retained actual source reads differ.',
      );
    }
    records[entry.key] = source;
    if (!contextFile.existsSync()) {
      throw const FormatException('Actual context-read artifact is missing.');
    }
    final context = validateDocsContextRead(
      jsonDecode(contextFile.readAsStringSync()),
      request: request,
      sourceRecord: source,
    );
    contexts[entry.key] = context;
    if (context.context == null) {
      failures[entry.key] = context.reason!;
    }
  } on Object catch (error) {
    failures[entry.key] = '$error';
  }
}
