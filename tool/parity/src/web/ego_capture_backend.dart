import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' show Rectangle;
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart'
    show resolveDocsScene;
import 'package:docs_core/internal/preview/scenes.dart' show docsScenePrefix;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;

import '../model/capture_motion.dart';
import '../model/capture_surface.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/matrix_entry.dart';
import '../model/network_image_fixture.dart';
import '../model/property_field.dart';
import '../source/docs_capture_surface.dart';
import '../source/playground_value_authority.dart';
import 'bottom_action_bar_ssr_source.dart';
import 'box_padding_observation_probe.dart';
import 'breakpoint_showcase_ssr_source.dart';
import 'card_accordion_frame_ssr_source.dart';
import 'client_box_source_protocol.dart';
import 'computed_style_probe.dart';
import 'docs_context_binding.dart';
import 'docs_context_request_head.dart';
import 'docs_playground_binding.dart';
import 'docs_size_ssr_source.dart';
import 'docs_surface_request_head.dart';
import 'element_capture.dart';
import 'framed_collection_ssr_source.dart';
import 'public_wrapper_ssr_source.dart';
import 'runtime_capture.dart';
import 'scope_allocation_ssr_source.dart';
import 'showcase_allocation_ssr_source.dart';
import 'stepper_horizontal_ssr_source.dart';
import 'text_showcase_ssr_source.dart';
import 'web_capture_backend.dart';

// Operational file-bridge polling; unrelated to product animation timing.
const _kClipBridgePollInterval = Duration(milliseconds: 10);

// Operational process deadlines; unrelated to product animation timing.
const _kEgoCleanupGrace = Duration(seconds: 15);
const _kEgoKillGrace = Duration(seconds: 5);
const _kEgoRestoreCallTimeout = Duration(seconds: 2);

/// Publishes generic archived capture data, separately from legacy raw results.
/// The worker serializes this HTML after its one sampler in the same evaluate.
void writeEgoPlaygroundHtmlReference({
  required File html,
  required File reference,
  required String entryKey,
  required String harnessURL,
}) {
  final temporary = File('${reference.path}.tmp');
  if (FileSystemEntity.typeSync(html.path, followLinks: false) !=
          FileSystemEntityType.file ||
      FileSystemEntity.typeSync(reference.path, followLinks: false) !=
          FileSystemEntityType.notFound ||
      FileSystemEntity.typeSync(temporary.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
    throw StateError('PLAYGROUND_CURRENT_HTML_ARCHIVE_REQUIRED');
  }
  final bytes = html.readAsBytesSync();
  if (utf8.decode(bytes).isEmpty) {
    throw StateError('PLAYGROUND_CURRENT_HTML_ARCHIVE_REQUIRED');
  }
  temporary
    ..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'kind': 'recorded-client-docs-playground-html-v1',
        'entryKey': entryKey,
        'role': 'root',
        'harnessURL': harnessURL,
        'renderPhase': 'client-settled',
        'observationBoundary':
            'after-original-combined-sampler-same-evaluation',
        'encoding': 'utf-8',
        'html': {
          'path': html.absolute.path,
          'sha256': sha256.convert(bytes).toString(),
          'bytes': bytes.length,
          'mode': '0o${(html.statSync().mode & 0x1ff).toRadixString(8)}',
        },
      }),
      flush: true,
    )
    ..renameSync(reference.path);
}

/// Operational cleanup policy; legacy callers keep their existing escalation.
enum EgoWorkerTerminationMode { legacyEscalation, termOnly }

/// A tracked worker or its cleanup remains unconfirmed; retain owned resources.
/// Pending exitCode is liveness evidence, not an independent OS-process probe.
final class EgoWorkerCleanupIncomplete implements Exception {
  const EgoWorkerCleanupIncomplete({
    required this.pid,
    required this.actualExitCode,
    required this.termRequested,
    required this.termSignalAccepted,
    required this.receiptPath,
    this.diagnosticWriteError,
  });

  final int pid;
  final int? actualExitCode;
  final bool termRequested;
  final bool? termSignalAccepted;
  final String receiptPath;
  final String? diagnosticWriteError;
  bool get workerExitObserved => actualExitCode != null;

  @override
  String toString() =>
      'EGO_WORKER_CLEANUP_INCOMPLETE '
      'pid=$pid exitObserved=$workerExitObserved '
      'actualExitCode=$actualExitCode '
      'termRequested=$termRequested termSignalAccepted=$termSignalAccepted '
      'diagnosticWriteError=$diagnosticWriteError';
}

/// Gives an owned worker a cancellation and cleanup window before termination.
/// No browser calls are made by this process supervisor.
Future<({int exitCode, bool cancelled, bool hardKilled})>
superviseEgoCaptureWorker({
  required Process process,
  required MatrixEntry entry,
  required File geometry,
  required File clips,
  required File cancel,
  required File cleanup,
  required File receipt,
  required DateTime softDeadline,
  Duration cleanupGrace = _kEgoCleanupGrace,
  EgoWorkerTerminationMode terminationMode =
      EgoWorkerTerminationMode.legacyEscalation,
  Duration termExitGrace = _kEgoKillGrace,
  Map<String, Object?> Function(Map<String, Object?> state)? geometryResponse,
}) async {
  final termOnly = terminationMode == EgoWorkerTerminationMode.termOnly;
  if (geometryResponse != null && !termOnly) {
    throw ArgumentError(
      'A separate geometry response requires TERM-only mode.',
    );
  }
  return await _superviseOwnedEgoWorkerLifecycle(
    process: process,
    channel: _GeometryWorkerChannel(entry, geometry, clips, geometryResponse),
    cancel: cancel,
    cleanup: cleanup,
    receipt: receipt,
    softDeadline: softDeadline,
    cleanupGrace: cleanupGrace,
    terminationMode: terminationMode,
    termExitGrace: termExitGrace,
  );
}

