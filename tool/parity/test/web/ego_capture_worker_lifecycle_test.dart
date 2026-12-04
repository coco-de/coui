// Synthetic Process controls only; no browser or real TERM-ignoring child.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/model/matrix_entry.dart';
import '../../src/web/ego_capture_backend.dart';

const _kTermOnlyControlExitGrace = Duration(milliseconds: 20);
const _kWorkerControlPID = 424242;

final class _ControlledWorkerProcess implements Process {
  _ControlledWorkerProcess({this.onSignal, this.signalAccepted = true});

  final void Function(ProcessSignal)? onSignal;
  final bool signalAccepted;
  final signals = <ProcessSignal>[];
  final _exit = Completer<int>();

  void complete(int code) {
    if (!_exit.isCompleted) {
      _exit.complete(code);
    }
  }

  @override
  int get pid => _kWorkerControlPID;
  @override
  Future<int> get exitCode => _exit.future;
  @override
  Stream<List<int>> get stdout => const Stream<List<int>>.empty();
  @override
  Stream<List<int>> get stderr => const Stream<List<int>>.empty();
  @override
  IOSink get stdin => throw UnsupportedError('Supervisor does not use stdin');

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    signals.add(signal);
    onSignal?.call(signal);
    return signalAccepted;
  }
}

MatrixEntry _entry() => MatrixEntry.fromJson({
  'component': 'test',
  'variant': 'default',
  'theme': 'light',
  'surfaceStyle': 'defaultStyle',
  'tier': 't1',
  'probes': [
    {
      'role': 'root',
      'webSelector': '#root',
      'flutterFinder': 'byKey:root',
      'fields': <String>[],
    },
  ],
});

Future<({int exitCode, bool cancelled, bool hardKilled})> _supervise(
  Directory directory,
  Process process, {
  EgoWorkerTerminationMode mode = EgoWorkerTerminationMode.termOnly,
  DateTime? deadline,
  Map<String, Object?> Function(Map<String, Object?>)? geometryResponse,
  File? receipt,
}) => superviseEgoCaptureWorker(
  process: process,
  entry: _entry(),
  geometry: File('${directory.path}/geometry.json'),
  clips: File('${directory.path}/clips.json'),
  cancel: File('${directory.path}/cancel.json'),
  cleanup: File('${directory.path}/cleanup.json'),
  receipt: receipt ?? File('${directory.path}/parent-control.json'),
  softDeadline: deadline ?? DateTime.fromMillisecondsSinceEpoch(0),
  cleanupGrace: Duration.zero,
  terminationMode: mode,
  termExitGrace: _kTermOnlyControlExitGrace,
  geometryResponse: geometryResponse,
);

Directory _directory() {
  final directory = Directory.systemTemp.createTempSync('ego-term-control-');
  addTearDown(() => directory.deleteSync(recursive: true));
  File('${directory.path}/owned-resource.txt').writeAsStringSync('retained');
  return directory;
}

Map<String, Object?> _receipt(Directory directory) =>
    (jsonDecode(
              File('${directory.path}/parent-control.json').readAsStringSync(),
            )
            as Map)
        .cast<String, Object?>();

