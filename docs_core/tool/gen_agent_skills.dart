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
import 'generated_tree.dart';

export 'generated_tree.dart' show kComponentPagesPath;

/// 스킬을 다시 굽는 명령 — 실패 메시지가 이 문자열을 그대로 보여 준다.
const String kAgentSkillsCommand = 'cd docs_core && dart run tool/gen_agent_skills.dart';

/// 스킬 디렉터리 — docs_core 패키지 루트 기준. 테스트도 같은 상수를 읽는다.
const String kAgentSkillsOutputPath = '../packages/coui/skills';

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
typedef AgentSkillsDrift = GeneratedTreeDrift;

/// 스킬을 굽는 명령 — 규칙은 [GeneratedTree] 가 갖는다.
final GeneratedTree kAgentSkillsTree = GeneratedTree(
  command: kAgentSkillsCommand,
  outputPath: kAgentSkillsOutputPath,
  noun: '스킬 파일',
  sources: '카탈로그 · 페이지 · 예제와',
  render: (root) => renderAgentSkills(readAgentSkillSources(root: root)),
);

/// 스킬을 다시 구워 [output] 디렉터리와 견준다. 아무것도 쓰지 않는다.
AgentSkillsDrift checkAgentSkills({String root = '.', String? output}) =>
    kAgentSkillsTree.check(root: root, output: output);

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
}) => kAgentSkillsTree.run(args, out: out, err: err, root: root, output: output);