/// Separate typed semantic namespace; never enters the geometry/clip parser.
Future<({int exitCode, bool cancelled, bool hardKilled})>
superviseEgoFrameContextWorker({
  required Process process,
  required String key,
  required File semanticRequest,
  required File semanticResponse,
  required void Function(EgoFrameContextDecoderMessage) decoderEntryPoint,
  required Map<String, Object?> decoderInput,
  required EgoFrameContextSemanticResult semanticResult,
  required File cancel,
  required File cleanup,
  required File receipt,
  required DateTime softDeadline,
  Duration cleanupGrace = _kEgoCleanupGrace,
  Duration termExitGrace = _kEgoKillGrace,
}) async {
  final channel = _SemanticWorkerChannel(
    key,
    semanticRequest,
    semanticResponse,
    decoderEntryPoint,
    decoderInput,
    semanticResult,
  );
  final outcome = await _superviseOwnedEgoWorkerLifecycle(
    process: process,
    channel: channel,
    cancel: cancel,
    cleanup: cleanup,
    receipt: receipt,
    softDeadline: softDeadline,
    cleanupGrace: cleanupGrace,
    terminationMode: EgoWorkerTerminationMode.termOnly,
    termExitGrace: termExitGrace,
  );
  if (channel.error != null) {
    throw StateError('Companion semantic exchange failed: ${channel.error}');
  }
  return outcome;
}

/// Ordinary selected reads share only the existing owned worker lifecycle.
/// The decoder has its own closed ordinary semantic namespace.
Future<({int exitCode, bool cancelled, bool hardKilled})>
superviseEgoVariantRowSurfaceWorker({
  required Process process,
  required String key,
  required File semanticRequest,
  required File semanticResponse,
  required void Function(EgoSemanticDecoderMessage) decoderEntryPoint,
  required Map<String, Object?> decoderInput,
  required EgoVariantRowSurfaceSemanticResult semanticResult,
  required File cancel,
  required File cleanup,
  required File receipt,
  required DateTime softDeadline,
  Duration cleanupGrace = _kEgoCleanupGrace,
  Duration termExitGrace = _kEgoKillGrace,
}) async {
  final channel = _SemanticWorkerChannel(
    key,
    semanticRequest,
    semanticResponse,
    decoderEntryPoint,
    decoderInput,
    semanticResult,
  );
  final outcome = await _superviseOwnedEgoWorkerLifecycle(
    process: process,
    channel: channel,
    cancel: cancel,
    cleanup: cleanup,
    receipt: receipt,
    softDeadline: softDeadline,
    cleanupGrace: cleanupGrace,
    terminationMode: EgoWorkerTerminationMode.termOnly,
    termExitGrace: termExitGrace,
  );
  if (channel.error != null) {
    throw StateError('Ordinary semantic exchange failed: ${channel.error}');
  }
  return outcome;
}

abstract interface class _WorkerChannel {
  Object? get error;
  String? poll();
  Future<void>? close(Duration timeout);
  Map<String, Object?>? get shutdownFacts;
}

final class _GeometryWorkerChannel implements _WorkerChannel {
  _GeometryWorkerChannel(
    this.entry,
    this.geometry,
    this.clips,
    this.geometryResponse,
  );
  final MatrixEntry entry;
  final File geometry;
  final File clips;
  final Map<String, Object?> Function(Map<String, Object?>)? geometryResponse;
  bool _answered = false;
  @override
  Object? error;

  @override
  String? poll() {
    if (!_answered && geometry.existsSync()) {
      _answered = true;
      try {
        final state = (jsonDecode(geometry.readAsStringSync()) as Map)
            .cast<String, Object?>();
        final response = geometryResponse == null
            ? egoCaptureClips(
                entry: entry,
                boxes: (state['boxes']! as Map).cast<String, Object?>(),
              )
            : geometryResponse!(state);
        File('${clips.path}.tmp')
          ..writeAsStringSync(jsonEncode(response))
          ..renameSync(clips.path);
      } on Object catch (cause) {
        error = cause;
        try {
          File('${clips.path}.tmp')
            ..writeAsStringSync(jsonEncode({'error': '$cause'}))
            ..renameSync(clips.path);
        } on Object catch (writeError) {
          error = writeError;
          return 'clip response could not be written';
        }
      }
    }
    return null;
  }

  @override
  Future<void>? close(Duration timeout) => null;
  @override
  Map<String, Object?>? get shutdownFacts => null;
}

/// Only sendable data and a real owned isolate entrypoint cross this boundary.
typedef EgoSemanticDecoderMessage = ({
  SendPort reply,
  Map<String, Object?> input,
});

/// Legacy decoder message shape, unchanged through the neutral channel.
typedef EgoFrameContextDecoderMessage = EgoSemanticDecoderMessage;

/// Isolated decoded evidence retained independently of publication status.
class EgoSemanticResult {
  Object? _record;
  bool _started = false;
  Object? get decodedRecord => _record;
  bool get decoderStarted => _started;
}

/// Keeps the old public result constructor and runtime type unchanged.
final class EgoFrameContextSemanticResult extends EgoSemanticResult {}

