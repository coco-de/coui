import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:flutter/widgets.dart' show Element;

import '../../../../tool/parity/src/cli/docs_surface_output.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart' as model;
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_context.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_props_sample.dart';
import 'docs_capture_props_surface.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_context_sidecar.dart';
import 'parity_matrix_entry.dart';

/// Opt-in additive records. No record authenticates source or pair eligibility.
final class NativeDocsSurfaceSidecars {
  NativeDocsSurfaceSidecars._(
    this.book,
    this.output,
    this.sourceRoot,
    this._entries,
    this._contexts,
  );

  static bool isRequested({Map<String, String>? environment}) {
    final env = environment ?? Platform.environment;
    return (env['PARITY_DOCS_SURFACE_OBSERVATIONS_OUT']?.isNotEmpty ?? false) ||
        (env['PARITY_DOCS_SURFACE_REQUEST_BOOK']?.isNotEmpty ?? false) ||
        (env['PARITY_DOCS_SURFACE_CONTEXT_OUT']?.isNotEmpty ?? false);
  }

  /// Called before the legacy matrix's missing/empty-manifest skip paths.
  static void requireManifestForOptIn(
    File? manifest, {
    Map<String, String>? environment,
  }) {
    final env = environment ?? Platform.environment;
    if (!isRequested(environment: env)) return;
    if (manifest == null || !manifest.existsSync()) {
      throw const FormatException(
        'Explicit surface capture requires its original manifest.',
      );
    }
    final value =
        jsonDecode(manifest.readAsStringSync()) as Map<String, Object?>;
    final rows = value['entries'];
    if (rows is! List<Object?> || rows.isEmpty) {
      throw const FormatException(
        'Explicit surface capture requires a nonempty original roster.',
      );
    }
    final path = env['PARITY_DOCS_SURFACE_REQUEST_BOOK'];
    if (path == null || path.isEmpty || !File(path).existsSync()) {
      throw const FormatException(
        'Explicit surface capture requires its request book.',
      );
    }
  }

  static NativeDocsSurfaceSidecars? fromEnvironment({
    required File manifestFile,
    required Directory sourceRoot,
    Directory? canonicalOutput,
    Map<String, String>? environment,
  }) {
    final env = environment ?? Platform.environment;
    final out = env['PARITY_DOCS_SURFACE_OBSERVATIONS_OUT'];
    final path = env['PARITY_DOCS_SURFACE_REQUEST_BOOK'];
    final contextPath = env['PARITY_DOCS_SURFACE_CONTEXT_OUT'];
    if (!isRequested(environment: env)) {
      return null;
    }
    if (out == null || out.isEmpty || path == null || path.isEmpty) {
      throw const FormatException(
        'Surface output and request book are required together.',
      );
    }
    final bytes = manifestFile.readAsBytesSync();
    final manifest = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    final rows = (manifest['entries']! as List<Object?>)
        .map((row) => row! as Map<String, Object?>)
        .toList();
    final entries = rows.map(model.MatrixEntry.fromJson).toList();
    for (var index = 0; index < rows.length; index++) {
      if (docsSurfaceJsonSha256(rows[index]) !=
          docsSurfaceJsonSha256(entries[index].toJson())) {
        throw const FormatException(
          'Original full manifest descriptor changed.',
        );
      }
    }
    final book =
        DocsSurfaceCaptureBook.fromJson(
          jsonDecode(File(path).readAsStringSync()),
        )..requireEntries(
          entries,
          actualManifestSha256: docsSurfaceBytesSha256(bytes),
        );
    final output = Directory(out).absolute;
    if (FileSystemEntity.typeSync(output.path, followLinks: false) ==
            FileSystemEntityType.link ||
        (output.existsSync() && output.listSync().isNotEmpty)) {
      throw const FileSystemException(
        'Surface output must be a fresh directory.',
      );
    }
    if (contextPath != null &&
        contextPath.isNotEmpty &&
        canonicalOutput == null) {
      throw const FormatException(
        'Context opt-in requires the actual canonical output directory.',
      );
    }
    final contexts = contextPath == null || contextPath.isEmpty
        ? null
        : NativeDocsContextSidecars.open(
            book: book,
            output: prepareDocsSurfaceOutputDirectory(
              output: Directory(contextPath),
              canonicalOutput: canonicalOutput!,
              sourceRoot: sourceRoot,
              requestBook: File(path),
              additionalDisjointDirectories: [output],
            ),
          );
    output.createSync(recursive: true);
    final writer = NativeDocsSurfaceSidecars._(
      book,
      output,
      sourceRoot,
      {for (final entry in entries) entry.key: entry},
      contexts,
    );
    // Each whole-manifest row exists before capture. An interrupted/failed
    // initialization is still an I/O failure, not a claimed complete ledger.
    for (final request in book.requests) {
      writer
        .._writeRecord(
          request.unproved(
            platform: 'flutter',
            reason: 'Unattempted: no canonical entry read started.',
          ),
          noReadStatus: DocsContextAuditStatus.unattempted,
          noReadReason: 'No canonical entry read started.',
        )
        .._status(request.key, 'unattempted');
    }
    return writer;
  }

