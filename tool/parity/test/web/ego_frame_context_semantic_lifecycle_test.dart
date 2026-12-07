// Real files and a real decoder isolate; the tracked Process is synthetic.
// No browser, real TERM-ignoring process or OS SIGKILL is launched.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';

import '../../src/web/ego_capture_backend.dart';

final class _Process implements Process {
  _Process({this.onSignal, this.signalAccepted = true});
  final void Function(ProcessSignal)? onSignal;
  final bool signalAccepted;
  final signals = <ProcessSignal>[];
  final _done = Completer<int>();
  void complete(int value) {
    if (!_done.isCompleted) _done.complete(value);
  }

  @override
  int get pid => 434343;
  @override
  Future<int> get exitCode => _done.future;
  @override
  Stream<List<int>> get stdout => const Stream.empty();
  @override
  Stream<List<int>> get stderr => const Stream.empty();
  @override
  IOSink get stdin => throw UnsupportedError('Not used by supervisor');
  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    signals.add(signal);
    onSignal?.call(signal);
    return signalAccepted;
  }
}

// Synthetic pair, qualifying channel/lifecycle only, not browser/DTO source.
void _decoder(EgoFrameContextDecoderMessage message) {
  message.reply.send({'event': 'started'});
  final input = message.input;
  if (input['mode'] == 'blocked') {
    while (true) {} // Genuine running isolate, stopped by its owned controller.
  }
  if (input['mode'] == 'missing-error') {
    Isolate.exit(message.reply, {
      'decodedRecord': 'must-not-be-retained',
      'response': TransferableTypedData.fromList([utf8.encode('{}')]),
      'unknown': null,
    });
  }
  try {
    final state =
        jsonDecode(
              File(input['semanticRequestPath']! as String).readAsStringSync(),
            )
            as Map;
    if (state['kind'] != 'docs-frame-context-decode-request-v1') {
      throw const FormatException('actual closed request rejection');
    }
    File(
      input['consumed']! as String,
    ).writeAsStringSync(state['literalSnapshot']! as String);
    if (input['mode'] == 'reject') {
      throw const FormatException('actual decoder rejection');
    }
    final value = {
      'schemaVersion': 1,
      'kind': 'docs-frame-context-decode-response-v1',
      'key': input['key'],
      'sourceRecord': {'synthetic': 1},
      'audit': {'synthetic': 2},
    };
    Isolate.exit(message.reply, {
      'decodedRecord': 'synthetic-record',
      'response': TransferableTypedData.fromList([
        utf8.encode(jsonEncode(value)),
      ]),
      'error': null,
    });
  } on Object catch (error) {
    final value = {
      'schemaVersion': 1,
      'kind': 'docs-frame-context-decode-response-error-v1',
      'key': input['key'],
      'error': '$error',
    };
    Isolate.exit(message.reply, {
      'decodedRecord': null,
      'response': TransferableTypedData.fromList([
        utf8.encode(jsonEncode(value)),
      ]),
      'error': '$error',
    });
  }
}