/// Distinct ordinary semantic result; no frame or geometry is inferred.
final class EgoVariantRowSurfaceSemanticResult extends EgoSemanticResult {}

final class _SemanticWorkerChannel implements _WorkerChannel {
  _SemanticWorkerChannel(
    this.key,
    this.request,
    this.response,
    this.decoder,
    this.input,
    this.result,
  );
  final String key;
  final File request;
  final File response;
  final void Function(EgoFrameContextDecoderMessage) decoder;
  final Map<String, Object?> input;
  final EgoSemanticResult result;
  bool _started = false;
  bool _closed = false;
  bool _cancelReported = false;
  bool _publicationComplete = false;
  bool _publicationSettled = true;
  bool _spawnFailed = false;
  bool _exitNotified = false;
  bool _portsClosed = false;
  ReceivePort? _reply;
  ReceivePort? _errors;
  ReceivePort? _exits;
  Isolate? _isolate;
  Future<void>? _spawn;
  Future<void>? _publication;
  final _exitObserved = Completer<void>();
  Object? _publicationError;
  @override
  Object? error;

  @override
  String? poll() {
    if (!_started && request.existsSync()) {
      _started = true;
      _reply = ReceivePort();
      _errors = ReceivePort();
      _exits = ReceivePort();
      _reply!.listen((message) {
        if (_closed) return;
        if (message is Map &&
            message.length == 1 &&
            message['event'] == 'started') {
          result._started = true;
          return;
        }
        if (message is! Map ||
            message.length != 3 ||
            !const {
              'decodedRecord',
              'response',
              'error',
            }.containsAll(message.keys) ||
            message['response'] is! TransferableTypedData ||
            !(message['error'] == null || message['error'] is String)) {
          error = StateError('Invalid owned semantic decoder result.');
          return;
        }
        if (_publication != null) {
          error = StateError('A second semantic decoder result is forbidden.');
          return;
        }
        // Already validated typed record is retained without re-running a
        // decoder or arbitrary callback on the process-supervisor isolate.
        result._record = message['decodedRecord'];
        if (message['error'] != null) {
          error = StateError(message['error']! as String);
        }
        final bytes = (message['response']! as TransferableTypedData)
            .materialize()
            .asUint8List();
        _publicationSettled = false;
        _publication = _publish(bytes).then(
          (_) {
            _publicationSettled = true;
          },
          onError: (Object failure, StackTrace stack) {
            _publicationError = failure;
            error = failure;
            _publicationSettled = true;
          },
        );
      });
      _errors!.listen((message) {
        if (_closed) return;
        error = StateError('Owned semantic decoder isolate failed: $message');
      });
      _exits!.listen((_) {
        _exitNotified = true;
        if (!_exitObserved.isCompleted) _exitObserved.complete();
      });
      try {
        _spawn =
            Isolate.spawn<EgoFrameContextDecoderMessage>(
              decoder,
              (
                reply: _reply!.sendPort,
                input: {
                  ...input,
                  'key': key,
                  'semanticRequestPath': request.path,
                },
              ),
              onError: _errors!.sendPort,
              onExit: _exits!.sendPort,
            ).then<void>(
              (isolate) {
                _isolate = isolate;
                if (_closed) isolate.kill(priority: Isolate.immediate);
              },
              onError: (Object failure, StackTrace stack) {
                error = failure;
                _spawnFailed = true;
                if (!_exitObserved.isCompleted) _exitObserved.complete();
              },
            );
      } on Object catch (failure) {
        error = failure;
        _spawnFailed = true;
        if (!_exitObserved.isCompleted) _exitObserved.complete();
      }
    }
    // No semantic work is awaited here. Deadline/cancel/exit polling continues.
    if (!_cancelReported &&
        error != null &&
        (_publication == null || _publicationError != null)) {
      _cancelReported = true;
      return 'companion semantic decoder or publication failed';
    }
    return null;
  }

  Future<void> _publish(Uint8List bytes) async {
    if (_closed) return;
    final marker = File('${response.path}.committed');
    if (FileSystemEntity.typeSync(response.path, followLinks: false) !=
            FileSystemEntityType.notFound ||
        FileSystemEntity.typeSync(marker.path, followLinks: false) !=
            FileSystemEntityType.notFound) {
      throw StateError('Companion semantic response must be fresh.');
    }
    if (_closed) return;
    await response.create(exclusive: true);
    final file = await response.open(mode: FileMode.writeOnly);
    try {
      if (_closed) return;
      await file.writeFrom(bytes);
      await file.flush();
    } finally {
      await file.close();
    }
    if (_closed) {
      return; // Never commit a late response after cancellation/exit.
    }
    // Tiny exclusive commit has no Dart async gap after the final closed check.
    // A cancelled channel cannot later publish a successful response marker.
    marker
      ..createSync(exclusive: true)
      ..writeAsStringSync('complete', flush: true);
    _publicationComplete = true;
  }

  @override
  Future<void>? close(Duration timeout) {
    _closed = true;
    if (!_started) return null;
    // Kill only this channel's known decoder. A later successful spawn also
    // observes _closed and terminates that same owned isolate immediately.
    _isolate?.kill(priority: Isolate.immediate);
    final shutdown = () async {
      await _spawn;
      if (!_exitObserved.isCompleted) {
        _isolate?.kill(priority: Isolate.immediate);
      }
      await _exitObserved.future;
      await _publication;
    }();
    return () async {
      try {
        await shutdown.timeout(timeout);
      } finally {
        // The timeout cannot cancel shutdown; close ports HERE even when its
        // spawn/exit/publication acknowledgments never arrive. No late data is
        // accepted, and missing acknowledgments remain explicit failures.
        _reply?.close();
        _errors?.close();
        _exits?.close();
        _portsClosed = true;
      }
    }();
  }