  final DocsSurfaceCaptureBook book;
  final Directory output;
  final Directory sourceRoot;
  final Map<String, model.MatrixEntry> _entries;
  final NativeDocsContextSidecars? _contexts;
  final Map<String, DocsScene> _scenes = {};
  final Map<String, DocsSurfaceCaptureRecord> _reads = {};
  final Set<String> _writtenReads = {};
  final Set<String> _finished = {};
  final Map<String, String> _readFailures = {};
  final Map<String, Object> _readErrors = {};
  final Map<String, Object> _contextErrors = {};
  final Map<String, String> _writeFailures = {};
  final Map<String, Object> _writeErrors = {};

  DocsSurfaceCaptureRequest requestFor(ParityMatrixEntry entry) {
    final original = _entries[entry.key];
    if (original == null ||
        original.component != entry.component ||
        original.variant != entry.variant ||
        (original.theme.name == 'dark') != entry.dark ||
        original.surfaceStyle.name != entry.surfaceStyleName ||
        original.probes.length != entry.probes.length) {
      throw const FormatException(
        'Native entry differs from original descriptor.',
      );
    }
    for (var index = 0; index < entry.probes.length; index++) {
      final a = original.probes[index];
      final b = entry.probes[index];
      if (a.role != b.role ||
          a.flutterFinder != b.flutterFinder ||
          a.nativeBoxSource != b.nativeBoxSource ||
          a.fields.map((f) => f.name).toSet().length != b.fields.length ||
          !a.fields.every((f) => b.fields.contains(f.name)) ||
          docsSurfaceJsonSha256(a.boxObservationSource?.toJson()) !=
              docsSurfaceJsonSha256(b.boxObservationSource)) {
        throw const FormatException(
          'Native probe differs from original descriptor.',
        );
      }
    }
    return book.requestFor(original);
  }

  DocsScene? _scene(ParityMatrixEntry entry) {
    if (!entry.variant.startsWith(docsScenePrefix)) return null;
    return _scenes.putIfAbsent(
      entry.key,
      () => resolveDocsScene(
        entry.component,
        entry.variant,
        contentDir: '${sourceRoot.path}/docs_core/content/components',
      ),
    );
  }

  bool needsReceipt(ParityMatrixEntry entry) {
    try {
      requestFor(entry);
      final scene = _scene(entry);
      return scene != null &&
          DocsCaptureSurface(
            scene,
            sourceComponent: entry.component,
          ).supportsPlayground;
    } on Object catch (error) {
      _readFailures[entry.key] = '$error';
      _readErrors[entry.key] = error;
      rethrow;
    }
  }

  void started(ParityMatrixEntry entry) {
    requestFor(entry);
    _status(entry.key, 'started');
  }

  /// Called synchronously on the final mounted return, before another await.
  void captured({
    required ParityMatrixEntry entry,
    required Element captureRoot,
    required OfficialPreviewReceipts? receipts,
    required SceneValueAuthority? authority,
    required Exception? sourceError,
    required String actualPhase,
  }) {
    try {
      _capture(
        entry: entry,
        captureRoot: captureRoot,
        receipts: receipts,
        authority: authority,
        sourceError: sourceError,
        actualPhase: actualPhase,
      );
    } on Object catch (error) {
      if (!identical(_writeErrors[entry.key], error) &&
          !identical(_contextErrors[entry.key], error)) {
        _readFailures[entry.key] = '$error';
        _readErrors[entry.key] = error;
      }
      rethrow;
    }
  }

