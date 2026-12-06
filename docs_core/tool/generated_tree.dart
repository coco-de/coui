/// 생성물 디렉터리 하나를 다시 굽고 커밋된 것과 견주는 명령의 공통 부분.
///
/// 에이전트 스킬(`gen_agent_skills.dart`)과 MCP 데이터(`gen_mcp_data.dart`)가
/// 함께 쓴다. 두 명령은 같은 규칙을 따른다: 다시 구운 것과 다른 파일만 쓰고,
/// `--check` 는 아무것도 쓰지 않으며, 굽는 것이 아닌 파일은 지우지 않고
/// 알린다.
///
/// 종료 코드: 0 어긋난 것이 없다 · 1 어긋난 파일이 있다 · 2 입력을 읽을 수
/// 없다 · 64 잘못 불렀다.
library;

import 'dart:io';

import 'code_samples_generator.dart';

/// 컴포넌트 페이지 디렉터리 — docs_core 패키지 루트 기준. 명령이 docs_core
/// 에서 불렸는지를 이 디렉터리로 안다.
const String kComponentPagesPath = 'content/components';

/// 커밋된 생성물과 다시 구운 결과의 차이.
final class GeneratedTreeDrift {
  const GeneratedTreeDrift({
    required this.generated,
    required this.changed,
    required this.missing,
    required this.stale,
  });

  /// 다시 구운 파일 전부 — 출력 디렉터리 기준 경로마다 그 내용.
  final Map<String, String> generated;

  /// 디스크의 내용이 다시 구운 것과 다른 파일.
  final List<String> changed;

  /// 구워야 하는데 디스크에 없는 파일.
  final List<String> missing;

  /// 디스크에 있는데 굽는 것이 아닌 파일 — 손으로 쓴 파일이 여기 해당한다.
  final List<String> stale;

  /// 어긋난 것이 없는지.
  bool get isEmpty => changed.isEmpty && missing.isEmpty && stale.isEmpty;
}

/// 다시 구운 [generated] 를 [directory] 와 견준다. 아무것도 쓰지 않는다.
///
/// 이름이 `.` 으로 시작하는 파일과 디렉터리는 보지 않는다 — 탐색기가 남기는
/// `.DS_Store` 같은 것이고, 저장소에 들어가지 않는다. 굽는 것이 아닌 파일은
/// 열지 않고 경로만 본다.
GeneratedTreeDrift diffGeneratedTree(Map<String, String> generated, Directory directory) {
  final onDisk = <String>{};
  if (directory.existsSync()) {
    final prefix = directory.path.length + 1;
    for (final entity in directory.listSync(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final path = entity.path.substring(prefix).replaceAll(r'\', '/');
      if (path.split('/').any((segment) => segment.startsWith('.'))) continue;
      onDisk.add(path);
    }
  }
  return GeneratedTreeDrift(
    generated: generated,
    changed: [
      for (final MapEntry(key: path, value: content) in generated.entries)
        if (onDisk.contains(path) && readSampleFile(File('${directory.path}/$path')) != content) path,
    ]..sort(),
    missing: [
      for (final path in generated.keys)
        if (!onDisk.contains(path)) path,
    ]..sort(),
    stale: [
      for (final path in onDisk)
        if (!generated.containsKey(path)) path,
    ]..sort(),
  );
}

/// 생성물 디렉터리 하나를 굽는 명령이 서로 다른 점.
final class GeneratedTree {
  const GeneratedTree({
    required this.command,
    required this.outputPath,
    required this.noun,
    required this.sources,
    required this.render,
  });

  /// 다시 굽는 명령 — 실패 메시지가 이 문자열을 그대로 보여 준다.
  final String command;

  /// 출력 디렉터리 — docs_core 패키지 루트 기준.
  final String outputPath;

  /// 메시지에서 파일을 부르는 말 (`스킬 파일`).
  final String noun;

  /// 메시지에서 원본을 부르는 말 — 뒤에 `같다` · `다르다` 가 붙는다
  /// (`카탈로그 · 페이지 · 예제와`).
  final String sources;

  /// docs_core 패키지 루트에서 생성물을 굽는다. 읽지 못하는 입력은
  /// [FormatException] 이다.
  final Map<String, String> Function(String root) render;

  /// 다시 구워 [output] 디렉터리와 견준다. 아무것도 쓰지 않는다.
  GeneratedTreeDrift check({String root = '.', String? output}) =>
      diffGeneratedTree(render(root), Directory(output ?? '$root/$outputPath'));

  /// 명령줄 — 종료 코드를 돌려준다.
  ///
  /// [root] 는 docs_core 패키지 루트, [output] 은 출력 디렉터리다. 둘 다
  /// 테스트가 임시 디렉터리를 넘기려고 있다.
  int run(
    List<String> args, {
    required StringSink out,
    required StringSink err,
    String root = '.',
    String? output,
  }) {
    final unknown = args.where((arg) => arg != '--check').toList();
    if (unknown.isNotEmpty) {
      err.writeln('알 수 없는 인자: ${unknown.join(' ')}\n사용법: $command [--check]');
      return 64;
    }
    if (!Directory('$root/$kComponentPagesPath').existsSync()) {
      err.writeln('docs_core 디렉터리에서 실행한다 — $command');
      return 64;
    }

    final directory = output ?? '$root/$outputPath';
    final shown = output ?? outputPath;
    final GeneratedTreeDrift drift;
    try {
      drift = check(root: root, output: directory);
    } on FormatException catch (error) {
      err.writeln('❌ ${error.message}');
      return 2;
    }

    // 굽는 것이 아닌 파일은 다시 구워도 남는다. 지우지 않고 알린다.
    for (final path in drift.stale) {
      err.writeln('❌ $shown/$path — 굽는 것이 아닌 파일이다. 지워라');
    }
    final pending = [...drift.missing, ...drift.changed]..sort();
    if (args.contains('--check')) {
      for (final path in pending) {
        err.writeln('❌ $shown/$path — $sources 다르다');
      }
      if (drift.isEmpty) {
        out.writeln('✅ $noun ${drift.generated.length}개가 $sources 같다.');
        return 0;
      }
      if (pending.isNotEmpty) err.writeln('`$command` 로 다시 굽는다.');
      return 1;
    }

    for (final path in pending) {
      File('$directory/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(drift.generated[path]!);
    }
    out.writeln('✅ $noun ${drift.generated.length}개 중 ${pending.length}개를 다시 썼다.');
    return drift.stale.isEmpty ? 0 : 1;
  }
}
