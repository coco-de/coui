// Real loader/cache controls in an isolated Dart process. The compiler input is
// a minimal owned fixture, not the production capture app. Its JS is not run.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../src/web/runtime_capture.dart';

const _kMinimalSource =
    "void main() { print('synthetic runtime retention control'); }\n";
const _kRegistrationError =
    'Runtime artifact retention must precede the first load.';

Future<void> main(List<String> args) async {
  if (args.length != 1) throw ArgumentError('One control mode is required.');
  final previousDirectory = Directory.current;
  final root = Directory.systemTemp.createTempSync(
    'runtime-retention-control-',
  );
  final Map<String, Object?> summary;
  try {
    summary = switch (args.single) {
      'ordinary-success' => await _success(root, retain: false),
      'retained-success' => await _success(root, retain: true),
      'compiler-failure' => await _failure(root),
      _ => throw ArgumentError.value(args.single, 'mode'),
    };
  } finally {
    Directory.current = previousDirectory;
    root.deleteSync(recursive: true);
  }
  stdout.writeln(
    jsonEncode({
      ...summary,
      'mode': args.single,
      'ownedTemporaryDirectoryRemoved': !root.existsSync(),
      'productionCapture': false,
      'javascriptExecuted': false,
      'sourceAuthenticated': false,
    }),
  );
}

Future<Map<String, Object?>> _success(
  Directory root, {
  required bool retain,
}) async {
  final source = Directory('${root.path}/source')..createSync();
  final entry = _writeMinimalEntry(source);
  final output = Directory('${root.path}/evidence');
  final drift = Directory('${root.path}/drift')..createSync();
  // If protected relative paths were resolved again after the await, each of
  // these aliases would encompass the intended evidence destination.
  Link('${drift.path}/source').createSync(root.path);
  Link('${drift.path}/canonical').createSync(root.path);
  final paths = <String>['canonical'];
  var registrationCreatedNothing = false;
  var duplicateRejected = false;
  if (retain) {
    Directory.current = root;
    requestRuntimeCaptureArtifactRetention(
      sourceRoot: Directory('source'),
      outputDirectory: Directory('evidence'),
      additionalDisjointPaths: paths,
    );
    registrationCreatedNothing = !output.existsSync();
    _check(registrationCreatedNothing, 'Registration created the output.');
    paths.add('evidence');
    duplicateRejected = _registrationRejected(source, output);
    _check(duplicateRejected, 'Duplicate registration was accepted.');
  }
  Directory.current = source;
  final first = loadRuntimeCaptureScript();
  final concurrent = loadRuntimeCaptureScript();
  _check(
    identical(first, concurrent),
    'Concurrent loads used different Futures.',
  );
  final lateDuringLoad = _registrationRejected(source, output);
  _check(lateDuringLoad, 'Registration during compilation was accepted.');
  if (retain) Directory.current = drift;
  final script = await first;
  _check(await concurrent == script, 'Concurrent cached script changed.');
  Directory.current = drift;
  final cached = loadRuntimeCaptureScript();
  _check(identical(first, cached), 'Successful cache Future was replaced.');
  _check(await cached == script, 'Post-success cached script changed.');
  final lateAfterSuccess = _registrationRejected(source, output);
  _check(lateAfterSuccess, 'Registration after success was accepted.');
  _check(entry.readAsStringSync() == _kMinimalSource, 'Minimal input changed.');
  final summary = <String, Object?>{
    'concurrentFutureIdentical': true,
    'postSuccessFutureIdentical': true,
    'returnedTextUnchanged': true,
    'lateDuringLoadRejected': lateDuringLoad,
    'lateAfterSuccessRejected': lateAfterSuccess,
    'retainedOutputExists': output.existsSync(),
  };
  if (!retain) {
    _check(!output.existsSync(), 'Ordinary loading published artifacts.');
    return summary;
  }
  final manifest =
      (jsonDecode(
                File(
                  '${output.path}/runtime-capture-artifacts.v1.json',
                ).readAsStringSync(),
              )
              as Map)
          .cast<String, Object?>();
  final compiler = (manifest['compiler']! as Map).cast<String, Object?>();
  final js = (manifest['javascript']! as Map).cast<String, Object?>();
  final map = (manifest['sourceMap']! as Map).cast<String, Object?>();
  final jsFile = File(js['path']! as String);
  final mapFile = File(map['path']! as String);
  final actualOutput = output.resolveSymbolicLinksSync();
  _check(jsFile.parent.path == actualOutput, 'Relative output was rebound.');
  _check(mapFile.parent.path == actualOutput, 'Map destination was rebound.');
  _check(
    jsFile.readAsStringSync() == script,
    'Retained and returned JS differ.',
  );
  final compilerDirectory = Directory(
    compiler['workingDirectory']! as String,
  ).resolveSymbolicLinksSync();
  _check(
    compilerDirectory == source.resolveSymbolicLinksSync(),
    'Compiler working directory drifted.',
  );
  final argv = (compiler['argv']! as List).cast<String>();
  _check(argv.length == 7, 'Unexpected compiler argument count.');
  _check(argv.first == Platform.resolvedExecutable, 'Different compiler used.');
  final args = argv.sublist(1);
  _check(
    args[0] == 'compile' && args[1] == 'js',
    'Different compiler command.',
  );
  _check(args[2] == '-O1' && args[3] == '-o', 'Compiler flags changed.');
  _check(
    args[5] == 'tool/parity/src/web/runtime_capture_entry.dart',
    'Compiler entrypoint changed.',
  );
  final originalInputs = (manifest['inputSTART']! as List)
      .cast<Map<String, Object?>>();
  _check(originalInputs.length == 2, 'Expected one original JS/map pair.');
  final originalOutput = File(args[4]);
  final temporaryDirectory = originalOutput.parent;
  final physicalOriginalOutput = p.join(
    temporaryDirectory.parent.resolveSymbolicLinksSync(),
    p.basename(temporaryDirectory.path),
    p.basename(originalOutput.path),
  );
  _check(
    originalInputs.first['path'] == physicalOriginalOutput,
    'Different output retained.',
  );
  for (final input in originalInputs) {
    _check(
      FileSystemEntity.typeSync(input['path']! as String) ==
          FileSystemEntityType.notFound,
      'Original compiler temporary file remains.',
    );
  }
  _check(
    !temporaryDirectory.existsSync(),
    'Compiler temporary directory remains.',
  );
  _check(compiler['exitCode'] == 0, 'Retained compiler was not successful.');
  _check(manifest['sourceAuthenticated'] == false, 'Unexpected proof claim.');
  return {
    ...summary,
    'duplicateRegistrationRejected': duplicateRejected,
    'registrationCreatedNothing': registrationCreatedNothing,
    'relativePathsFrozenAcrossCWDChange': true,
    'callerProtectedListMutationIgnored': true,
    'compilerCWDWasOriginalSource': true,
    'retainedTextMatchesReturnedText': true,
    'sameCompilerTemporaryInputsRemoved': true,
    'originalMinimalEntrypointUnchanged': true,
    'compilerExitCode': compiler['exitCode'],
    'compilerArguments': [
      ...args.take(4),
      '<original-temporary-output>',
      args[5],
    ],
  };
}