void main() {
  test(
    'TERM-only accepts observed normal exit with complete worker cleanup',
    () async {
      final directory = _directory();
      final process = _ControlledWorkerProcess();
      File(
        '${directory.path}/cleanup.json',
      ).writeAsStringSync('{"complete":true}');
      scheduleMicrotask(() => process.complete(0));
      final result = await _supervise(
        directory,
        process,
        deadline: DateTime.now().add(const Duration(days: 1)),
      );
      expect(result, (exitCode: 0, cancelled: false, hardKilled: false));
      expect(process.signals, isEmpty);
      final receipt = _receipt(directory);
      expect(receipt['overallCleanupComplete'], isTrue);
      expect(receipt['cleanupIncomplete'], isFalse);
      expect(receipt['workerExitObserved'], isTrue);
      expect(receipt['parentBrowserCalls'], 0);
    },
  );

  test(
    'TERM exit remains failure even with a preexisting complete claim',
    () async {
      final directory = _directory();
      late final _ControlledWorkerProcess process;
      process = _ControlledWorkerProcess(
        onSignal: (signal) {
          expect(signal, ProcessSignal.sigterm);
          process.complete(-15);
        },
      );
      File(
        '${directory.path}/cleanup.json',
      ).writeAsStringSync('{"complete":true}');
      await expectLater(
        _supervise(directory, process),
        throwsA(
          isA<EgoWorkerCleanupIncomplete>()
              .having((e) => e.pid, 'pid', _kWorkerControlPID)
              .having((e) => e.actualExitCode, 'actualExitCode', -15)
              .having((e) => e.workerExitObserved, 'exit observed', true),
        ),
      );
      expect(process.signals, [ProcessSignal.sigterm]);
      expect(_receipt(directory)['overallCleanupComplete'], isFalse);
      expect(_receipt(directory)['hardKilled'], isFalse);
      expect(File('${directory.path}/owned-resource.txt').existsSync(), isTrue);
    },
  );

  for (final accepted in [true, false]) {
    test(
      'pending exit is retained without SIGKILL; TERM accepted=$accepted',
      () async {
        final directory = _directory();
        final process = _ControlledWorkerProcess(signalAccepted: accepted);
        addTearDown(
          () => process.complete(0),
        ); // Test-owned future only, not an OS signal.
        await expectLater(
          _supervise(directory, process),
          throwsA(
            isA<EgoWorkerCleanupIncomplete>()
                .having((e) => e.pid, 'pid', _kWorkerControlPID)
                .having((e) => e.actualExitCode, 'actual exit unknown', isNull)
                .having((e) => e.workerExitObserved, 'exit unobserved', false)
                .having(
                  (e) => e.termSignalAccepted,
                  'signal accepted',
                  accepted,
                ),
          ),
        );
        expect(process.signals, [ProcessSignal.sigterm]);
        final receipt = _receipt(directory);
        expect(receipt['actualExitCode'], isNull);
        expect(receipt['cleanupIncomplete'], isTrue);
        expect(receipt['preserveOwnedResources'], isTrue);
        expect(receipt['livenessEvidence'], contains('remains pending'));
        expect(
          File(
            '${directory.path}/parent-control.json.termination-escalated.json',
          ).existsSync(),
          isFalse,
        );
        expect(
          File('${directory.path}/owned-resource.txt').existsSync(),
          isTrue,
        );
      },
    );
  }

  test(
    'TERM-only does not turn observed exit without cleanup into success',
    () async {
      final directory = _directory();
      final process = _ControlledWorkerProcess();
      scheduleMicrotask(() => process.complete(0));
      await expectLater(
        _supervise(
          directory,
          process,
          deadline: DateTime.now().add(const Duration(days: 1)),
        ),
        throwsA(
          isA<EgoWorkerCleanupIncomplete>()
              .having((e) => e.actualExitCode, 'actual exit', 0)
              .having((e) => e.workerExitObserved, 'exit observed', true),
        ),
      );
      expect(process.signals, isEmpty);
      expect(_receipt(directory)['overallCleanupComplete'], isFalse);
    },
  );

  test('frame geometry callback avoids the legacy boxes parser', () async {
    final directory = _directory();
    final process = _ControlledWorkerProcess();
    final geometry = {
      'schemaVersion': 1,
      'key': _entry().key,
      'caseId': 'synthetic-frame-case',
      'borderQuad': [0, 0, 10, 0, 10, 10, 0, 10],
      'scrollX': 0,
      'scrollY': 0,
    };
    File(
      '${directory.path}/geometry.json',
    ).writeAsStringSync(jsonEncode(geometry));
    File(
      '${directory.path}/cleanup.json',
    ).writeAsStringSync('{"complete":true}');
    var responses = 0;
    scheduleMicrotask(() => process.complete(0));
    final result = await _supervise(
      directory,
      process,
      deadline: DateTime.now().add(const Duration(days: 1)),
      geometryResponse: (state) {
        expect(state, geometry);
        responses++;
        return {
          'frame': {'x': 0, 'y': 0, 'width': 10, 'height': 10, 'scale': 1},
        };
      },
    );
    expect(result.exitCode, 0);
    expect(responses, 1);
    expect(
      jsonDecode(File('${directory.path}/clips.json').readAsStringSync()),
      {
        'frame': {'x': 0, 'y': 0, 'width': 10, 'height': 10, 'scale': 1},
      },
    );
    expect(process.signals, isEmpty);
  });

  test('legacy default still escalates after TERM is ignored', () async {
    final directory = _directory();
    late final _ControlledWorkerProcess process;
    process = _ControlledWorkerProcess(
      onSignal: (signal) {
        if (signal == ProcessSignal.sigkill) {
          process.complete(-9);
        }
      },
    );
    final result = await _supervise(
      directory,
      process,
      mode: EgoWorkerTerminationMode.legacyEscalation,
    );
    expect(process.signals, [ProcessSignal.sigterm, ProcessSignal.sigkill]);
    expect(result.hardKilled, isTrue);
    expect(result.exitCode, -9);
    expect(_receipt(directory).containsKey('terminationMode'), isFalse);
    expect(_receipt(directory)['overallCleanupComplete'], isFalse);
  });

  test('failed parent receipt cannot hide a live tracked worker', () async {
    final directory = _directory();
    final process = _ControlledWorkerProcess();
    addTearDown(() => process.complete(0));
    final blocked = Directory('${directory.path}/blocked-receipt')
      ..createSync();
    await expectLater(
      _supervise(directory, process, receipt: File(blocked.path)),
      throwsA(
        isA<EgoWorkerCleanupIncomplete>()
            .having((e) => e.pid, 'pid', _kWorkerControlPID)
            .having((e) => e.actualExitCode, 'actual exit unknown', isNull)
            .having(
              (e) => e.diagnosticWriteError,
              'receipt IO error retained',
              isNotNull,
            ),
      ),
    );
    expect(process.signals, [ProcessSignal.sigterm]);
    expect(File('${directory.path}/owned-resource.txt').existsSync(), isTrue);
  });
}