  @override
  Map<String, Object?>? get shutdownFacts => {
    'decoderStarted': result.decoderStarted,
    'decoderCreated': _isolate != null,
    'decoderSpawnFailed': _spawnFailed,
    'decoderExitObserved': _exitNotified,
    'portsClosed': !_started || _portsClosed,
    'shutdownComplete':
        (!_started || _spawnFailed || _exitNotified) &&
        _publicationSettled &&
        (!_started || _portsClosed),
    'publicationCompleted': _publicationComplete,
    'publicationSettled': _publicationSettled,
    'publicationError': _publicationError?.toString(),
  };
}

Future<({int exitCode, bool cancelled, bool hardKilled})>
_superviseOwnedEgoWorkerLifecycle({
  required Process process,
  required _WorkerChannel channel,
  required File cancel,
  required File cleanup,
  required File receipt,
  required DateTime softDeadline,
  required Duration cleanupGrace,
  required EgoWorkerTerminationMode terminationMode,
  required Duration termExitGrace,
}) async {
  final termOnly = terminationMode == EgoWorkerTerminationMode.termOnly;
  if (termOnly && termExitGrace <= Duration.zero) {
    throw ArgumentError.value(
      termExitGrace,
      'termExitGrace',
      'Must be positive',
    );
  }
  var termRequested = false;
  bool? termSignalAccepted;
  String? terminationDiagnosticError;
  int? observedExitCode;
  var ended = false;
  var cancelled = false;
  var hardKilled = false;
  Object? cancelWriteError;
  DateTime? cancelAt;
  void requestCancel(String reason) {
    cancelled = true;
    cancelAt = DateTime.now();
    try {
      File('${cancel.path}.tmp')
        ..writeAsStringSync(jsonEncode({'reason': reason}))
        ..renameSync(cancel.path);
    } on Object catch (error) {
      cancelWriteError = error;
    }
  }

  final exited = process.exitCode.then((code) {
    ended = true;
    observedExitCode = code;
    return code;
  });
  while (!ended) {
    final channelCancel = channel.poll();
    if (channelCancel != null) requestCancel(channelCancel);
    if (!cancelled && DateTime.now().isAfter(softDeadline)) {
      requestCancel('parent soft deadline');
    }
    if (cancelled && DateTime.now().isAfter(cancelAt!.add(cleanupGrace))) {
      if (termOnly) {
        termRequested = true;
        try {
          File('${receipt.path}.termination-request.json').writeAsStringSync(
            jsonEncode({
              'PID': process.pid,
              'phase': 'cleanup grace expired; owned worker SIGTERM requested',
              'signal': 'SIGTERM',
              'overallCleanupComplete': false,
              'unconfirmedRestoration': ['fetch', 'offline', 'metrics'],
              'parentBrowserCalls': 0,
            }),
          );
        } on Object catch (error) {
          terminationDiagnosticError = '$error';
        }
        try {
          termSignalAccepted = process.kill();
        } on Object catch (error) {
          termSignalAccepted = false;
          terminationDiagnosticError = '$error';
        }
      } else {
        hardKilled = true;
        File('${receipt.path}.termination-request.json').writeAsStringSync(
          jsonEncode({
            'PID': process.pid,
            'phase': 'cleanup grace expired',
            'overallCleanupComplete': false,
            'unconfirmedRestoration': ['fetch', 'offline', 'metrics'],
            'parentBrowserCalls': 0,
          }),
        );
        process.kill();
      }
      break;
    }
    await Future<void>.delayed(_kClipBridgePollInterval);
  }
  Object? channelShutdownError;
  final closing = channel.close(termExitGrace);
  if (closing != null) {
    try {
      await closing;
    } on Object catch (error) {
      channelShutdownError = error;
    }
  }
  int? exitCode;
  if (termOnly) {
    try {
      exitCode = await exited.timeout(termExitGrace);
    } on TimeoutException {
      exitCode = observedExitCode;
    }
  } else {
    exitCode = await exited.timeout(
      _kEgoKillGrace,
      onTimeout: () async {
        hardKilled = true;
        File('${receipt.path}.termination-escalated.json').writeAsStringSync(
          jsonEncode({
            'PID': process.pid,
            'phase': 'owned worker SIGKILL requested',
            'overallCleanupComplete': false,
            'unconfirmedRestoration': ['fetch', 'offline', 'metrics'],
            'parentBrowserCalls': 0,
          }),
        );
        process.kill(ProcessSignal.sigkill);
        return await exited.timeout(_kEgoKillGrace);
      },
    );
  }
  Object? workerCleanup;
  try {
    if (cleanup.existsSync()) {
      workerCleanup = jsonDecode(cleanup.readAsStringSync());
    }
  } on Object catch (error) {
    workerCleanup = {'complete': false, 'readError': '$error'};
  }
  // A missing entry is unconfirmed, not proof that the worker never ran.
  // This trace is diagnostic only and never supplies cleanup/success authority.
  var workerEntryConfirmed = false;
  var journalReadFailed = false;
  Map<String, Object?>? lastDurableWorkerState;
  try {
    final journal = File(
      '${cleanup.parent.path}/instructions.json.trace.jsonl',
    );
    if (journal.existsSync()) {
      for (final line in journal.readAsLinesSync()) {
        final row = (jsonDecode(line) as Map).cast<String, Object?>();
        const keys = {'sequence', 'operation', 'phase', 'errorCode'};
        const operations = {
          'worker',
          'instructions',
          'other',
          'taskSpace',
          'Page.events',
          'Runtime.evaluate',
          'Runtime.releaseObject',
          'DOM.getBoxModel',
          'Page.captureScreenshot',
          'Page.navigate',
          'Page.snapshot',
          'Emulation.setDeviceMetricsOverride',
          'Emulation.clearDeviceMetricsOverride',
          'Emulation.setVisibleSize',
          'Fetch.enable',
          'Fetch.disable',
          'Fetch.fulfillRequest',
          'Network.emulateNetworkConditions',
          'geometry',
          'clips',
          'result',
          'context-read',
          'context-source-read',
          'cleanup',
        };
        const phases = {
          'entry',
          'begin',
          'end',
          'error',
          'cleanup-begin',
          'cleanup-end',
          'cleanup-error',
        };
        const codes = {
          null,
          'OTHER',
          'CAPTURE_CANCELLED',
          'EGO_CDP_REQUEST_TIMEOUT',
          'EGO_PAGE_NOT_AGENT_OWNED',
          'EGO_SPACE_NOT_AGENT_OWNED',
          'EGO_TASK_SPACE_NOT_FOUND',
          'EGO_USER_TAKEOVER',
          'EACCES',
          'EPERM',
          'ENOENT',
          'EIO',
          'ENOSPC',
          'EROFS',
          'EISDIR',
          'EMFILE',
          'EINVAL',
        };
        if (row.length != 4 ||
            !row.keys.toSet().containsAll(keys) ||
            row['sequence'] is! int ||
            (row['sequence']! as int) <=
                (lastDurableWorkerState?['sequence'] as int? ?? 0) ||
            !operations.contains(row['operation']) ||
            !phases.contains(row['phase']) ||
            !codes.contains(row['errorCode'])) {
          throw const FormatException('Invalid diagnostic journal record');
        }
        lastDurableWorkerState = row;
        if (row['operation'] == 'worker' && row['phase'] == 'entry') {
          workerEntryConfirmed = true;
        }
      }
    }
  } on Object {
    journalReadFailed = true;
  }
  final overallCleanupComplete =
      !hardKilled &&
      !termRequested &&
      channelShutdownError == null &&
      exitCode != null &&
      workerCleanup is Map &&
      workerCleanup['complete'] == true;
  String? receiptWriteError;
  try {
    receipt.writeAsStringSync(
      jsonEncode({
        'PID': process.pid,
        'actualExitCode': exitCode,
        'cooperativeCancelRequested': cancelled,
        'cleanupGraceMilliseconds': cleanupGrace.inMilliseconds,
        'hardKilled': hardKilled,
        'bridgeError': channel.error?.toString(),
        if (channel.shutdownFacts != null) ...{
          'semanticDecoderShutdown': channel.shutdownFacts,
          'semanticShutdownError': channelShutdownError?.toString(),
        },
        'cancelWriteError': cancelWriteError?.toString(),
        'workerCleanup': workerCleanup,
        'overallCleanupComplete': overallCleanupComplete,
        'unconfirmedRestoration':
            (termOnly
                ? !overallCleanupComplete
                : hardKilled || workerCleanup == null)
            ? ['fetch', 'offline', 'metrics']
            : null,
        'parentBrowserCalls': 0,
        'workerEntryConfirmed': workerEntryConfirmed,
        'lastDurableWorkerState': lastDurableWorkerState,
        'journalReadFailed': journalReadFailed,
        if (termOnly) ...{
          'terminationMode': 'TERM_ONLY',
          'workerExitObserved': exitCode != null,
          'termRequested': termRequested,
          'termSignalAccepted': termSignalAccepted,
          'cleanupIncomplete': !overallCleanupComplete,
          'preserveOwnedResources': !overallCleanupComplete,
          'livenessEvidence': exitCode == null
              ? 'tracked Process.exitCode remains pending after TERM grace'
              : 'tracked Process.exitCode observed',
          'terminationDiagnosticError': terminationDiagnosticError,
        },
      }),
    );
  } on Object catch (error) {
    if (!termOnly) {
      rethrow;
    }
    receiptWriteError = '$error';
  }
  if (termOnly && (!overallCleanupComplete || receiptWriteError != null)) {
    throw EgoWorkerCleanupIncomplete(
      pid: process.pid,
      actualExitCode: exitCode,
      termRequested: termRequested,
      termSignalAccepted: termSignalAccepted,
      receiptPath: receipt.path,
      diagnosticWriteError:
          receiptWriteError ??
          terminationDiagnosticError ??
          channelShutdownError?.toString(),
    );
  }
  if (exitCode == null) {
    throw StateError('Tracked worker exit was not observed.');
  }

  return (exitCode: exitCode, cancelled: cancelled, hardKilled: hardKilled);
}

