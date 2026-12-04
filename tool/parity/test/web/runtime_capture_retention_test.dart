@Timeout(Duration(minutes: 2))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';

void main() {
  Future<Map<String, Object?>> control(String mode) async {
    final packages = await Isolate.packageConfig;
    expect(packages, isNotNull);
    final fixture = File(
      'tool/parity/test/web/fixtures/runtime_capture_retention_control.dart',
    ).absolute;
    final result = await Process.run(Platform.resolvedExecutable, [
      '--packages=${packages!.toFilePath()}',
      fixture.path,
      mode,
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final summary = (jsonDecode(result.stdout as String) as Map)
        .cast<String, Object?>();
    expect(summary['mode'], mode);
    expect(summary['ownedTemporaryDirectoryRemoved'], true);
    expect(summary['productionCapture'], false);
    expect(summary['javascriptExecuted'], false);
    expect(summary['sourceAuthenticated'], false);
    return summary;
  }

  test(
    'ordinary loader keeps one Future through success and later CWD change',
    () async {
      final summary = await control('ordinary-success');
      expect(summary['concurrentFutureIdentical'], true);
      expect(summary['postSuccessFutureIdentical'], true);
      expect(summary['returnedTextUnchanged'], true);
      expect(summary['lateDuringLoadRejected'], true);
      expect(summary['lateAfterSuccessRejected'], true);
      expect(summary['retainedOutputExists'], false);
    },
  );

  test(
    'retention freezes relative inputs and retains the actual cached output',
    () async {
      final summary = await control('retained-success');
      expect(summary['concurrentFutureIdentical'], true);
      expect(summary['postSuccessFutureIdentical'], true);
      expect(summary['returnedTextUnchanged'], true);
      expect(summary['duplicateRegistrationRejected'], true);
      expect(summary['lateDuringLoadRejected'], true);
      expect(summary['lateAfterSuccessRejected'], true);
      expect(summary['registrationCreatedNothing'], true);
      expect(summary['relativePathsFrozenAcrossCWDChange'], true);
      expect(summary['callerProtectedListMutationIgnored'], true);
      expect(summary['compilerCWDWasOriginalSource'], true);
      expect(summary['retainedTextMatchesReturnedText'], true);
      expect(summary['sameCompilerTemporaryInputsRemoved'], true);
      expect(summary['originalMinimalEntrypointUnchanged'], true);
      expect(summary['compilerExitCode'], 0);
      expect(summary['compilerArguments'], [
        'compile',
        'js',
        '-O1',
        '-o',
        '<original-temporary-output>',
        'tool/parity/src/web/runtime_capture_entry.dart',
      ]);
    },
  );

  test(
    'a compiler failure stays cached after the entrypoint is repaired',
    () async {
      final summary = await control('compiler-failure');
      expect(summary['concurrentFutureIdentical'], true);
      expect(summary['postFailureFutureIdentical'], true);
      expect(summary['sameFailureObjectRetained'], true);
      expect(summary['originalCompilerFailure'], true);
      expect(summary['lateDuringLoadRejected'], true);
      expect(summary['lateAfterFailureRejected'], true);
      expect(summary['entrypointAddedAfterFailure'], true);
      expect(summary['retainedOutputExists'], false);
      expect(summary['fallbackOrSuccessfulRetry'], false);
    },
  );
}
