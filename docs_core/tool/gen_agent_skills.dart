/// `cd docs_core && dart run tool/gen_agent_skills.dart` 로 실행한다.
///
/// 에이전트 스킬(`packages/coui/skills/**`)을 컴포넌트 카탈로그 · 페이지 ·
/// 예제에서 다시 굽는다. 그 디렉터리의 파일은 모두 생성물이라 손으로 고치지
/// 않는다. 카탈로그나 컴포넌트 페이지의 frontmatter, 빠른 시작 페이지의
/// 코드, 예제를 바꿨으면 이 스크립트를 돌려 결과를 함께 커밋한다
/// (`test/registry/agent_skills_sync_test.dart` 가 재실행을 잊었는지
/// 게이트한다).
///
/// `--check` 는 아무것도 쓰지 않고, 어긋난 파일이 있으면 그 목록을 내고 1 로
/// 끝난다. 굽는 것이 아닌 파일이 그 디렉터리에 있으면 지우지 않고 알린다 —
/// 지우는 것은 사람이 한다.
///
/// 종료 코드: 0 어긋난 것이 없다 · 1 어긋난 파일이 있다 · 2 입력을 읽을 수
/// 없다 · 64 잘못 불렀다.
library;

import 'dart:io';

import 'package:docs_core/shared/agent_skills.dart';

import 'code_samples_generator.dart';

/// 스킬을 다시 굽는 명령 — 실패 메시지가 이 문자열을 그대로 보여 준다.
const String kAgentSkillsCommand = 'cd docs_core && dart run tool/gen_agent_skills.dart';

/// 스킬 디렉터리 — docs_core 패키지 루트 기준. 테스트도 같은 상수를 읽는다.
const String kAgentSkillsOutputPath = '../packages/coui/skills';

/// 컴포넌트 페이지 디렉터리 — docs_core 패키지 루트 기준.
const String kComponentPagesPath = 'content/components';

/// 스킬이 읽는 글을 [root](docs_core 패키지 루트)에서 모은다.
///
/// 예제는 코드 샘플 생성기의 계획에서 온다 — 문서가 프리뷰 옆에 보여 주는
/// 코드와 같은 글이고, 그 글이 뺀 `import` 가 함께 있다. 예제 파일이 없는
/// 변형(계산되는 샘플)은 예제가 아니라 싣지 않는다.
AgentSkillSources readAgentSkillSources({String root = '.'}) {
  final skillOf = {for (final skill in AgentSkill.values) skill.platform: skill};
  final examples = <AgentSkill, Map<String, List<SkillExample>>>{};
  for (final platform in kSamplePlatforms) {
    final skill = skillOf[platform.name];
    if (skill == null) {
      throw FormatException('예제 플랫폼 `${platform.name}` 에 대응하는 스킬이 없다.');
    }
    examples[skill] = {
      for (final plan in planCodeSamples(platform, root: root))
        plan.component: [
          for (final arm in plan.arms)
            if ((arm.source, arm.text) case (final file?, final code?))
              SkillExample(
                variants: arm.variants,
                file: file,
                imports: [
                  for (final import in arm.imports) SkillImport(uri: import.uri, directive: import.directive),
                ],
                code: code,
              ),
        ],
    };
  }

  final quickStart = File('$root/$kQuickStartContentPath');
  if (!quickStart.existsSync()) {
    throw FormatException('$kQuickStartContentPath: 빠른 시작 페이지가 없다.');
  }
  final pages = [
    for (final entity in Directory('$root/$kComponentPagesPath').listSync())
      if (entity is File && entity.path.endsWith('.md')) entity,
  ]..sort((a, b) => a.path.compareTo(b.path));
  return AgentSkillSources(
    pages: {for (final file in pages) _stem(file.path): readSampleFile(file)},
    examples: examples,
    quickStart: readSampleFile(quickStart),
  );
}

String _stem(String path) {
  final name = path.replaceAll(r'\', '/').split('/').last;
  return name.substring(0, name.length - '.md'.length);
}

/// 커밋된 스킬과 다시 구운 결과의 차이.
final class AgentSkillsDrift {
  const AgentSkillsDrift({
    required this.generated,
    required this.changed,
    required this.missing,
    required this.stale,
  });

  /// 다시 구운 파일 전부 — [kAgentSkillsOutputPath] 기준 경로마다 그 내용.
  final Map<String, String> generated;

  /// 디스크의 내용이 다시 구운 것과 다른 파일.
  final List<String> changed;

  /// 구워야 하는데 디스크에 없는 파일.
  final List<String> missing;

  /// 디스크에 있는데 굽는 것이 아닌 파일 — 손으로 쓴 스킬이 여기 해당한다.
  final List<String> stale;

  /// 어긋난 것이 없는지.
  bool get isEmpty => changed.isEmpty && missing.isEmpty && stale.isEmpty;
}

/// 스킬을 다시 구워 [output] 디렉터리와 견준다. 아무것도 쓰지 않는다.
///
/// 이름이 `.` 으로 시작하는 파일과 디렉터리는 보지 않는다 — 탐색기가 남기는
/// `.DS_Store` 같은 것이고, 저장소에 들어가지 않는다. 굽는 것이 아닌 파일은
/// 열지 않고 경로만 본다.
AgentSkillsDrift checkAgentSkills({String root = '.', String? output}) {
  final generated = renderAgentSkills(readAgentSkillSources(root: root));
  final directory = Directory(output ?? '$root/$kAgentSkillsOutputPath');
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
  return AgentSkillsDrift(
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

void main(List<String> args) {
  exitCode = runAgentSkills(args, out: stdout, err: stderr);
}

/// 명령줄 — 종료 코드를 돌려준다.
///
/// [root] 는 docs_core 패키지 루트, [output] 은 스킬 디렉터리다. 둘 다 테스트가
/// 임시 디렉터리를 넘기려고 있다.
int runAgentSkills(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
  String? output,
}) {
  final unknown = args.where((arg) => arg != '--check').toList();
  if (unknown.isNotEmpty) {
    err.writeln('알 수 없는 인자: ${unknown.join(' ')}\n사용법: $kAgentSkillsCommand [--check]');
    return 64;
  }
  if (!Directory('$root/$kComponentPagesPath').existsSync()) {
    err.writeln('docs_core 디렉터리에서 실행한다 — $kAgentSkillsCommand');
    return 64;
  }

  final directory = output ?? '$root/$kAgentSkillsOutputPath';
  final shown = output ?? kAgentSkillsOutputPath;
  final AgentSkillsDrift drift;
  try {
    drift = checkAgentSkills(root: root, output: directory);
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
      err.writeln('❌ $shown/$path — 카탈로그 · 페이지 · 예제와 다르다');
    }
    if (drift.isEmpty) {
      out.writeln('✅ 스킬 파일 ${drift.generated.length}개가 카탈로그 · 페이지 · 예제와 같다.');
      return 0;
    }
    if (pending.isNotEmpty) err.writeln('`$kAgentSkillsCommand` 로 다시 굽는다.');
    return 1;
  }

  for (final path in pending) {
    File('$directory/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(drift.generated[path]!);
  }
  out.writeln('✅ 스킬 파일 ${drift.generated.length}개 중 ${pending.length}개를 다시 썼다.');
  return drift.stale.isEmpty ? 0 : 1;
}
