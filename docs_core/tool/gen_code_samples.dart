/// `cd docs_core && dart run tool/gen_code_samples.dart` 로 실행한다.
///
/// 프리뷰 옆에 보이는 코드 샘플(`lib/previews/examples/{flutter,web}/**/*_code.dart`)
/// 을 프리뷰가 실행하는 예제 파일에서 다시 굽는다. 샘플을 바꾸려면 예제를
/// 고치고 이 스크립트를 다시 돌려 결과를 함께 커밋한다
/// (`test/registry/code_samples_sync_test.dart` 가 재실행을 잊었는지 게이트한다).
///
/// `--check` 는 아무것도 쓰지 않고, 어긋난 파일이 있으면 그 목록을 내고 1 로
/// 끝난다.
library;

import 'dart:io';

import 'code_samples_generator.dart';

void main(List<String> args) {
  final unknown = args.where((arg) => arg != '--check').toList();
  if (unknown.isNotEmpty) {
    stderr.writeln('알 수 없는 인자: ${unknown.join(' ')}\n사용법: $kCodeSamplesCommand [--check]');
    exitCode = 64;
    return;
  }
  if (!File(kSamplePlatforms.first.previewRegistry).existsSync()) {
    stderr.writeln('docs_core 디렉터리에서 실행한다 — $kCodeSamplesCommand');
    exitCode = 64;
    return;
  }

  final CodeSamplesDrift drift;
  try {
    drift = checkCodeSamples();
  } on FormatException catch (error) {
    stderr.writeln('❌ ${error.message}');
    exitCode = 2;
    return;
  }

  for (final path in drift.stale) {
    stderr.writeln('❌ $path — 만들 것이 없는 코드 파일이다. 지워라');
  }
  final pending = [...drift.missing, ...drift.changed]..sort();
  if (args.contains('--check')) {
    for (final path in pending) {
      stderr.writeln('❌ $path — 예제와 다르다');
    }
    if (drift.isEmpty) {
      stdout.writeln('✅ 코드 샘플 ${drift.generated.length}개 파일이 예제와 같다.');
    } else {
      stderr.writeln('`$kCodeSamplesCommand` 로 다시 굽는다.');
      exitCode = 1;
    }
    return;
  }

  for (final path in pending) {
    File(path).writeAsStringSync(drift.generated[path]!);
  }
  stdout.writeln('✅ 코드 샘플 ${drift.generated.length}개 파일 중 ${pending.length}개를 다시 썼다.');
  if (drift.stale.isNotEmpty) exitCode = 1;
}
