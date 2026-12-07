/// `cd docs_core && dart run tool/gen_mcp_data.dart` 로 실행한다.
///
/// MCP 서버가 싣고 다니는 컴포넌트 데이터
/// (`packages/coui_mcp/data/components/**`)와 안내서
/// (`packages/coui_mcp/data/docs/**`)를 컴포넌트 카탈로그 · 페이지 · 예제 ·
/// 공개 API 스냅샷에서 다시 굽는다. 두 디렉터리의 파일은 모두 생성물이라
/// 손으로 고치지 않는다. 카탈로그나 컴포넌트 페이지의 frontmatter, 예제,
/// 빠른 시작 페이지, 스냅샷을 바꿨으면 이 스크립트를 돌려 결과를 함께 커밋한다
/// (`test/registry/mcp_data_sync_test.dart` 와
/// `test/registry/mcp_guides_sync_test.dart` 가 재실행을 잊었는지 게이트한다).
///
/// `--check` 는 아무것도 쓰지 않고, 어긋난 파일이 있으면 그 목록을 내고 1 로
/// 끝난다. 굽는 것이 아닌 파일이 그 디렉터리에 있으면 지우지 않고 알린다 —
/// 지우는 것은 사람이 한다.
///
/// 종료 코드: 0 어긋난 것이 없다 · 1 어긋난 파일이 있다 · 2 입력을 읽을 수
/// 없다 · 64 잘못 불렀다. 두 디렉터리 가운데 큰 쪽이다.
library;

import 'dart:io';

import 'package:docs_core/shared/mcp_component_data.dart';
import 'package:docs_core/shared/mcp_guides.dart';

import 'code_samples_generator.dart';
import 'gen_agent_skills.dart';
import 'generated_tree.dart';

/// MCP 데이터를 다시 굽는 명령 — 실패 메시지가 이 문자열을 그대로 보여 준다.
const String kMcpDataCommand = 'cd docs_core && dart run tool/gen_mcp_data.dart';

/// MCP 데이터 디렉터리 — docs_core 패키지 루트 기준. 테스트도 같은 상수를
/// 읽는다.
const String kMcpDataOutputPath = '../packages/coui_mcp/data/components';

/// 저장소 루트 — docs_core 패키지 루트 기준. 공개 API 스냅샷이 그 아래에 있다.
const String kRepositoryRootPath = '..';

/// 공개 API 스냅샷을 다시 쓰는 명령 — 스냅샷이 없을 때 알려 준다.
const String kPublicApiUpdateCommand = 'dart run tool/public_api.dart --update';

/// MCP 데이터가 읽는 글을 [root](docs_core 패키지 루트)에서 모은다.
///
/// 페이지와 예제는 스킬이 읽는 것과 같다. 여기에 플랫폼마다 그 배럴의 공개
/// API 스냅샷이 더해진다 — 클래스 이름이 실제로 있는지를 그 파일로 본다.
McpDataSources readMcpDataSources({String root = '.'}) {
  final snapshots = <McpPlatform, String>{};
  for (final platform in McpPlatform.values) {
    final path = mcpSnapshotPath(platform);
    final file = File('$root/$kRepositoryRootPath/$path');
    if (!file.existsSync()) {
      throw FormatException('$path: 공개 API 스냅샷이 없다 — 저장소 루트에서 `$kPublicApiUpdateCommand`.');
    }
    snapshots[platform] = readSampleFile(file);
  }
  return McpDataSources(
    skills: readAgentSkillSources(root: root),
    snapshots: snapshots,
  );
}

/// MCP 데이터를 굽는 명령 — 규칙은 [GeneratedTree] 가 갖는다.
final GeneratedTree kMcpDataTree = GeneratedTree(
  command: kMcpDataCommand,
  outputPath: kMcpDataOutputPath,
  noun: 'MCP 데이터 파일',
  sources: '카탈로그 · 페이지 · 예제 · 공개 API 스냅샷과',
  render: (root) => renderMcpComponentData(readMcpDataSources(root: root)),
);

/// MCP 데이터를 다시 구워 [output] 디렉터리와 견준다. 아무것도 쓰지 않는다.
GeneratedTreeDrift checkMcpData({String root = '.', String? output}) => kMcpDataTree.check(root: root, output: output);

/// 안내서 디렉터리 — docs_core 패키지 루트 기준. 테스트도 같은 상수를 읽는다.
const String kMcpGuidesOutputPath = '../packages/coui_mcp/data/docs';

/// 안내서를 굽는 명령 — 컴포넌트 데이터와 같은 스크립트가 굽는다.
final GeneratedTree kMcpGuidesTree = GeneratedTree(
  command: kMcpDataCommand,
  outputPath: kMcpGuidesOutputPath,
  noun: 'MCP 안내서 파일',
  sources: '카탈로그 · 페이지 · 예제 · 빠른 시작 · 공개 API 스냅샷과',
  render: (root) => renderMcpGuides(readMcpDataSources(root: root)),
);

/// 안내서를 다시 구워 [output] 디렉터리와 견준다. 아무것도 쓰지 않는다.
GeneratedTreeDrift checkMcpGuides({String root = '.', String? output}) =>
    kMcpGuidesTree.check(root: root, output: output);

void main(List<String> args) {
  final data = runMcpData(args, out: stdout, err: stderr);
  // 잘못 부른 것은 한 번만 알린다 — 두 번째도 같은 말을 한다.
  if (data == 64) {
    exitCode = data;
    return;
  }
  final guides = runMcpGuides(args, out: stdout, err: stderr);
  exitCode = data > guides ? data : guides;
}

/// 명령줄 — 종료 코드를 돌려준다.
///
/// [root] 는 docs_core 패키지 루트, [output] 은 MCP 데이터 디렉터리다. 둘 다
/// 테스트가 임시 디렉터리를 넘기려고 있다.
int runMcpData(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
  String? output,
}) => kMcpDataTree.run(args, out: out, err: err, root: root, output: output);

/// 안내서의 명령줄 — 종료 코드를 돌려준다. 인자는 [runMcpData] 와 같다.
int runMcpGuides(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
  String? output,
}) => kMcpGuidesTree.run(args, out: out, err: err, root: root, output: output);
