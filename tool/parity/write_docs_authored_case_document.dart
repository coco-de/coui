import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;
import 'package:path/path.dart' as p;

import 'src/cli/docs_surface_output.dart';
import 'src/model/docs_authored_variant_row_case.dart';
import 'src/model/docs_normal_capture_context.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_variant_row_body.dart';
import 'src/model/docs_variant_row_surface_transport.dart'
    show kDocsVariantRowSurfaceHarnessPolicy;
import 'src/model/matrix_entry.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/web_capture_backend.dart';

/// Authors one normal document around a fixed authored-case compiled entry.
/// Derived from the qualified ordinary writer; no alternate renderer or style.
/// Root supplies one complete original supported descriptor; all whole books
/// remain literal and complete. No factory, renderer or browser executes here.
void main(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'body-book',
    'body-book-sha256',
    'descriptor',
    'javascript',
    'javascript-sha256',
    'out',
    'context-profile',
    'compiled-entry',
    'case-book',
    'case-book-sha256',
  };
  final flags = <String, String>{};
  for (final argument in args) {
    final split = argument.indexOf('=');
    if (!argument.startsWith('--') || split < 3) {
      throw ArgumentError('Closed --name=value arguments required');
    }
    final name = argument.substring(2, split);
    if (!names.contains(name) || flags.containsKey(name)) {
      throw ArgumentError('Unknown or repeated flag: $name');
    }
    flags[name] = argument.substring(split + 1);
  }
  if (flags.length != names.length || flags.values.any((v) => v.isEmpty)) {
    throw ArgumentError('All twelve explicit flags required');
  }
  File input(String name) {
    final file = File(flags[name]!);
    if (!p.isAbsolute(file.path) ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw ArgumentError('Actual absolute regular input required: $name');
    }
    return file;
  }

  const entriesAllowed = {
    'tool/parity/src/web/docs_authored_case_entry.dart',
    'tool/parity/test/web/docs_authored_case_test.dart',
    'tool/parity/test/web/docs_authored_case_before_accept_test.dart',
    'tool/parity/test/web/docs_authored_case_unmount_test.dart',
    'tool/parity/test/web/docs_authored_case_selected_root_changed_test.dart',
    'tool/parity/test/web/docs_authored_case_selected_root_moved_test.dart',
    'tool/parity/test/web/docs_authored_case_selected_root_reparent_test.dart',
    'tool/parity/test/web/docs_authored_case_viewport_frame_test.dart',
    'tool/parity/test/web/docs_authored_case_viewport_frame_closed_test.dart',
    'tool/parity/test/web/docs_authored_case_viewport_frame_default_off_test.dart',
    'tool/parity/test/web/docs_authored_case_viewport_frame_scrolled_test.dart',
    'tool/parity/test/web/docs_authored_case_logical_surface_test.dart',
    'tool/parity/test/web/docs_authored_case_logical_surface_text_test.dart',
    'tool/parity/test/web/docs_authored_case_logical_surface_paint_test.dart',
    'tool/parity/test/web/docs_authored_case_logical_surface_revoke_test.dart',
  };
  final compiledEntry = flags['compiled-entry']!;
  if (!entriesAllowed.contains(compiledEntry)) {
    throw const FormatException(
      'One of the fixed authored-case compiled entries required',
    );
  }

  final profile = DocsNormalCaptureProfile.fromName(flags['context-profile']!);
  final manifest = input('manifest');
  final bodyFile = input('body-book');
  final descriptor = input('descriptor');
  final javascript = input('javascript');
  final root = findRepoRoot();
  final compiledRoot = Directory.fromUri(
    Platform.script.resolve('../../'),
  ).resolveSymbolicLinksSync();
  if (!p.equals(root.resolveSymbolicLinksSync(), compiledRoot)) {
    throw const FormatException('Own Web checkout and operator imports differ');
  }
  final caseFile = input('case-book');
  final caseBytes = caseFile.readAsBytesSync();
  if (docsSurfaceBytesSha256(caseBytes) != flags['case-book-sha256']) {
    throw const FormatException('Whole original case literal changed');
  }
  final manifestBytes = manifest.readAsBytesSync();
  final bodyBytes = bodyFile.readAsBytesSync();
  final scriptBytes = javascript.readAsBytesSync();
  if (docsSurfaceBytesSha256(manifestBytes) != flags['manifest-sha256'] ||
      docsSurfaceBytesSha256(bodyBytes) != flags['body-book-sha256'] ||
      docsSurfaceBytesSha256(scriptBytes) != flags['javascript-sha256']) {
    throw const FormatException('Actual literal input SHA changed');
  }
  final manifestJson = jsonDecode(utf8.decode(manifestBytes));
  if (manifestJson is! Map ||
      manifestJson.length != 1 ||
      manifestJson['entries'] is! List) {
    throw const FormatException('Whole original manifest required');
  }
  final entries = [
    for (final value in manifestJson['entries']! as List)
      MatrixEntry.fromJson(Map<String, Object?>.from(value as Map)),
  ];
  final bodyJson = jsonDecode(utf8.decode(bodyBytes));
  final book = DocsVariantRowBodyBook.fromJson(bodyJson)
    ..requireOriginal(
      entries: entries,
      actualManifestSha256: flags['manifest-sha256']!,
    );
  if (entries.length != 280 ||
      book.cases.length != 280 ||
      entries.any((row) => row.component != 'button') ||
      book.cases.where((row) => row.supportsBody).length != 70 ||
      book.cases.where((row) => !row.supportsBody).length != 210) {
    throw const FormatException('Whole original Button280/70+210 required');
  }
  final authoredCases = DocsAuthoredVariantRowCaseBook.fromJson(
    jsonDecode(utf8.decode(caseBytes)),
    original: book,
  );
  if (authoredCases.rows.length != 280 ||
      authoredCases.rows.where((row) => row.supported).length != 70) {
    throw const FormatException('Whole authored280/70+210 required');
  }
  // Read current own declared origins; never amend any literal book values.
  for (final source in book.sources.values) {
    final file = File(p.join(root.path, source.repoPath));
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        !p.isWithin(compiledRoot, file.resolveSymbolicLinksSync())) {
      throw const FormatException('Own current regular normal origin required');
    }
    final bytes = file.readAsBytesSync();
    if (bytes.length != source.bytes ||
        docsSurfaceBytesSha256(bytes) != source.sha256) {
      throw const FormatException('Own declared normal origin changed');
    }
  }
  final original = Map<String, Object?>.from(
    jsonDecode(descriptor.readAsStringSync()) as Map,
  );
  final entry = MatrixEntry.fromJson(original);
  if (docsSurfaceJsonSha256(entry.toJson()) !=
      docsSurfaceJsonSha256(original)) {
    throw const FormatException('Original descriptor shape changed');
  }
  final selected = book.caseFor(entry);
  if (!selected.supportsBody) {
    throw const FormatException('An original supported descriptor is required');
  }
  final heads = <String>{};
  final trees = <String>{};
  for (final request in book.originalBook.requests) {
    final identity = request.identity.toJson();
    heads.add(identity['sourceHead']! as String);
    trees.add(identity['sourceTree']! as String);
    if (!identical(DocsNormalCaptureProfile.fromRequest(request), profile)) {
      throw const FormatException('One unchanged declared profile required');
    }
  }
  if (heads.length != 1 || trees.length != 1) {
    throw const FormatException('One actual source epoch required');
  }
  void requireCurrentEpoch() {
    String git(List<String> arguments) {
      final result = Process.runSync(
        'git',
        arguments,
        workingDirectory: root.path,
        environment: {...Platform.environment, 'GIT_OPTIONAL_LOCKS': '0'},
      );
      if (result.exitCode != 0) {
        throw StateError('Actual source epoch read failed');
      }
      return (result.stdout as String).trim();
    }

    if (git(['rev-parse', 'HEAD']) != heads.single ||
        git(['rev-parse', 'HEAD^{tree}']) != trees.single ||
        git(['status', '--porcelain=v1', '--untracked-files=all']).isNotEmpty ||
        docsSurfaceBytesSha256(caseFile.readAsBytesSync()) !=
            flags['case-book-sha256']) {
      throw StateError(
        'Current source/case input changed during normal author',
      );
    }
  }

  requireCurrentEpoch();
  final script = utf8.decode(scriptBytes);
  if (docsSurfaceBytesSha256(utf8.encode(script)) !=
          docsSurfaceBytesSha256(scriptBytes) ||
      script.toLowerCase().contains('</script')) {
    throw const FormatException('Exact UTF8 script must be safe to inline');
  }
  String safe(String text) =>
      text.replaceAll('<', r'\u003c').replaceAll('&', r'\u0026');
  final payload = safe(
    jsonEncode({
      'schemaVersion': 1,
      'manifestLiteral': utf8.decode(manifestBytes),
      'bodyBookLiteral': utf8.decode(bodyBytes),
    }),
  );
  const inertHeadId = '__COUI_DOCS_LIVE_SOURCE_INPUT_V1__';
  const inertHeadType = 'application/vnd.coui.docs-live-source+json';
  const caseHeadId = '__COUI_DOCS_AUTHORED_CASE_BOOK_V1__';
  const caseHeadType = 'application/vnd.coui.docs-authored-case+json';
  final inert = [
    '<script id="$inertHeadId" type="$inertHeadType">$payload</script>',
    '<script id="$caseHeadId" type="$caseHeadType">${safe(utf8.decode(caseBytes))}</script>',
  ].join();
  if (!p.isAbsolute(flags['out']!)) {
    throw ArgumentError('Fresh absolute output directory required');
  }
  final output = prepareDocsSurfaceOutputDirectory(
    output: Directory(flags['out']!),
    canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
    sourceRoot: root,
    requestBook: bodyFile,
    additionalDisjointDirectories: [
      manifest.parent,
      bodyFile.parent,
      descriptor.parent,
      javascript.parent,
      caseFile.parent,
    ],
  );
  final html = writeNormalDocsSurfaceHarnessFile(
    entry: entry,
    bodyHtml: '<script>$script</script>',
    themeConfig: ThemeConfig.defaults(),
    vendoredTailwindScript: loadVendoredTailwindScript(),
    fontFaceCss: buildLocalFontFaceCss(),
    iconifyHeadHtml: buildLocalIconifyHeadHtml(),
    harnessDir: output,
  );
  final normal = html.readAsStringSync();
  if (normal.split('</head>').length != 2) {
    throw StateError('Exactly one normal harness HEAD required');
  }
  html.writeAsStringSync(
    normal.replaceFirst('</head>', '$inert</head>'),
    flush: true,
  );
  final index = {
    'schemaVersion': 1,
    'kind': 'normal-fixed-entry-authored-case-document-inputs',
    'sourceHead': heads.single,
    'sourceTree': trees.single,
    'key': entry.key,
    'descriptor': entry.toJson(),
    'contextProfile': profile.toJson(),
    'wholeOriginalRows': book.cases.length,
    'supportedOriginalRows': 70,
    'explicitUnsupportedOriginalRows': 210,
    'originalSlot': entries.indexWhere((row) => row.key == entry.key),
    'inertHeadId': inertHeadId,
    'inertHeadType': inertHeadType,
    'literalCarrierKeys': [
      'schemaVersion',
      'manifestLiteral',
      'bodyBookLiteral',
    ],
    'caseHeadId': caseHeadId,
    'caseHeadType': caseHeadType,
    'authoredCaseBookRef': _ref(caseFile),
    'wholeManifestAndBodyBookLiteralStringsPreserved': true,
    'compiledEntryRequiredByRootPreflight': compiledEntry,
    'routeIsRootOwnedFutureFragmentNotEmbeddedAuthority': true,
    'manifestRef': _ref(manifest),
    'bodyBookRef': _ref(bodyFile),
    'descriptorRef': _ref(descriptor),
    'javascriptRef': _ref(javascript),
    'htmlRef': _ref(html),
    'harnessPolicy': kDocsVariantRowSurfaceHarnessPolicy,
    'rawNormalEmitterPreservedExceptWholeInertHeadInsertion': true,
    'javascriptBytesUnchanged': true,
    'componentFactoryExecutedByGenerator': false,
    'productionEntryExecutedByGenerator': false,
    'testCallbacksExecutedByGenerator': false,
    'CLIPlatformReporterCredit': false,
    ...kDocsAuthoredCaseUnprovedGates,
  };
  File(p.join(output.path, 'normal-Root-document-inputs.json'))
    ..createSync(exclusive: true)
    ..writeAsStringSync('${jsonEncode(index)}\n', flush: true);
  requireCurrentEpoch();
}

Map<String, Object?> _ref(File file) {
  final info = file.statSync();
  final bytes = file.readAsBytesSync();
  return {
    'path': file.path,
    'sha256': docsSurfaceBytesSha256(bytes),
    'bytes': bytes.length,
    'mode': '0o${(info.mode & 0xfff).toRadixString(8)}',
  };
}