/// Screenshot boxes use the same box-less-wrapper walk as the raw probe.
String get egoCaptureBoxScript =>
    '''
(sel) => {
  $kBoxRootJs
  return boxRoot(document.querySelector(sel));
}
''';

/// Converts genuine DOM.getBoxModel border quads with the pinned Dart geometry.
Map<String, Object?> egoCaptureBoxes(Map<String, Object?> raw) => {
  for (final role in raw.entries)
    role.key: role.value == null
        ? null
        : _egoCaptureBox((role.value! as Map).cast<String, Object?>()),
};

Map<String, Object?> _egoCaptureBox(Map<String, Object?> raw) {
  final box = captureBorderQuadBounds((raw['borderQuad']! as List).cast<num>());
  return {
    'left': box.left,
    'top': box.top,
    'width': box.width,
    'height': box.height,
    'scrollX': raw['scrollX'],
    'scrollY': raw['scrollY'],
  };
}

/// Final CDP clips are computed in Dart, preserving the pinned rounding rules.
Map<String, Object?> egoCaptureClips({
  required MatrixEntry entry,
  required Map<String, Object?> boxes,
}) {
  final measured = egoCaptureBoxes(boxes);
  Map<String, Object?> box(String role) {
    final value = measured[role];
    if (value is! Map) {
      throw StateError('DegenerateCapture: ${entry.key}/$role has no box');
    }
    final result = value.cast<String, Object?>();
    if ((result['width']! as num) <= 0 || (result['height']! as num) <= 0) {
      throw StateError('DegenerateCapture: ${entry.key}/$role has no size');
    }
    return result;
  }

  final root = box('root');
  final stage = entry.probes.where((probe) => probe.role == 'stage');
  final targets = stage.isEmpty
      ? {'root': root}
      : {for (final probe in stage) probe.role: box(probe.role)};
  return {
    for (final target in targets.entries)
      target.key: captureCdpClip(
        Rectangle<num>(
          (target.value['left']! as num) + (target.value['scrollX']! as num),
          (target.value['top']! as num) + (target.value['scrollY']! as num),
          target.value['width']! as num,
          target.value['height']! as num,
        ),
      ),
  };
}