Future<Map<String, Object?>> _failure(Directory root) async {
  final source = Directory('${root.path}/source')..createSync();
  final output = Directory('${root.path}/evidence');
  requestRuntimeCaptureArtifactRetention(
    sourceRoot: source,
    outputDirectory: output,
  );
  Directory.current = source;
  final first = loadRuntimeCaptureScript();
  final concurrent = loadRuntimeCaptureScript();
  _check(
    identical(first, concurrent),
    'Concurrent failed cache Future changed.',
  );
  final lateDuringLoad = _registrationRejected(source, output);
  _check(lateDuringLoad, 'Late registration during failing load accepted.');
  final error = await _compilerFailure(first);
  _check(
    identical(error, await _compilerFailure(concurrent)),
    'Concurrent load did not retain the original compiler failure.',
  );
  _writeMinimalEntry(source);
  final cached = loadRuntimeCaptureScript();
  _check(identical(first, cached), 'Failure triggered another compilation.');
  _check(
    identical(error, await _compilerFailure(cached)),
    'Repair replaced the original cached failure.',
  );
  final lateAfterFailure = _registrationRejected(source, output);
  _check(lateAfterFailure, 'Registration after a failed load was accepted.');
  _check(!output.existsSync(), 'Compiler failure published fallback evidence.');
  return {
    'concurrentFutureIdentical': true,
    'postFailureFutureIdentical': true,
    'sameFailureObjectRetained': true,
    'originalCompilerFailure': true,
    'lateDuringLoadRejected': lateDuringLoad,
    'lateAfterFailureRejected': lateAfterFailure,
    'entrypointAddedAfterFailure': true,
    'retainedOutputExists': false,
    'fallbackOrSuccessfulRetry': false,
  };
}

Future<StateError> _compilerFailure(Future<String> load) async {
  try {
    await load;
  } on Object catch (error) {
    if (error is StateError &&
        error.message.startsWith(
          'Client capture compilation failed:',
        )) {
      return error;
    }
    rethrow;
  }
  throw StateError(
    'A genuinely missing compiler entrypoint unexpectedly passed.',
  );
}

bool _registrationRejected(Directory source, Directory output) {
  try {
    requestRuntimeCaptureArtifactRetention(
      sourceRoot: source,
      outputDirectory: output,
    );
  } on Object catch (error) {
    if (error is StateError && error.message == _kRegistrationError) {
      return true;
    }
    rethrow;
  }
  return false;
}

File _writeMinimalEntry(Directory source) {
  final entry = File(
    '${source.path}/tool/parity/src/web/runtime_capture_entry.dart',
  );
  entry.parent.createSync(recursive: true);
  entry.writeAsStringSync(_kMinimalSource);
  return entry;
}

void _check(bool condition, String message) {
  if (!condition) throw StateError(message);
}