  void _capture({
    required ParityMatrixEntry entry,
    required Element captureRoot,
    required OfficialPreviewReceipts? receipts,
    required SceneValueAuthority? authority,
    required Exception? sourceError,
    required String actualPhase,
  }) {
    final request = requestFor(entry);
    if (_finished.contains(entry.key)) {
      throw StateError('Duplicate final surface read.');
    }
    final scene = _scene(entry);
    if (scene == null || !needsReceipt(entry)) {
      _finish(
        request,
        request.unproved(
          platform: 'flutter',
          reason: 'The original scene has no supported selected-owner recipe.',
        ),
        noReadStatus: DocsContextAuditStatus.unsupported,
        noReadReason: 'The original scene has no selected-owner recipe.',
      );
      return;
    }
    if (sourceError != null) {
      _finish(
        request,
        request.unproved(
          platform: 'flutter',
          reason: 'Original source/receipt preparation failed: $sourceError',
        ),
      );
      throw sourceError;
    }
    if (authority == null || receipts == null) {
      _finish(
        request,
        request.unproved(
          platform: 'flutter',
          reason: 'Missing original source authority or official receipt.',
        ),
      );
      throw StateError('DOCS_SURFACE_MISSING_SOURCE_AUTHORITY_OR_RECEIPT');
    }
    // A supplied mismatch is a source error, never a missing-file fallback.
    final contract = request.requireScene(
      scene: scene,
      authority: authority.toJson(),
      manifestSha256: book.manifestSha256,
    );
    final receipt = receipts.requireMounted(
      captureRoot: captureRoot,
      entryKey: entry.key,
      component: entry.component,
      variant: entry.variant,
      epoch: receipts.epoch,
      sceneValueAuthority: authority,
    );
    if (!contract.supportsButtonPlayground) {
      final surface = NativeDocsPropsSurface.bind(
        contract: contract,
        receipt: receipt,
      );
      final sample = NativeDocsPropsSample.read(surface)..requireCurrent();
      final record = request.sampled(
        platform: 'flutter',
        values: sample.values,
        unproved: sample.unproved,
        raw: sample.raw,
        ownerEvidence: {
          'actualValueAuthority': authority.toJson(),
          'normalMountedReceiptCurrent': true,
          'selectedRecipe': contract.recipe!.name,
          'componentAttached': surface.geometry.attached,
          'paintAttached': surface.paint?.attached,
          'textAttached': surface.text?.attached,
          'layoutBoundsProveWholePaintExtent': false,
          'expandedConstraintProvenanceProved': false,
        },
        actualPhase: actualPhase,
      );
      sample.requireCurrent();
      _finish(request, record);
      return;
    }
    final surface = NativeDocsCaptureSurface.bind(
      contract: contract,
      receipt: receipt,
    );
    final padding = NativeDocsCapturePadding.bind(surface: surface);
    final sample = NativeDocsCaptureSample.read(surface, padding: padding)
      ..requireCurrent();
    final record = request.sampled(
      platform: 'flutter',
      values: sample.values,
      unproved: sample.unproved,
      raw: sample.raw,
      ownerEvidence: {
        'actualValueAuthority': authority.toJson(),
        'normalMountedReceiptCurrent': true,
        'sameSurfacePadding': identical(padding.surface, surface),
        'componentAttached': surface.geometry.attached,
        'paintAttached': surface.paint.attached,
        'textAttached': surface.text.attached,
        'layoutBoundsProveWholePaintExtent':
            surface.layoutBoundsProveWholePaintExtent,
        'expandedConstraintProvenanceProved':
            padding.expandedConstraintProvenanceProved,
      },
      actualPhase: actualPhase,
    );
    sample.requireCurrent();
    Object? contextError;
    StackTrace? contextStack;
    if (_contexts != null) {
      try {
        final context = NativeDocsCaptureContext.read(sample)
          ..requireFor(sample);
        _contexts.observed(entry.key, context.facts);
      } on Object catch (error, stack) {
        _contexts.failed(entry.key, error);
        _contextErrors[entry.key] = error;
        contextError = error;
        contextStack = stack;
      }
    }
    _finish(request, record);
    if (contextError != null) {
      Error.throwWithStackTrace(contextError, contextStack!);
    }
  }