/// Captures through an existing owned Ego page without a Page shim.
Future<WebCaptureResult> captureEgoEntry({
  required MatrixEntry entry,
  required int space,
  required String page,
  required Directory workDir,
  required ThemeConfig themeConfig,
  required String vendoredTailwindScript,
  required String fontFaceCss,
  required String iconifyHeadHtml,
  bool additiveBoxObservations = false,
  DocsSurfaceCaptureRequest? docsSurfaceRequest,
  bool docsContextAudit = false,
  String? docsSurfaceManifestSha256,
  File? sourceManifest,
  int timeoutMs = 30000,
  int availableWidthPx = kCaptureAvailableWidthPx,
}) async {
  if (docsContextAudit && docsSurfaceRequest == null) {
    throw const FormatException('Context audit requires an original request.');
  }
  if (workDir.existsSync() && workDir.listSync().isNotEmpty) {
    throw StateError('Ego work directory must be empty: ${workDir.path}');
  }
  workDir.createSync(recursive: true);
  final client = requiresClientCapture(entry);
  docsSurfaceRequest?.requireEntry(entry);
  final docsScene =
      docsSurfaceRequest != null && entry.variant.startsWith(docsScenePrefix)
      ? resolveDocsScene(entry.component, entry.variant)
      : null;
  final surfaceContract = docsScene == null
      ? null
      : DocsCaptureSurface(docsScene, sourceComponent: entry.component);
  final readDocsSurface =
      docsSurfaceRequest != null && surfaceContract?.supportsPlayground == true;
  final readDocsContext =
      docsContextAudit && surfaceContract?.supportsButtonPlayground == true;
  final currentClientBoxSource = clientBoxSourceDescriptor(
    entry,
    additiveBoxObservations: additiveBoxObservations || readDocsSurface,
  );
  final playgroundHtml =
      additiveBoxObservations &&
          currentClientBoxSource?['kind'] == kClientDocsPlaygroundSourceKind &&
          entry.probes.single.fields.contains(PropertyField.paddingPx)
      ? File('${workDir.path}/current-client-playground.html')
      : null;
  var requiredCurrentSsrKind = additiveBoxObservations
      ? requiredDocsSizeSsrKind(entry) ??
            requiredStepperHorizontalSsrKind(entry) ??
            requiredPublicWrapperSsrKind(entry) ??
            requiredCardAccordionFrameSsrKind(entry) ??
            requiredScopeAllocationSsrKind(entry) ??
            requiredShowcaseAllocationSsrKind(entry) ??
            requiredBreakpointShowcaseSsrKind(entry) ??
            requiredBottomActionBarSsrKind(entry) ??
            requiredTextShowcaseSsrKind(entry) ??
            requiredFramedCollectionSsrKind(entry)
      : null;
  Map<String, Object?>? currentSsrSource;
  Map<String, String>? documentationSceneRoute;
  Map<String, String>? surfaceAuthority;
  if (readDocsSurface) {
    if (!client ||
        sourceManifest == null ||
        docsSurfaceManifestSha256 == null ||
        sha256.convert(sourceManifest.readAsBytesSync()).toString() !=
            docsSurfaceManifestSha256) {
      throw const FormatException(
        'Docs surface requires the actual original manifest.',
      );
    }
    surfaceAuthority = readPlaygroundValueAuthority(
      sourceRoot: findRepoRoot(),
      manifestFile: sourceManifest,
      entryKey: entry.key,
      component: entry.component,
      reference: entry.variant,
    );
    docsSurfaceRequest.requireScene(
      scene: docsScene!,
      authority: surfaceAuthority,
      manifestSha256: docsSurfaceManifestSha256,
    );
  }
  final file = await prepareWebCaptureHarness(
    entry: entry,
    themeConfig: themeConfig,
    vendoredTailwindScript: vendoredTailwindScript,
    fontFaceCss: fontFaceCss,
    iconifyHeadHtml: iconifyHeadHtml,
    harnessDir: workDir,
    availableWidthPx: availableWidthPx,
    onCurrentBoxSource: additiveBoxObservations && !client
        ? (witness) => currentSsrSource = witness
        : null,
    onDocumentationSceneRoute: additiveBoxObservations && !client
        ? (route, kind) {
            documentationSceneRoute = route;
            requiredCurrentSsrKind = kind;
          }
        : null,
  );
  if (readDocsSurface) {
    final html = file.readAsStringSync();
    final contextScript = readDocsContext
        ? docsContextRequestHeadScript(docsSurfaceRequest.sha256)
        : '';
    if (html.split('</head>').length != 2) {
      throw StateError('Normal capture head required.');
    }
    file.writeAsStringSync(
      html.replaceFirst(
        '</head>',
        '${docsSurfaceRequestHeadScript({
          'schemaVersion': 1,
          'request': docsSurfaceRequest.toJson(),
          'manifestSha256': docsSurfaceManifestSha256,
          'authority': surfaceAuthority,
        })}$contextScript</head>',
      ),
    );
  }
  final runtimePayload = client
      ? <String, Object?>{
          'key': entry.key,
          'component': entry.component,
          'variant': entry.variant,
          'currentClientBoxSource': ?currentClientBoxSource,
          'width': availableWidthPx,
          if (entry.variant.startsWith(docsScenePrefix))
            'scene': resolveDocsScene(
              entry.component,
              entry.variant,
            ).toJson(),
        }
      : null;
  final url = file.absolute.uri.replace(
    fragment: runtimePayload == null ? null : jsonEncode(runtimePayload),
  );
  Map<String, Object?>? runtimeOperationReceipt;
  if ((additiveBoxObservations || readDocsSurface) &&
      entry.probes.any(
        (probe) =>
            probe.boxObservationSource?.nativeAdapterId ==
            'docs-playground-stage-frame-v1',
      )) {
    try {
      if (runtimePayload == null || sourceManifest == null) {
        throw const FormatException(
          'Actual runtime manifest/input unavailable',
        );
      }
      runtimeOperationReceipt = preparePlaygroundNavigationReceipt(
        sourceRoot: findRepoRoot(),
        manifestFile: sourceManifest,
        navigationURL: url,
        actualRuntimePayload: runtimePayload,
      );
    } on Object catch (error) {
      runtimeOperationReceipt = {'error': '$error'};
    }
  }
  final geometry = File('${workDir.path}/geometry.json');
  final clips = File('${workDir.path}/clips.json');
  final resultFile = File('${workDir.path}/result.json');
  final cancel = File('${workDir.path}/cancel.json');
  final cleanup = File('${workDir.path}/cleanup.json');
  final softDeadline = DateTime.now().add(
    Duration(milliseconds: timeoutMs * 3),
  );
  final input = File('${workDir.path}/instructions.json')
    ..writeAsStringSync(
      jsonEncode({
        'space': space,
        'page': page,
        'url': '$url',
        'width': availableWidthPx,
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': softDeadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': _kEgoRestoreCallTimeout.inMilliseconds,
        'cancelPath': cancel.absolute.path,
        'imagePatterns': kCaptureImageRequestPatterns,
        'networkImageBase64': base64Encode(loadParityNetworkImageBytes()),
        'probes': entry.probes.map((probe) => probe.toJson()).toList(),
        if (additiveBoxObservations) 'additiveBoxObservations': true,
        'currentClientBoxSource': ?currentClientBoxSource,
        if (readDocsSurface) 'docsSurfaceRequest': docsSurfaceRequest.toJson(),
        if (readDocsContext) ...{
          'docsContextAuditRequest': {
            'schemaVersion': 1,
            'requestValueSha256': docsSurfaceRequest!.sha256,
          },
          'docsContextReadPath': '${workDir.path}/$kDocsContextReadFilename',
          'docsContextSourceReadPath':
              '${workDir.path}/$kDocsContextSourceReadFilename',
          'docsContextTransportModuleUri': File(
            '${findRepoRoot().path}/tool/parity/src/web/docs_context_transport.mjs',
          ).absolute.uri.toString(),
        },
        'currentClientHtmlArchivePath': ?playgroundHtml?.absolute.path,
        'runtimeOperationReceipt': ?runtimeOperationReceipt,
        'requiredCurrentSsrKind': ?requiredCurrentSsrKind,
        if (documentationSceneRoute != null) ...{
          'documentationSceneTag': documentationSceneRoute!['sceneTag'],
          'documentationSceneRoute': documentationSceneRoute,
        },
        if (currentSsrSource != null)
          'currentSsrSource': {
            ...currentSsrSource!,
            'harnessURL': '$url',
          },
        'runtimeReady': client
            ? runtimeCaptureReadyPredicate(entry, availableWidthPx)
            : null,
        'fixedTime': kFixedTimeCaptureComponents.contains(entry.component),
        'scripts': {
          'iconify': kCaptureIconifyReadyScript,
          'fonts': kCaptureFontsReadyScript,
          'images': kCaptureImageDecodeScript,
          'initialAnimation': kCaptureInitialAnimationScript,
          'twoFrames': kCaptureTwoFramesScript,
          'context': kCaptureContextScript,
          'probe': computedStyleProbeScript,
          if (readDocsSurface)
            'docsSurfaceAndLegacy': docsSurfaceAndLegacyObservationScript(
              computedStyleProbeScript,
            ),
          if (readDocsContext)
            'contextAuditAndLegacy': docsContextAuditObservationScript(
              additiveBoxObservations
                  ? computedStyleAndBoxObservationScript
                  : docsSurfaceAndLegacyObservationScript(
                      computedStyleProbeScript,
                    ),
            ),
          if (additiveBoxObservations)
            'probeAndBox': computedStyleAndBoxObservationScript,
          'box': egoCaptureBoxScript,
        },
        'geometryPath': geometry.absolute.path,
        'clipsPath': clips.absolute.path,
        'resultPath': resultFile.absolute.path,
        'cleanupPath': cleanup.absolute.path,
        'pngDirectory': workDir.absolute.path,
      }),
    );
  final worker = File('tool/parity/src/web/ego_capture_transport.mjs')
      .readAsStringSync()
      .replaceAll('__INSTRUCTIONS__', jsonEncode(input.absolute.path));
  final process = await Process.start('ego-browser', ['nodejs']);
  final out = process.stdout.transform(utf8.decoder).join();
  final err = process.stderr.transform(utf8.decoder).join();
  process.stdin.write(worker);
  await process.stdin.close();
  final outcome = await superviseEgoCaptureWorker(
    process: process,
    entry: entry,
    geometry: geometry,
    clips: clips,
    cancel: cancel,
    cleanup: cleanup,
    receipt: File('${workDir.path}/parent-control.json'),
    softDeadline: softDeadline,
  );
  final exitCode = outcome.exitCode;
  final stdout = await out;
  final stderr = await err;
  File('${workDir.path}/worker.stdout.log').writeAsStringSync(stdout);
  File('${workDir.path}/worker.stderr.log').writeAsStringSync(stderr);
  if (exitCode != 0 ||
      outcome.cancelled ||
      outcome.hardKilled ||
      !resultFile.existsSync()) {
    throw StateError('Ego capture ${entry.key} failed ($exitCode): $stderr');
  }
  final result = (jsonDecode(resultFile.readAsStringSync()) as Map)
      .cast<String, Object?>();
  if (playgroundHtml != null) {
    writeEgoPlaygroundHtmlReference(
      html: playgroundHtml,
      reference: File(
        '${workDir.path}/current-client-playground-html.ref.json',
      ),
      entryKey: entry.key,
      harnessURL: '$url',
    );
  }
  final pngs = (result['pngPaths']! as Map).cast<String, String>();
  final boxes = egoCaptureBoxes(
    (result['boxes']! as Map).cast<String, Object?>(),
  );
  final stages = entry.probes.where((probe) => probe.role == 'stage');
  var png = stages.isEmpty
      ? File(pngs['root']!).readAsBytesSync()
      : Uint8List(0);
  final stagePngs = <String, Uint8List>{};
  Map<String, Object?>? bodyBounds;
  for (final probe in stages) {
    final root = (boxes['root']! as Map).cast<String, num>();
    final stage = (boxes[probe.role]! as Map).cast<String, num>();
    final stagePng = File(pngs[probe.role]!).readAsBytesSync();
    final body = captureStageBodyColumn(
      key: entry.key,
      stagePng: stagePng,
      rootLeft: root['left']!.toDouble(),
      rootTop: root['top']!.toDouble(),
      rootWidth: root['width']!.toDouble(),
      rootHeight: root['height']!.toDouble(),
      stageLeft: stage['left']!.toDouble(),
      stageTop: stage['top']!.toDouble(),
      stageWidth: stage['width']!.toDouble(),
      stageHeight: stage['height']!.toDouble(),
    );
    png = body.pngBytes;
    bodyBounds = body.bounds;
    stagePngs[probe.role] = stagePng;
  }
  return WebCaptureResult(
    pngBytes: png,
    pngByRole: stagePngs,
    rawPropertyByRole: {
      for (final role in (result['byRole']! as Map).entries)
        role.key as String: role.value == null
            ? null
            : (role.value as Map).cast<String, Object?>(),
    },
    boxPaddingByRole: additiveBoxObservations
        ? {
            for (final role in (result['boxPaddingByRole']! as Map).entries)
              role.key as String: (role.value as Map).cast<String, Object?>(),
          }
        : const {},
    docsSurface: docsSurfaceRequest == null
        ? null
        : readDocsSurface
        ? DocsSurfaceCaptureRecord.fromJson(
            result['docsSurface'],
            request: docsSurfaceRequest,
          )
        : docsSurfaceRequest.unproved(
            platform: 'web',
            reason:
                surfaceContract?.unprovedReason ??
                'This original scene has no semantic-owner recipe.',
          ),
    chromeVersion: result['userAgent']! as String,
    renderPhase: client
        ? 'client-settled'
        : kFixedTimeCaptureComponents.contains(entry.component)
        ? 'initial-frame'
        : 'ssr',
    captureContext: {
      if (entry.variant.startsWith(docsScenePrefix))
        'docsScene': resolveDocsScene(entry.component, entry.variant).toJson(),
      ...(result['captureContext']! as Map).cast<String, Object?>(),
      'availableWidth': availableWidthPx,
      'bodyBounds': ?bodyBounds,
      'browserBackend': result['backend'],
      'browserEnvironment': result['environment'],
      'rasterBackend': result['rasterBackend'],
      'transportRequests': result['requests'],
    },
  );
}