Directory _directory() {
  final directory = Directory.systemTemp.createTempSync(
    'coui-context-channel-',
  );
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

Future<({int exitCode, bool cancelled, bool hardKilled})> _run(
  Directory directory,
  _Process process, {
  String mode = 'accept',
  DateTime? deadline,
  EgoFrameContextSemanticResult? result,
  bool exitAfterResponse = true,
}) {
  var done = false;
  final future = superviseEgoFrameContextWorker(
    process: process,
    key: 'synthetic-key',
    semanticRequest: File('${directory.path}/semantic-request.json'),
    semanticResponse: File('${directory.path}/semantic-response.json'),
    decoderEntryPoint: _decoder,
    decoderInput: {'mode': mode, 'consumed': '${directory.path}/consumed.txt'},
    semanticResult: result ?? EgoFrameContextSemanticResult(),
    cancel: File('${directory.path}/cancel.json'),
    cleanup: File('${directory.path}/cleanup.json'),
    receipt: File('${directory.path}/parent-control.json'),
    softDeadline: deadline ?? DateTime.now().add(const Duration(seconds: 2)),
    cleanupGrace: Duration.zero,
    termExitGrace: const Duration(milliseconds: 200),
  );
  unawaited(
    future.then(
      (_) {
        done = true;
      },
      onError: (Object _, StackTrace _) {
        done = true;
      },
    ),
  );
  if (exitAfterResponse) {
    unawaited(() async {
      final marker = File('${directory.path}/semantic-response.json.committed');
      while (!done && !marker.existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      if (marker.existsSync()) process.complete(0);
    }());
  }
  return future;
}

void _request(
  Directory directory, {
  String kind = 'docs-frame-context-decode-request-v1',
}) => File('${directory.path}/semantic-request.json').writeAsStringSync(
  jsonEncode({
    'schemaVersion': 1,
    'kind': kind,
    'key': 'synthetic-key',
    'literalSnapshot': ' {"actualLiteral":"synthetic"}\n',
  }),
);

Map<String, Object?> _receipt(Directory directory) =>
    (jsonDecode(
              File('${directory.path}/parent-control.json').readAsStringSync(),
            )
            as Map)
        .cast<String, Object?>();

void main() {
  test('real isolate preserves literal string without geometry', () async {
    final directory = _directory();
    final process = _Process();
    final result = EgoFrameContextSemanticResult();
    _request(directory);
    File(
      '${directory.path}/cleanup.json',
    ).writeAsStringSync('{"complete":true}');
    final outcome = await _run(directory, process, result: result);
    expect(outcome, (exitCode: 0, cancelled: false, hardKilled: false));
    expect(result.decoderStarted, true);
    expect(result.decodedRecord, 'synthetic-record');
    expect(
      File('${directory.path}/consumed.txt').readAsStringSync(),
      ' {"actualLiteral":"synthetic"}\n',
    );
    final response =
        jsonDecode(
              File(
                '${directory.path}/semantic-response.json',
              ).readAsStringSync(),
            )
            as Map;
    expect(response['kind'], 'docs-frame-context-decode-response-v1');
    expect(File('${directory.path}/geometry.json').existsSync(), false);
    expect(File('${directory.path}/clips.json').existsSync(), false);
    final decoder = _receipt(directory)['semanticDecoderShutdown']! as Map;
    expect(decoder['decoderExitObserved'], true);
    expect(decoder['publicationCompleted'], true);
    expect(decoder['publicationSettled'], true);
    expect(decoder['shutdownComplete'], true);
    expect(process.signals, isEmpty);
  });

  test('malformed request cannot become a positive operation', () async {
    final directory = _directory();
    final process = _Process();
    _request(directory, kind: 'legacy-geometry');
    File(
      '${directory.path}/cleanup.json',
    ).writeAsStringSync('{"complete":true}');
    await expectLater(_run(directory, process), throwsA(isA<StateError>()));
    expect(File('${directory.path}/consumed.txt').existsSync(), false);
    final response =
        jsonDecode(
              File(
                '${directory.path}/semantic-response.json',
              ).readAsStringSync(),
            )
            as Map;
    expect(response['kind'], 'docs-frame-context-decode-response-error-v1');
    expect(response.containsKey('sourceRecord'), false);
    expect(process.signals, isEmpty);
  });

  test('decoder rejection retains request and explicit error', () async {
    final directory = _directory();
    final process = _Process();
    _request(directory);
    final request = File('${directory.path}/semantic-request.json');
    final before = request.readAsBytesSync();
    File(
      '${directory.path}/cleanup.json',
    ).writeAsStringSync('{"complete":true}');
    await expectLater(
      _run(directory, process, mode: 'reject'),
      throwsA(isA<StateError>()),
    );
    expect(request.readAsBytesSync(), before);
    final response =
        jsonDecode(
              File(
                '${directory.path}/semantic-response.json',
              ).readAsStringSync(),
            )
            as Map;
    expect(response['error'], contains('actual decoder rejection'));
    expect(process.signals, isEmpty);
  });

  test('existing response is not overwritten and TERM is failure', () async {
    final directory = _directory();
    late _Process process;
    process = _Process(onSignal: (_) => process.complete(143));
    final response = File('${directory.path}/semantic-response.json')
      ..writeAsStringSync('existing');
    final before = response.statSync();
    final result = EgoFrameContextSemanticResult();
    _request(directory);
    await expectLater(
      _run(directory, process, result: result, exitAfterResponse: false),
      throwsA(isA<EgoWorkerCleanupIncomplete>()),
    );
    expect(response.readAsStringSync(), 'existing');
    expect(response.statSync().modified, before.modified);
    expect(response.statSync().mode, before.mode);
    expect(result.decodedRecord, 'synthetic-record');
    expect(process.signals, [ProcessSignal.sigterm]);
  });

  test(
    'missing decoder error key cannot be replaced with an unknown key',
    () async {
      final directory = _directory();
      late _Process process;
      process = _Process(onSignal: (_) => process.complete(143));
      final result = EgoFrameContextSemanticResult();
      _request(directory);
      await expectLater(
        _run(
          directory,
          process,
          result: result,
          mode: 'missing-error',
          exitAfterResponse: false,
        ),
        throwsA(isA<EgoWorkerCleanupIncomplete>()),
      );
      expect(result.decodedRecord, isNull);
      expect(
        File('${directory.path}/semantic-response.json.committed').existsSync(),
        false,
      );
      expect(process.signals, [ProcessSignal.sigterm]);
    },
  );

  test('running blocked isolate cannot block parent deadline', () async {
    final directory = _directory();
    late _Process process;
    process = _Process(onSignal: (_) => process.complete(143));
    final result = EgoFrameContextSemanticResult();
    _request(directory);
    final future = _run(
      directory,
      process,
      result: result,
      mode: 'blocked',
      exitAfterResponse: false,
      deadline: DateTime.now().add(const Duration(seconds: 1)),
    );
    // Synchronize an actual started message, not a fixed sleep or fake Future.
    final setupDeadline = DateTime.now().add(const Duration(milliseconds: 800));
    while (!result.decoderStarted && DateTime.now().isBefore(setupDeadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    expect(result.decoderStarted, true); // Healthy setup outside error catch.
    await expectLater(future, throwsA(isA<EgoWorkerCleanupIncomplete>()));
    final shutdown = _receipt(directory)['semanticDecoderShutdown']! as Map;
    expect(shutdown['decoderExitObserved'], true);
    expect(shutdown['publicationCompleted'], false);
    expect(shutdown['shutdownComplete'], true);
    expect(
      File('${directory.path}/semantic-response.json.committed').existsSync(),
      false,
    );
    expect(process.signals, [ProcessSignal.sigterm]);
  });

  test('pending process is retained after TERM without OS KILL', () async {
    final directory = _directory();
    final process = _Process(signalAccepted: false);
    File('${directory.path}/owned.txt').writeAsStringSync('retain');
    await expectLater(
      _run(
        directory,
        process,
        exitAfterResponse: false,
        deadline: DateTime.fromMillisecondsSinceEpoch(0),
      ),
      throwsA(
        isA<EgoWorkerCleanupIncomplete>().having(
          (error) => error.workerExitObserved,
          'exit observed',
          false,
        ),
      ),
    );
    expect(process.signals, [ProcessSignal.sigterm]);
    expect(File('${directory.path}/owned.txt').readAsStringSync(), 'retain');
  });

  test('normal exit without actual cleanup is incomplete', () async {
    final directory = _directory();
    final process = _Process();
    scheduleMicrotask(() => process.complete(0));
    await expectLater(
      _run(directory, process, exitAfterResponse: false),
      throwsA(isA<EgoWorkerCleanupIncomplete>()),
    );
    expect(process.signals, isEmpty);
  });
}