  void succeeded(ParityMatrixEntry entry) =>
      _status(entry.key, 'canonical-artifacts-written');

  void failed(ParityMatrixEntry entry, Object error) {
    final request = requestFor(entry);
    // A real read must survive a later canonical/sidecar write failure. The
    // separate status retains the actual event if its primary write failed.
    if (!_finished.contains(entry.key)) {
      _writeRecord(
        request.unproved(
          platform: 'flutter',
          reason: 'Canonical entry failed: $error',
        ),
        noReadStatus: DocsContextAuditStatus.notCompleted,
        noReadReason: 'Canonical entry failed before a completed read: $error',
      );
    }
    if (_readFailures.containsKey(entry.key)) {
      _contexts?.sourceFailed(entry.key, error);
    }
    _status(
      entry.key,
      'failed',
      failure:
          identical(_readErrors[entry.key], error) ||
              identical(_writeErrors[entry.key], error) ||
              identical(_contextErrors[entry.key], error)
          ? null
          : '$error',
    );
  }

  void _finish(
    DocsSurfaceCaptureRequest request,
    DocsSurfaceCaptureRecord record, {
    DocsContextAuditStatus noReadStatus = DocsContextAuditStatus.notCompleted,
    String noReadReason = 'The supported source read did not complete.',
  }) {
    _finished.add(request.key);
    if (record.readEvent != null) _reads[request.key] = record;
    try {
      _writeRecord(
        record,
        noReadStatus: noReadStatus,
        noReadReason: noReadReason,
      );
      if (record.readEvent != null) _writtenReads.add(request.key);
      _status(
        request.key,
        record.readEvent == null ? 'unproved' : 'actual-read-recorded',
      );
    } on Object catch (error) {
      _writeFailures[request.key] = '$error';
      _writeErrors[request.key] = error;
      rethrow;
    }
  }

  void _writeRecord(
    DocsSurfaceCaptureRecord record, {
    required DocsContextAuditStatus noReadStatus,
    required String noReadReason,
  }) {
    _write(
      '${record.observation.key}.flutter.docs-surface.v1.json',
      record.toJson(),
    );
    // A later companion I/O error must not relabel the already-written v1 read.
    if (record.readEvent != null) _writtenReads.add(record.observation.key);
    _contexts?.record(
      record,
      noReadStatus: noReadStatus,
      noReadReason: noReadReason,
    );
  }

  void _status(String key, String state, {String? failure}) => _write(
    '$key.flutter.docs-surface-status.v1.json',
    {
      'schemaVersion': 1,
      'key': key,
      'captureId': book.captureId,
      'state': state,
      'readOutcome': _reads.containsKey(key)
          ? 'observed'
          : _readFailures.containsKey(key)
          ? 'failed'
          : _finished.contains(key)
          ? 'unproved'
          : state == 'unattempted'
          ? 'unattempted'
          : 'pending',
      'sourceReadFailure': _readFailures[key],
      if (_contexts != null)
        'contextReadFailure': _contextErrors[key]?.toString(),
      'sidecarWriteFailure': _writeFailures[key],
      'canonicalCaptureOrArtifactFailure': failure,
      'actualReadExists': _reads.containsKey(key),
      'primaryReadDurablyWritten': _writtenReads.contains(key),
      'readEventRetainedAfterPrimaryWriteFailure': _writtenReads.contains(key)
          ? null
          : _reads[key]?.readEvent,
    },
  );

  void _write(String name, Map<String, Object?> value) {
    final file = File('${output.path}/$name');
    if (file.parent.absolute.path != output.path) {
      throw const FormatException(
        'Surface key is not a single output filename.',
      );
    }
    File('${file.path}.writing')
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(value)}\n',
        flush: true,
      )
      ..renameSync(file.path);
  }
}
