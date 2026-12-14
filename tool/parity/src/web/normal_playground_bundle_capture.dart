import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../model/box_observation_source_spec.dart';
import '../model/matrix_entry.dart';
import 'ego_capture_backend.dart';
import 'normal_playground_binding.dart';
import 'normal_playground_bundle.dart';
import 'web_capture_backend.dart'
    show
        kCaptureFontsReadyScript,
        kCaptureImageDecodeScript,
        kCaptureTwoFramesScript;

/// Consumes only the explicit completed normal build. There is no compiler,
/// reduced fixture, file:// fallback, image processing or replacement renderer.
Future<Map<String, Object?>> captureEgoNormalPlaygroundBundle({
  required CompletedNormalPlaygroundBundle bundle,
  required MatrixEntry entry,
  required Directory workDir,
  required int space,
  required String page,
  required File egoHelper,
  required String egoHelperSHA256,
  int timeoutMs = 30000,
}) async {
  bundle.requireCurrent();
  void requireHelper() {
    final first = Platform.environment['PATH']
        ?.split(Platform.isWindows ? ';' : ':')
        .first;
    if (FileSystemEntity.typeSync(egoHelper.path, followLinks: false) !=
            FileSystemEntityType.file ||
        p.basename(egoHelper.path) != 'ego-browser' ||
        first == null ||
        p.normalize(first) != p.dirname(egoHelper.absolute.path) ||
        sha256.convert(egoHelper.readAsBytesSync()).toString() !=
            egoHelperSHA256) {
      throw StateError('The explicitly pinned Ego helper must lead PATH.');
    }
  }

  requireHelper();
  if (space <= 0 ||
      page.isEmpty ||
      timeoutMs <= 0 ||
      entry.key != bundle.input['entryKey'] ||
      entry.probes.length != 1 ||
      entry.probes.single.role != 'root' ||
      entry.probes.single.boxObservationSource !=
          BoxObservationSourceSpec.docsPlayground ||
      FileSystemEntity.typeSync(workDir.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
    throw StateError(
      'An original normal Playground and fresh capture output are required.',
    );
  }
  workDir.createSync(recursive: true);
  final geometry = File(p.join(workDir.path, 'geometry.json'));
  final clips = File(p.join(workDir.path, 'clips.json'));
  final result = File(p.join(workDir.path, 'result.json'));
  final cancel = File(p.join(workDir.path, 'cancel.json'));
  final cleanup = File(p.join(workDir.path, 'cleanup.json'));
  final instructions = File(p.join(workDir.path, 'instructions.json'));
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final served = <String>[];
  final httpErrors = <String>[];
  final cleanupErrors = <String>[];
  final serving = () async {
    try {
      await for (final request in server) {
        try {
          final bytes = bundle.readAsset(request.uri.path);
          if (bytes == null) {
            request.response.statusCode = HttpStatus.notFound;
            httpErrors.add('unindexed ${request.uri.path}');
          } else {
            request.response.headers.contentType = _contentType(
              request.uri.path,
            );
            request.response.add(bytes);
            served.add(request.uri.path);
          }
          await request.response.close();
        } on Object catch (error) {
          httpErrors.add('$error');
          try {
            request.response.statusCode = HttpStatus.internalServerError;
            await request.response.close();
          } on Object catch (closeError) {
            httpErrors.add('response close: $closeError');
          }
        }
      }
    } on Object catch (error) {
      httpErrors.add('server: $error');
    }
  }();
  final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs * 3));
  final url = Uri(
    scheme: 'http',
    host: InternetAddress.loopbackIPv4.address,
    port: server.port,
    path: '/',
    queryParameters: {
      'theme': entry.theme.name,
      'style': entry.surfaceStyle.name,
      'palette': 'neutral',
    },
  );
  Map<String, Object?>? raw;
  Object? primary;
  StackTrace? primaryStack;
  try {
    instructions.writeAsStringSync(
      jsonEncode({
        'space': space,
        'page': page,
        'url': '$url',
        'entryKey': entry.key,
        'logicalUnitId': BoxObservationSourceSpec.docsPlayground.logicalUnitId,
        'sceneTag': 'Playground',
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': deadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': 2000,
        'cancelPath': cancel.absolute.path,
        'geometryPath': geometry.absolute.path,
        'clipsPath': clips.absolute.path,
        'pngPath': p.join(workDir.absolute.path, 'frame.png'),
        'resultPath': result.absolute.path,
        'cleanupPath': cleanup.absolute.path,
        'request': {
          'normalRoute': kNormalPlaygroundMountedRoute,
          'entryKey': entry.key,
          'sceneReference': entry.variant,
          'source': BoxObservationSourceSpec.docsPlayground.toJson(),
        },
        'binding': normalPlaygroundRasterBindingScript,
        'runtimeReady': normalPlaygroundReadyScript(
          entryKey: entry.key,
          sceneReference: entry.variant,
        ),
        'fonts': kCaptureFontsReadyScript,
        'images': kCaptureImageDecodeScript,
        'twoFrames': kCaptureTwoFramesScript,
      }),
      flush: true,
    );
    final sourceRoot = Directory(bundle.input['sourceRoot']! as String);
    final worker =
        File(
          p.join(
            sourceRoot.path,
            'tool/parity/src/web/ego_docs_logical_frame_raster_worker.mjs',
          ),
        ).readAsStringSync().replaceAll(
          '__INSTRUCTIONS__',
          jsonEncode(instructions.absolute.path),
        );
    requireHelper();
    final process = await Process.start(egoHelper.absolute.path, ['nodejs']);
    final stdout = _save(
      process.stdout,
      File(p.join(workDir.path, 'worker.stdout.log')),
    );
    final stderr = _save(
      process.stderr,
      File(p.join(workDir.path, 'worker.stderr.log')),
    );
    Object? stdinError;
    try {
      process.stdin.write(worker);
      await process.stdin.close();
    } on Object catch (error) {
      stdinError = error;
    }
    final outcome = await superviseEgoCaptureWorker(
      process: process,
      entry: entry,
      geometry: geometry,
      clips: clips,
      cancel: cancel,
      cleanup: cleanup,
      receipt: File(p.join(workDir.path, 'parent-control.json')),
      softDeadline: deadline,
      terminationMode: EgoWorkerTerminationMode.termOnly,
      geometryResponse: (actual) => egoCaptureClips(
        entry: entry,
        boxes: (actual['boxes']! as Map).cast(),
      ),
    );
    final logErrors = await Future.wait([stdout, stderr]);
    raw = result.existsSync()
        ? (jsonDecode(result.readAsStringSync()) as Map).cast<String, Object?>()
        : null;
    if (stdinError != null ||
        outcome.exitCode != 0 ||
        outcome.cancelled ||
        outcome.hardKilled ||
        logErrors.any((x) => x != null) ||
        raw?['captureComplete'] != true) {
      throw StateError(
        'Normal embedded Playground failed; stdin=$stdinError; '
        'worker=${raw?['failure']}; logs=$logErrors',
      );
    }
    final observed = raw!;
    final before = observed['before'];
    final route = before is Map ? before['normalRoute'] : null;
    final appearance = route is Map ? route['normalHostAppearance'] : null;
    if (observed['entryKey'] != entry.key ||
        observed['sceneTag'] != 'Playground' ||
        observed['logicalUnitId'] !=
            BoxObservationSourceSpec.docsPlayground.logicalUnitId ||
        observed['failure'] != null ||
        (observed['cleanupErrors']! as List).isNotEmpty ||
        _kUnproved.any((key) => observed[key] != false) ||
        observed['metricsOrCSSMutation'] != false ||
        route is! Map ||
        route['route'] != kNormalPlaygroundMountedRoute ||
        route['factoryCalls'] != 1 ||
        route['captureAvailableWidthPx'] !=
            bundle.input['captureAvailableWidthPx'] ||
        appearance is! Map ||
        appearance['theme'] != entry.theme.name ||
        appearance['surfaceStyle'] != entry.surfaceStyle.name ||
        appearance['palette'] != 'neutral' ||
        route['fullNormalCodeAndControlsRemainMounted'] != true) {
      throw StateError('The actual complete normal State route is required.');
    }
    bundle.requireCurrent();
    requireHelper();
  } on Object catch (error, stack) {
    primary = error;
    primaryStack = stack;
  } finally {
    var closed = false;
    try {
      await server.close(force: true);
      closed = true;
    } on Object catch (error) {
      cleanupErrors.add('server close: $error');
    }
    if (closed) {
      try {
        await serving;
      } on Object catch (error) {
        cleanupErrors.add('server stream: $error');
      }
    }
    try {
      File(p.join(workDir.path, 'bundle-server.json')).writeAsStringSync(
        jsonEncode({
          'servedOriginalPaths': served,
          'errors': httpErrors,
          'closed': closed,
          'cleanupErrors': cleanupErrors,
          'primaryError': primary?.toString(),
          'buildIndex': bundle.index.absolute.path,
          'route': kNormalPlaygroundMountedRoute,
        }),
        flush: true,
      );
    } on Object catch (error) {
      cleanupErrors.add('server diagnostic: $error');
    }
  }
  if (primary != null) Error.throwWithStackTrace(primary, primaryStack!);
  if (httpErrors.isNotEmpty || cleanupErrors.isNotEmpty) {
    throw StateError(
      'Original normal build assets/cleanup failed: '
      '$httpErrors; $cleanupErrors',
    );
  }
  return Map<String, Object?>.unmodifiable({
    ...raw!,
    'normalBuildIndex': bundle.index.absolute.path,
    'normalRoute': kNormalPlaygroundMountedRoute,
    'completedServingDirectory': bundle.directory.absolute.path,
  });
}

const _kUnproved = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];

Future<String?> _save(Stream<List<int>> stream, File file) async {
  IOSink? sink;
  try {
    sink = file.openWrite();
    await for (final bytes in stream) {
      sink.add(bytes);
      await sink.flush();
    }
    await sink.close();
    return null;
  } on Object catch (error) {
    try {
      await sink?.close();
    } on Object catch (closeError) {
      return '$error; close=$closeError';
    }
    return '$error';
  }
}

ContentType _contentType(String path) => switch (p.extension(path)) {
  '.html' || '' => ContentType.html,
  '.js' || '.mjs' => ContentType('application', 'javascript'),
  '.css' => ContentType('text', 'css'),
  '.json' => ContentType.json,
  '.wasm' => ContentType('application', 'wasm'),
  '.woff2' => ContentType('font', 'woff2'),
  '.woff' => ContentType('font', 'woff'),
  '.ttf' => ContentType('font', 'ttf'),
  '.otf' => ContentType('font', 'otf'),
  '.png' => ContentType('image', 'png'),
  '.svg' => ContentType('image', 'svg+xml'),
  _ => ContentType.binary,
};
