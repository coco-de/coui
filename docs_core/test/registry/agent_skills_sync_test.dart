@TestOn('vm')
library;

import 'dart:io';

import 'package:docs_core/previews/code_registry.dart';
import 'package:docs_core/previews/flutter_code_registry.dart';
import 'package:docs_core/shared/agent_skills.dart';
import 'package:docs_core/shared/component_catalog.dart';
import 'package:docs_core/shared/docs_navigation.dart';
import 'package:docs_core/shared/llms_txt.dart';
import 'package:test/test.dart';

import '../../tool/gen_agent_skills.dart';

/// 에이전트 스킬(`packages/coui/skills/**`)이 카탈로그 · 페이지 · 예제에서
/// 파생된 그대로인지 게이트한다.
///
/// 왜 테스트인가: 스킬은 코딩 에이전트가 CoUI 코드를 쓰기 전에 읽는 글이다.
/// 손으로 쓴 스킬 26개는 킷에 없는 이름(`PrimaryButton`)을 가르치고 있었다 —
/// 원본이 바뀌어도 사본은 그대로 남았기 때문이다. 그래서 스킬은 생성물이고,
/// 생성기 재실행을 잊으면 이 테스트가 깨진다.
///
/// 스킬이 가리키는 이름이 킷에 있는지는 여기서 보지 않는다 — 레포 루트의
/// `tool/test/doc_fences_test.dart` 가 스킬의 펜스를 공개 API 스냅샷에 견준다.
///
/// 생성기가 읽지 못하는 입력은 추측하지 않고 실패해야 한다 — 건너뛴 컴포넌트는
/// 스킬에서 조용히 빠진다. 뒤쪽 그룹이 그 실패를 하나씩 고정한다.
void main() {
  late final AgentSkillSources sources = readAgentSkillSources();
  late final Map<String, String> files = renderAgentSkills(sources);

  String indexOf(AgentSkill skill) => files['${skill.id}/SKILL.md']!;
  String referenceOf(AgentSkill skill, String slug) => files['${skill.id}/references/$slug.md']!;
  String? sampleOf(AgentSkill skill, String slug, String? variant) => switch (skill) {
    AgentSkill.flutter => kFlutterCodeSnippetRegistry[slug]?.call(variant),
    AgentSkill.web => kCodeSnippetRegistry[slug]?.call(variant),
  };

  group('커밋된 스킬 ≡ 생성 결과', () {
    late final AgentSkillsDrift drift = checkAgentSkills();

    test('내용이 카탈로그 · 페이지 · 예제와 같다', () {
      expect(
        drift.changed,
        isEmpty,
        reason: '카탈로그 · 페이지 · 예제와 다른 스킬 파일이 있다 — `$kAgentSkillsCommand` 로 다시 굽는다',
      );
    });

    test('빠진 파일이 없다', () {
      expect(
        drift.missing,
        isEmpty,
        reason: '아직 만들지 않은 스킬 파일이 있다 — `$kAgentSkillsCommand` 로 굽는다',
      );
    });

    test('굽는 것이 아닌 파일이 없다', () {
      expect(
        drift.stale,
        isEmpty,
        reason:
            '$kAgentSkillsOutputPath 의 파일은 모두 생성물이다. 손으로 쓴 스킬은 두지 않고, '
            '카탈로그에서 빠진 컴포넌트의 레퍼런스는 지운다',
      );
    });

    test('같은 입력이면 같은 바이트다', () {
      expect(renderAgentSkills(readAgentSkillSources()), files);
    });

    test('다른 디렉터리와 견주면 바뀐 · 빠진 · 남은 파일을 가른다', () {
      final output = Directory.systemTemp.createTempSync('agent_skills_test_');
      addTearDown(() => output.deleteSync(recursive: true));
      for (final MapEntry(key: path, value: content) in files.entries) {
        File('${output.path}/$path')
          ..createSync(recursive: true)
          ..writeAsStringSync(content);
      }
      expect(checkAgentSkills(output: output.path).isEmpty, isTrue);

      File('${output.path}/coui-flutter/references/button.md').writeAsStringSync('# Button\n');
      File('${output.path}/coui-web/references/button.md').deleteSync();
      File('${output.path}/coui-button/SKILL.md')
        ..createSync(recursive: true)
        ..writeAsStringSync('---\nname: coui-button\n---\n');
      final drift = checkAgentSkills(output: output.path);

      expect(drift.changed, ['coui-flutter/references/button.md']);
      expect(drift.missing, ['coui-web/references/button.md']);
      expect(drift.stale, ['coui-button/SKILL.md']);
      expect(drift.isEmpty, isFalse);
    });
  });

  group('스킬의 구성', () {
    // Agent Skills 규격: 이름은 소문자 · 숫자 · 하이픈, 64자 이하, 디렉터리
    // 이름과 같다. 설명은 비어 있지 않고 1024자 이하다.
    final skillName = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

    test('스킬은 플랫폼마다 하나고, 그 밖의 디렉터리는 없다', () {
      final directories = {for (final path in files.keys) path.split('/').first};

      expect(directories, {for (final skill in AgentSkill.values) skill.id});
      expect(directories, hasLength(AgentSkill.values.length), reason: '이름이 서로 달라야 한다');
      for (final skill in AgentSkill.values) {
        expect(skillName.hasMatch(skill.id), isTrue, reason: skill.id);
        expect(skill.id.length, lessThanOrEqualTo(64), reason: skill.id);
        // 펜스 검사가 이 대응으로 스킬의 플랫폼을 안다.
        expect(skill.id.replaceAll('-', '_'), skill.package);
      }
    });

    test('frontmatter 의 name 은 디렉터리 이름이고 description 은 YAML 한 줄 값이다', () {
      for (final skill in AgentSkill.values) {
        final lines = indexOf(skill).split('\n');

        expect(lines[0], '---', reason: skill.id);
        expect(lines[1], 'name: ${skill.id}');
        expect(lines[2], startsWith('description: '), reason: skill.id);
        expect(lines[3], '---', reason: skill.id);

        final description = lines[2].substring('description: '.length);
        expect(description, skill.description);
        expect(description.trim(), description, reason: skill.id);
        expect(description, isNotEmpty, reason: skill.id);
        expect(description.length, lessThanOrEqualTo(1024), reason: skill.id);
        // 따옴표 없는 YAML 값은 `: ` 에서 맵이 되고 ` #` 에서 주석이 된다.
        expect(description, isNot(contains(': ')), reason: skill.id);
        expect(description, isNot(endsWith(':')), reason: skill.id);
        expect(description, isNot(contains(' #')), reason: skill.id);
        expect(RegExp(r'^[A-Za-z]').hasMatch(description), isTrue, reason: skill.id);
      }
      expect({for (final skill in AgentSkill.values) skill.description}, hasLength(AgentSkill.values.length));
    });

    test('SKILL.md 는 500줄을 넘지 않는다', () {
      // 색인은 스킬이 켜질 때 통째로 읽힌다. 컴포넌트의 예제는 레퍼런스에 있다.
      for (final skill in AgentSkill.values) {
        expect('\n'.allMatches(indexOf(skill)).length, lessThanOrEqualTo(500), reason: skill.id);
      }
    });

    test('카탈로그의 컴포넌트가 지원 플랫폼마다 색인에 정확히 한 번 링크되고 레퍼런스가 있다', () {
      for (final skill in AgentSkill.values) {
        final expected = <String>{};
        for (final entry in kDocsComponentEntries) {
          if (entry.isDeprecated) continue;
          final path = componentPageContentPath(entry.slug);
          final facts = parseComponentPageFacts(File(path).readAsStringSync(), path: path);
          if (!facts.platforms.contains(skill.platform)) continue;
          expected.add('${skill.id}/references/${entry.slug}.md');

          final link = '](references/${entry.slug}.md)';
          expect(link.allMatches(indexOf(skill)).length, 1, reason: '${skill.id}: ${entry.slug}');
          // 색인의 한 줄이 이름과 쓰임새다 — 에이전트는 이 줄로 컴포넌트를 고른다.
          expect(
            indexOf(skill),
            contains('\n- [${entry.name}](references/${entry.slug}.md): ${entry.llmsSummary}\n'),
            reason: '${skill.id}: ${entry.slug}',
          );
        }

        expect(expected, isNotEmpty, reason: skill.id);
        expect(
          {
            for (final path in files.keys)
              if (path.startsWith('${skill.id}/references/')) path,
          },
          expected,
          reason: skill.id,
        );
        expect(RegExp(r'\]\(references/').allMatches(indexOf(skill)).length, expected.length, reason: skill.id);
      }
    });

    test('색인은 다루는 패키지와 다른 플랫폼의 스킬을 알려 준다', () {
      for (final skill in AgentSkill.values) {
        final index = indexOf(skill);

        expect(index, contains('\n# ${skill.title}\n'), reason: skill.id);
        // `llms.txt` 와 같은 문장이다 — 킷이 무엇이고 스타일을 어떻게 주는지.
        expect(index, contains('\n> $kCouiSummary\n'), reason: skill.id);
        expect(index, contains('\n- $kCouiStyleRule\n'), reason: skill.id);
        expect(index, contains('\n- $kCouiPagesLanguageNote\n'), reason: skill.id);
        expect(index, contains('`${skill.package}`'), reason: skill.id);
        expect(index, contains('`${skill.barrel}`'), reason: skill.id);
        for (final other in AgentSkill.values) {
          if (other == skill) continue;
          expect(index, contains('`${other.id}`'), reason: '${skill.id}: 다른 플랫폼의 코드는 그 스킬이 안다');
          expect(index, isNot(contains(other.barrel)), reason: skill.id);
        }
      }
    });

    test('색인은 시작하기 · 파운데이션 탭의 페이지를 모두 링크한다', () {
      final pages = [
        for (final tab in kDocsNavTabs)
          if (tab.id == 'getting-started' || tab.id == 'foundations') ...tab.pages,
      ];
      expect(pages, isNotEmpty);
      expect(pages.map((page) => page.path), contains(kDocsQuickStartPage.path));

      for (final skill in AgentSkill.values) {
        final guides = indexOf(skill).split('\n## Guides\n').last.split('\n## Components\n').first.trim();

        expect(guides.split('\n'), [
          for (final page in pages)
            switch (page.englishDescription) {
              final note? => '- [${page.englishLabel}]($kDocsSiteOrigin${page.path}): $note',
              null => '- [${page.englishLabel}]($kDocsSiteOrigin${page.path})',
            },
        ], reason: skill.id);
      }
    });

    test('레퍼런스는 카탈로그의 이름 · 영문 요약과 패키지 · 문서 주소를 싣는다', () {
      for (final skill in AgentSkill.values) {
        for (final group in kDocsComponentGroups) {
          for (final entry in group.items) {
            final reference = files['${skill.id}/references/${entry.slug}.md'];
            if (reference == null) continue;

            expect(reference, startsWith('# ${entry.name}\n\n${entry.llmsSummary}\n\n'), reason: entry.slug);
            expect(reference, contains('\n- Package: `${skill.package}`\n'), reason: entry.slug);
            expect(reference, contains('\n- Group: ${group.title}\n'), reason: entry.slug);
            expect(
              reference,
              contains('\n- Documentation: $kDocsSiteOrigin/components/${entry.slug}\n'),
              reason: entry.slug,
            );
          }
        }
      }
    });

    test('색인은 카탈로그의 그룹마다 그 컴포넌트를 카탈로그 순서대로 싣는다', () {
      final link = RegExp(r'^- \[[^\]]+\]\(references/([^)]+)\.md\)');
      for (final skill in AgentSkill.values) {
        final sections = indexOf(skill).split('\n## Components\n').last.split('\n### ').skip(1);
        bool carried(DocsComponentEntry entry) => files.containsKey('${skill.id}/references/${entry.slug}.md');

        // 그룹마다 제목 다음에 그 컴포넌트의 slug.
        expect(
          [
            for (final section in sections)
              [
                section.split('\n').first,
                for (final line in section.split('\n'))
                  if (link.firstMatch(line) case final match?) match[1]!,
              ],
          ],
          [
            for (final group in kDocsComponentGroups)
              if (group.items.any(carried))
                [
                  group.title,
                  for (final entry in group.items)
                    if (carried(entry)) entry.slug,
                ],
          ],
          reason: skill.id,
        );
      }
    });

    test('기본 예제가 맨 앞에 있고, 플랫폼의 import 다음에 생성된 코드 샘플 그대로다', () {
      for (final skill in AgentSkill.values) {
        for (final entry in kDocsComponentEntries) {
          final reference = files['${skill.id}/references/${entry.slug}.md'];
          if (reference == null) continue;
          final first = _examplesIn(reference).first;
          final sample = sampleOf(skill, entry.slug, null)!;

          expect(first.heading, startsWith('Default'), reason: '${skill.id}: ${entry.slug}');
          expect(first.code, endsWith('\n\n$sample'), reason: '${skill.id}: ${entry.slug}');
          final imports = first.code.substring(0, first.code.length - sample.length).trim().split('\n');
          expect(imports, contains("import '${skill.barrel}';"), reason: '${skill.id}: ${entry.slug}');
          expect(imports, everyElement(startsWith('import ')), reason: '${skill.id}: ${entry.slug}');
        }
      }
    });

    test('레지스트리의 변형마다 그 예제가 실린다', () {
      final leftOut = <String>[];
      var carried = 0;
      for (final skill in AgentSkill.values) {
        for (final MapEntry(key: slug, value: arms) in sources.examples[skill]!.entries) {
          final reference = files['${skill.id}/references/$slug.md'];
          if (reference == null) continue;
          final shown = _examplesIn(reference);
          for (final variant in arms.expand((arm) => arm.variants).nonNulls) {
            final found = shown.where((example) => example.variants.contains(variant)).toList();
            if (found.isEmpty) {
              leftOut.add('${skill.platform} $slug/$variant');
              continue;
            }
            carried++;
            expect(found, hasLength(1), reason: '${skill.id}: $slug/$variant');
            expect(found.single.code, endsWith(sampleOf(skill, slug, variant)!), reason: '${skill.id}: $slug/$variant');
          }
        }
      }

      // 렌더러는 문서의 코드를 import 하는 예제를 뺀다 — 독자가 붙여 넣어도
      // 컴파일되지 않는다. 지금은 그런 변형이 없다. 여기서 이름이 나오면 그
      // 예제를 혼자 서게 고치거나, 스킬에서 빠져도 되는지 확인하고 이 기대값에
      // 적는다. 조용히 빠지게 두지 않는다.
      expect(leftOut, isEmpty);
      expect(carried, greaterThan(0));
    });

    test('계산되는 샘플은 예제가 아니라 싣지 않는다', () {
      // `mockup/inspector` 의 샘플은 예제 파일이 아니라 조작부가 계산한
      // 문자열이다. 읽는 쪽이 예제로 넘기지 않는다.
      for (final skill in AgentSkill.values) {
        final variants = {for (final arm in sources.examples[skill]!['mockup']!) ...arm.variants};

        expect(variants, isNot(contains('inspector')), reason: skill.id);
        expect(sampleOf(skill, 'mockup', 'inspector'), isNotNull, reason: skill.id);
        expect(referenceOf(skill, 'mockup'), isNot(contains('`inspector`')), reason: skill.id);
      }
    });

    test('deprecated 컴포넌트는 색인에도 레퍼런스에도 관련 목록에도 없다', () {
      // 새 코드가 쓰지 말아야 할 것을 예제로 보여 주지 않는다. 지금 카탈로그에는
      // deprecated 가 없어, 상태를 넘겨서 규칙을 고정한다.
      const slug = 'toggle';
      final links = ['](references/$slug.md)', ']($slug.md)'];
      bool linked(String content) => links.any(content.contains);

      expect(files.entries.where((file) => linked(file.value)).length, greaterThan(AgentSkill.values.length));

      final without = renderAgentSkills(sources, isDeprecated: (entry) => entry.slug == slug);

      expect(
        files.keys.toSet().difference(without.keys.toSet()),
        {for (final skill in AgentSkill.values) '${skill.id}/references/$slug.md'},
      );
      expect(without.keys.toSet().difference(files.keys.toSet()), isEmpty);
      expect([
        for (final file in without.entries)
          if (linked(file.value)) file.key,
      ], isEmpty);
      // 다른 컴포넌트는 그대로다 — 관련 목록에서 그 이름만 빠진다.
      expect(without['coui-flutter/references/badge.md'], files['coui-flutter/references/badge.md']);
      expect(
        without['coui-flutter/references/checkbox.md'],
        files['coui-flutter/references/checkbox.md']!.replaceFirst(RegExp(r'\[Toggle\]\(toggle\.md\),? ?'), ''),
      );
    });

    test('스킬 안의 링크는 같은 스킬의 파일을 가리킨다', () {
      final relative = RegExp(r'\]\(([^)#:]+\.md)\)');
      for (final MapEntry(key: path, value: content) in files.entries) {
        final directory = path.substring(0, path.lastIndexOf('/'));
        for (final match in relative.allMatches(_proseOf(content))) {
          expect(files, contains('$directory/${match[1]}'), reason: '$path → ${match[1]}');
        }
      }
    });

    test('빠른 시작 페이지의 코드가 그 플랫폼의 스킬에 그대로 실린다', () {
      final snippets = parseSetupSnippets(sources.quickStart, path: kQuickStartContentPath);
      for (final skill in AgentSkill.values) {
        final own = [
          for (final snippet in snippets)
            if (snippet.platform == null || snippet.platform == skill.platform) snippet,
        ];
        final setup = indexOf(skill).split('\n## Setup\n').last.split('\n## Guides\n').first;

        expect(own.where((snippet) => snippet.platform == skill.platform), isNotEmpty, reason: skill.id);
        expect(
          [for (final block in _blocksIn(setup)) '${block.language}\n${block.code}'],
          [for (final snippet in own) '${snippet.language}\n${snippet.code}'],
          reason: skill.id,
        );
        // 설치 명령이 이 패키지를 부른다. 명령의 모양은 페이지가 정한다.
        expect(setup, contains(skill.package), reason: '${skill.id}: 설치 명령');
        expect(setup, contains('($kDocsSiteOrigin${kDocsQuickStartPage.path})'), reason: skill.id);
        for (final other in AgentSkill.values) {
          if (other != skill) expect(setup, isNot(contains(other.package)), reason: skill.id);
        }
      }
    });

    test('생성된 글은 영문이다 — 코드 밖에 한글이 없다', () {
      final hangul = RegExp('[가-힣ㄱ-ㆎ]');
      final offending = [
        for (final MapEntry(key: path, value: content) in files.entries)
          for (final line in _proseOf(content).split('\n'))
            if (hangul.hasMatch(line)) '$path: $line',
      ];

      expect(
        offending,
        isEmpty,
        reason:
            '스킬의 글에 한글이 섞였다. 컴포넌트면 카탈로그 엔트리의 `englishDescription`, '
            '가이드면 `englishLabel` 을 영문으로 채운다. 코드 안의 주석과 문자열은 예제 그대로 둔다',
      );
    });

    test('코드 블록이 모두 닫힌다', () {
      for (final MapEntry(key: path, value: content) in files.entries) {
        expect(() => _blocksIn(content), returnsNormally, reason: path);
        expect(_blocksIn(content), isNotEmpty, reason: path);
      }
    });
  });

  // 실패 메시지는 명령을 알려 주고, 그 밖의 설명은 기여자 가이드에 있다.
  // 명령이나 파일이 옮겨지면 가이드가 없는 곳을 가리키게 된다.
  test('기여자 가이드가 생성 명령과 이 테스트를 적는다', () {
    final guide = File('../docs/contributing/agent-skills.md');

    expect(guide.existsSync(), isTrue);
    final text = guide.readAsStringSync();
    expect(text, contains('dart run tool/gen_agent_skills.dart'));
    expect(kAgentSkillsCommand, endsWith('dart run tool/gen_agent_skills.dart'));
    expect(text, contains('test/registry/agent_skills_sync_test.dart'));
    expect(text, contains(kAgentSkillsOutputPath.substring('../'.length)));
  });

  group('임시 루트에서 읽고 쓴다', () {
    // 저장소의 파일을 건드리지 않게, 생성기가 읽는 입력을 임시 루트로 옮겨 놓고
    // 스킬도 그 안에 쓴다.
    late final Directory root;
    late final String output;

    ({int code, String out, String err}) run(List<String> args, {String? from}) {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = runAgentSkills(args, out: out, err: err, root: from ?? root.path, output: output);
      return (code: code, out: out.toString(), err: err.toString());
    }

    setUpAll(() {
      root = Directory.systemTemp.createTempSync('agent_skills_cli_');
      output = '${root.path}/skills';
      _copyTree('lib/previews', '${root.path}/lib/previews');
      _copyTree(kComponentPagesPath, '${root.path}/$kComponentPagesPath');
      File(kQuickStartContentPath).copySync('${root.path}/$kQuickStartContentPath');
    });
    tearDownAll(() => root.deleteSync(recursive: true));
    setUp(() {
      final skills = Directory(output);
      if (skills.existsSync()) skills.deleteSync(recursive: true);
    });

    test('레지스트리의 한 팔이 받는 이름을 모두 읽는다', () {
      // `'chain' || 'linked' => …` 같은 팔이다. 지금 레지스트리에는 없어, 옮겨 온
      // 레지스트리를 고쳐서 읽는다.
      final registry = File('${root.path}/lib/previews/flutter_registry.dart');
      final original = registry.readAsStringSync();
      addTearDown(() => registry.writeAsStringSync(original));
      const arm = "'chain' => const BadgeChainExample(),";
      expect(arm.allMatches(original).length, 1);
      registry.writeAsStringSync(original.replaceFirst(arm, "'chain' || 'linked' => const BadgeChainExample(),"));

      final read = readAgentSkillSources(root: root.path);
      final reference = renderAgentSkills(read)['coui-flutter/references/badge.md']!;

      expect(
        [for (final example in read.examples[AgentSkill.flutter]!['badge']!) example.variants],
        [
          for (final example in sources.examples[AgentSkill.flutter]!['badge']!)
            example.variants.contains('chain') ? ['chain', 'linked'] : example.variants,
        ],
      );
      expect([for (final example in _examplesIn(reference)) example.heading], contains('`chain`, `linked`'));
      expect(reference.replaceFirst('### `chain`, `linked`', '### `chain`'), referenceOf(AgentSkill.flutter, 'badge'));
    });

    test('모르는 인자와 다른 디렉터리는 64 로 끝난다', () {
      final unknown = run(['--check', '--fix']);
      final elsewhere = run(const [], from: '${root.path}/lib');

      expect(unknown.code, 64);
      expect(unknown.err, allOf(contains('알 수 없는 인자: --fix'), contains('$kAgentSkillsCommand [--check]')));
      expect(elsewhere.code, 64);
      expect(elsewhere.err, contains('docs_core 디렉터리에서 실행한다 — $kAgentSkillsCommand'));
      expect(Directory(output).existsSync(), isFalse);
    });

    test('--check 는 없는 파일을 알리기만 하고, 인자 없이 부르면 쓴다', () {
      final check = run(['--check']);

      expect(check.code, 1);
      expect(check.out, isEmpty);
      expect(check.err.split('\n'), [
        for (final path in files.keys.toList()..sort()) '❌ $output/$path — 카탈로그 · 페이지 · 예제와 다르다',
        '`$kAgentSkillsCommand` 로 다시 굽는다.',
        '',
      ]);
      expect(Directory(output).existsSync(), isFalse, reason: '--check 는 쓰지 않는다');

      final write = run(const []);

      expect(write.code, 0);
      expect(write.out, '✅ 스킬 파일 ${files.length}개 중 ${files.length}개를 다시 썼다.\n');
      expect(write.err, isEmpty);
      expect(_treeOf(output), files);

      final again = run(['--check']);

      expect(again.code, 0);
      expect(again.out, '✅ 스킬 파일 ${files.length}개가 카탈로그 · 페이지 · 예제와 같다.\n');
      expect(again.err, isEmpty);
      expect(run(const []).out, '✅ 스킬 파일 ${files.length}개 중 0개를 다시 썼다.\n');
    });

    test('바뀐 · 빠진 파일을 다시 쓰고, 굽는 것이 아닌 파일은 지우지 않는다', () {
      run(const []);
      final changed = File('$output/coui-flutter/references/button.md')..writeAsStringSync('# Button\n');
      final missing = File('$output/coui-web/references/button.md')..deleteSync();
      final stale = File('$output/coui-button/SKILL.md')
        ..createSync(recursive: true)
        ..writeAsStringSync('---\nname: coui-button\n---\n');
      // 탐색기가 남기는 파일 — 글이 아니라 UTF-8 로 읽히지 않는다.
      final hidden = File('$output/coui-web/.DS_Store')..writeAsBytesSync(const [0, 0xff, 0xfe]);
      final staleLine = '❌ $output/coui-button/SKILL.md — 굽는 것이 아닌 파일이다. 지워라';

      final check = run(['--check']);

      expect(check.code, 1);
      expect(check.out, isEmpty);
      expect(check.err.split('\n'), [
        staleLine,
        '❌ $output/coui-flutter/references/button.md — 카탈로그 · 페이지 · 예제와 다르다',
        '❌ $output/coui-web/references/button.md — 카탈로그 · 페이지 · 예제와 다르다',
        '`$kAgentSkillsCommand` 로 다시 굽는다.',
        '',
      ]);
      expect(changed.readAsStringSync(), '# Button\n', reason: '--check 는 쓰지 않는다');
      expect(missing.existsSync(), isFalse, reason: '--check 는 쓰지 않는다');

      final write = run(const []);

      expect(write.code, 1, reason: '굽는 것이 아닌 파일이 남아 있다');
      expect(write.out, '✅ 스킬 파일 ${files.length}개 중 2개를 다시 썼다.\n');
      expect(write.err, '$staleLine\n');
      expect(changed.readAsStringSync(), files['coui-flutter/references/button.md']);
      expect(missing.readAsStringSync(), files['coui-web/references/button.md']);
      expect(stale.existsSync(), isTrue, reason: '지우는 것은 사람이 한다');
      expect(hidden.existsSync(), isTrue);

      // 다시 구워도 남는 파일뿐이면 다시 구우라고 하지 않는다.
      final staleOnly = run(['--check']);

      expect(staleOnly.code, 1);
      expect(staleOnly.err, '$staleLine\n');

      stale.deleteSync();

      expect(run(['--check']).code, 0, reason: '이름이 `.` 으로 시작하는 파일은 보지 않는다');
      expect(run(const []).code, 0);
    });

    test('읽을 수 없는 입력은 2 로 끝나고 아무것도 쓰지 않는다', () {
      final page = File('${root.path}/${componentPageContentPath('button')}');
      final original = page.readAsStringSync();
      addTearDown(() => page.writeAsStringSync(original));
      page.writeAsStringSync(original.replaceFirst(RegExp(r'^platforms:.*\n', multiLine: true), ''));
      expect(page.readAsStringSync(), isNot(original));

      for (final args in [
        const <String>[],
        const ['--check'],
      ]) {
        final result = run(args);

        expect(result.code, 2, reason: '$args');
        expect(result.err, '❌ ${componentPageContentPath('button')}: frontmatter 에 `platforms` 가 없다.\n');
        expect(result.out, isEmpty);
      }
      expect(Directory(output).existsSync(), isFalse);
    });
  });

  group('parseSetupSnippets', () {
    List<String> read(String markdown) => [
      for (final snippet in parseSetupSnippets(markdown, path: 'page.md'))
        '${snippet.platform ?? '-'} ${snippet.language} ${snippet.title ?? '-'} ${snippet.code}',
    ];

    test('탭 안의 블록은 그 플랫폼의 것이고 밖의 블록은 모두의 것이다', () {
      expect(
        read('''
```yaml
shared: true
```

<Tabs>
  <TabItem label="Flutter" value="flutter">

<Steps>
  <Step title="하나">

```bash
flutter pub add coui_flutter
```

  </Step>
</Steps>

  </TabItem>
  <TabItem label="Jaspr Web" value="web">

~~~bash
dart pub add coui_web
~~~

  </TabItem>
</Tabs>

```dart
after();
```
'''),
        [
          '- yaml - shared: true',
          'flutter bash - flutter pub add coui_flutter',
          'web bash - dart pub add coui_web',
          '- dart - after();',
        ],
      );
    });

    test('<Code> 블록은 language 와 title 을 읽고, 그 안의 줄은 코드다', () {
      expect(
        read('''
<TabItem value='web' label="Jaspr Web">

<Code title="app.dart" language="dart">
final a = <String>[];

```not a fence```
</Code>

   <Code>
plain
   </Code>

</TabItem>
'''),
        [
          'web dart app.dart final a = <String>[];\n\n```not a fence```',
          'web  - plain',
        ],
      );
    });

    test('플랫폼이 아닌 탭은 탭 밖과 같다', () {
      expect(
        read('''
<TabItem label="pub" value="pub">

```bash
dart pub get
```

</TabItem>
'''),
        ['- bash - dart pub get'],
      );
    });

    test('펜스는 같은 글자로 그만큼 길게 닫고, 언어는 첫 낱말이다', () {
      expect(
        read('````dart title="a.dart"\n```\ninner\n```\n````\n\n~~~\n```\n~~~~\n'),
        ['- dart - ```\ninner\n```', '-  - ```'],
      );
    });

    test('줄 끝이 CRLF 여도 같게 읽는다', () {
      const markdown = '<TabItem value="web">\n\n```bash\ndart pub add coui_web\n```\n\n</TabItem>\n';

      expect(read(markdown), ['web bash - dart pub add coui_web']);
      expect(read(markdown.replaceAll('\n', '\r\n')), read(markdown));
    });

    test('닫히지 않는 블록은 실패한다', () {
      for (final markdown in ['text\n\n```dart\nopen();\n', '<Code language="dart">\nopen();\n```\n']) {
        expect(
          () => parseSetupSnippets(markdown, path: 'page.md'),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              allOf(startsWith('page.md:'), contains('닫히지 않는다')),
            ),
          ),
          reason: markdown,
        );
      }
    });
  });

  // 아래 그룹들은 저장소의 입력을 한 군데만 바꿔 규칙을 하나씩 고정한다. 지금의
  // 입력으로는 드러나지 않는 규칙이 많다 — 모든 컴포넌트가 두 플랫폼을 지원하고,
  // 문서의 코드를 import 하는 예제가 없다.
  const slug = 'button';
  final path = componentPageContentPath(slug);

  /// 저장소의 입력에서 [pages] 의 페이지와 [examples] 의 예제, [quickStart] 만
  /// 바꾼 것. 값이 `null` 이면 그 항목을 뺀다.
  AgentSkillSources edited({
    Map<String, String?> pages = const {},
    Map<(AgentSkill, String), List<SkillExample>?> examples = const {},
    String? quickStart,
  }) => AgentSkillSources(
    pages: {
      for (final MapEntry(key: other, value: text) in sources.pages.entries)
        if (!pages.containsKey(other)) other: text,
      for (final MapEntry(key: other, value: text) in pages.entries) other: ?text,
    },
    examples: {
      for (final MapEntry(key: skill, value: components) in sources.examples.entries)
        skill: {
          for (final MapEntry(key: other, value: arms) in components.entries)
            if (!examples.containsKey((skill, other))) other: arms,
          for (final MapEntry(key: (owner, other), value: arms) in examples.entries)
            if (owner == skill) other: ?arms,
        },
    },
    quickStart: quickStart ?? sources.quickStart,
  );

  AgentSkillSources withPage(String? page) => edited(pages: {slug: page});
  AgentSkillSources withExamples(AgentSkill skill, List<SkillExample> arms) => edited(examples: {(skill, slug): arms});
  AgentSkillSources withQuickStart(String markdown) => edited(quickStart: markdown);

  String frontmatter(String fields, {String title = 'Button'}) => '---\ntitle: $title\n$fields\n---\n\n# $title\n';

  Matcher failsWith(String where, String what) => throwsA(
    isA<FormatException>().having((error) => error.message, 'message', allOf(startsWith(where), contains(what))),
  );

  group('페이지가 정하는 것', () {
    test('한 플랫폼만 지원하는 컴포넌트는 그 스킬에만 있고, 다른 스킬은 그리로 링크하지 않는다', () {
      final rendered = renderAgentSkills(
        edited(
          pages: {
            'toggle': frontmatter('platforms: [flutter]', title: 'Toggle'),
            'checkbox': frontmatter(
              'platforms: [flutter, web]\nrelated: [toggle, checkbox, radio-group]',
              title: 'Checkbox',
            ),
          },
          examples: {(AgentSkill.web, 'toggle'): null},
        ),
      );

      expect(rendered.keys.toSet().difference(files.keys.toSet()), isEmpty);
      expect(files.keys.toSet().difference(rendered.keys.toSet()), {'coui-web/references/toggle.md'});
      expect('](references/toggle.md)'.allMatches(rendered['coui-flutter/SKILL.md']!).length, 1);
      expect(rendered['coui-web/SKILL.md'], isNot(contains('toggle.md')));
      // 관련 목록은 페이지에 적힌 순서다. 자기 자신과, 그 스킬에 레퍼런스가 없는
      // 컴포넌트는 링크하지 않는다.
      expect(
        rendered['coui-flutter/references/checkbox.md'],
        contains('\n- Related: [Toggle](toggle.md), [RadioGroup](radio-group.md)\n'),
      );
      expect(rendered['coui-web/references/checkbox.md'], contains('\n- Related: [RadioGroup](radio-group.md)\n'));
      expect([
        for (final MapEntry(key: file, value: content) in rendered.entries)
          if (file.startsWith('coui-web/') && content.contains('toggle.md')) file,
      ], isEmpty);
    });

    test('링크할 관련 컴포넌트가 없으면 그 줄이 없다', () {
      for (final related in ['', '\nrelated: []', '\nrelated: [checkbox]']) {
        final rendered = renderAgentSkills(
          edited(pages: {'checkbox': frontmatter('platforms: [flutter, web]$related', title: 'Checkbox')}),
        );

        expect(rendered['coui-web/references/checkbox.md'], isNot(contains('Related')), reason: related);
        expect(
          rendered['coui-web/references/checkbox.md'],
          contains('\n- Documentation: $kDocsSiteOrigin/components/checkbox\n\n## Examples\n'),
          reason: related,
        );
      }
    });

    test('줄 끝이 CRLF 인 입력도 같은 바이트를 낸다', () {
      String crlf(String text) => text.replaceAll('\n', '\r\n');

      expect(
        renderAgentSkills(
          AgentSkillSources(
            pages: {for (final MapEntry(key: other, value: text) in sources.pages.entries) other: crlf(text)},
            examples: sources.examples,
            quickStart: crlf(sources.quickStart),
          ),
        ),
        files,
      );
    });
  });

  group('설치 코드를 싣는 규칙', () {
    const page = '''
```bash
dart --version
```

<Tabs>
<TabItem label="Flutter" value="flutter">

<Code language="dart" title="main.dart">
void main() => runApp(const App());
</Code>

</TabItem>
<TabItem label="Jaspr Web" value="web">

```dart title="ignored"
const fence = '```';
```

</TabItem>
</Tabs>

```
plain
```
''';

    String setupOf(AgentSkill skill) {
      final index = renderAgentSkills(withQuickStart(page))['${skill.id}/SKILL.md']!;
      return index.split('\n## Setup\n').last.split('\n## Guides\n').first;
    }

    test('탭 밖의 코드는 두 스킬에, 탭 안의 코드는 그 스킬에만, 페이지의 순서대로 싣는다', () {
      expect(
        setupOf(AgentSkill.flutter),
        endsWith('''
in the order of its steps.

```bash
dart --version
```

`main.dart`

```dart
void main() => runApp(const App());
```

```
plain
```
'''),
      );
    });

    test('코드 안의 백틱보다 긴 펜스로 감싸고, 펜스의 언어만 옮긴다', () {
      expect(
        setupOf(AgentSkill.web),
        endsWith('''
in the order of its steps.

```bash
dart --version
```

````dart
const fence = '```';
````

```
plain
```
'''),
      );
    });
  });

  group('읽지 못하는 입력은 추측하지 않고 실패한다', () {
    test('페이지의 frontmatter', () {
      final cases = {
        '# Button\n': 'frontmatter 가 없다',
        frontmatter('related: [toggle]'): '`platforms` 가 없다',
        frontmatter('platforms: flutter, web'): '`[a, b]` 꼴 한 줄이어야 한다',
        frontmatter('platforms: []'): '`platforms` 가 비어 있다',
        frontmatter('platforms: [flutter, ios]'): '`ios` 은 모르는 플랫폼이다',
        frontmatter('platforms: [web, web]'): '`web` 이 두 번 있다',
        frontmatter('platforms: [flutter, web]\nrelated: toggle'): '`[a, b]` 꼴 한 줄이어야 한다',
        frontmatter('platforms: [flutter, web]\nrelated: [no-such-component]'): '`no-such-component` 는 카탈로그에 없는',
      };
      for (final MapEntry(key: page, value: message) in cases.entries) {
        expect(() => renderAgentSkills(withPage(page)), failsWith('$path:', message), reason: message);
      }
    });

    test('페이지가 없는 카탈로그 컴포넌트', () {
      expect(() => renderAgentSkills(withPage(null)), failsWith('$path:', '페이지가 없다'));
    });

    test('플랫폼을 지원한다는데 예제가 없는 컴포넌트', () {
      expect(
        () => renderAgentSkills(withExamples(AgentSkill.web, const [])),
        failsWith('$path:', '`web` 이 있는데 그 플랫폼의 예제가 없다'),
      );
    });

    test('페이지가 적지 않은 플랫폼에 예제가 있는 컴포넌트', () {
      expect(
        () => renderAgentSkills(withPage(frontmatter('platforms: [flutter]'))),
        failsWith('$path:', '`platforms` 에 `web` 이 없는데 그 플랫폼의 예제가 있다'),
      );
    });

    test('기본 예제가 없거나 둘인 컴포넌트', () {
      final arms = sources.examples[AgentSkill.flutter]![slug]!;
      final fallback = arms.singleWhere((arm) => arm.variants.contains(null));

      expect(
        () => renderAgentSkills(withExamples(AgentSkill.flutter, [...arms.where((arm) => arm != fallback)])),
        failsWith('$slug (flutter):', '기본 예제는 정확히 하나여야 한다'),
      );
      expect(
        () => renderAgentSkills(withExamples(AgentSkill.flutter, [...arms, fallback])),
        failsWith('$slug (flutter):', '기본 예제는 정확히 하나여야 한다'),
      );
    });

    test('문서의 코드를 import 하는 기본 예제', () {
      for (final uri in ['package:docs_core/shared/countdown_units_sample.dart', '../helper.dart', 'helper.dart']) {
        final arms = [
          SkillExample(
            variants: const [null],
            file: 'button/button_default_example.dart',
            imports: [
              SkillImport(uri: AgentSkill.flutter.barrel, directive: "import '${AgentSkill.flutter.barrel}';"),
              SkillImport(uri: uri, directive: "import '$uri';"),
            ],
            code: 'class ButtonDefaultExample {}',
          ),
        ];

        expect(
          () => renderAgentSkills(withExamples(AgentSkill.flutter, arms)),
          failsWith('$slug (flutter):', '문서의 코드를 import 한다 — $uri'),
          reason: uri,
        );
      }
    });

    test('플랫폼 탭에 코드가 없는 빠른 시작 페이지', () {
      const onlyFlutter = '''
<TabItem label="Flutter" value="flutter">

```bash
flutter pub add coui_flutter
```

</TabItem>

```dart
shared();
```
''';

      expect(
        () => renderAgentSkills(withQuickStart(onlyFlutter)),
        failsWith('$kQuickStartContentPath:', '`<TabItem value="web">` 안에 코드가 없다'),
      );
      expect(
        () => renderAgentSkills(withQuickStart('```dart\nopen();\n')),
        failsWith('$kQuickStartContentPath:1:', '닫히지 않는다'),
      );
    });
  });

  group('예제를 묶는 규칙', () {
    SkillExample example(
      String? variant,
      String name, {
      List<String> imports = const [],
      List<String> also = const [],
    }) => SkillExample(
      variants: [variant, ...also],
      file: 'button/button_${name}_example.dart',
      imports: [
        SkillImport(uri: AgentSkill.web.barrel, directive: "import '${AgentSkill.web.barrel}';"),
        for (final uri in imports) SkillImport(uri: uri, directive: "import '$uri' as extra;"),
      ],
      code: 'class Button${name[0].toUpperCase()}${name.substring(1)}Example {}',
    );

    List<({String heading, List<String> variants, String code})> render(List<SkillExample> arms) =>
        _examplesIn(renderAgentSkills(withExamples(AgentSkill.web, arms))['coui-web/references/$slug.md']!);

    test('같은 파일을 가리키는 변형은 예제 하나고, 기본 예제가 맨 앞이다', () {
      final shown = render([
        example('chain', 'chain'),
        example('primary', 'primary'),
        example('solid', 'primary'),
        example('ghost', 'ghost'),
        example('plain', 'ghost'),
        example(null, 'primary'),
      ]);

      expect(
        [for (final item in shown) item.heading],
        ['Default (`primary`, `solid`)', '`chain`', '`ghost`, `plain`'],
      );
      expect(shown.first.code, "import 'package:coui_web/coui_web.dart';\n\nclass ButtonPrimaryExample {}");
    });

    test('한 팔이 받는 이름은 모두 그 예제의 이름이다', () {
      // 레지스트리의 `'solid' || 'filled' => …` 팔이다. 지금 레지스트리에는
      // 그런 팔이 없어 만든 입력으로 고정한다.
      final shown = render([
        example('solid', 'solid', also: ['filled']),
        example('tonal', 'solid'),
        example(null, 'default'),
      ]);

      expect([for (final item in shown) item.heading], ['Default', '`solid`, `filled`, `tonal`']);
    });

    test('이름 없는 기본 예제의 제목은 Default 다', () {
      final shown = render([example('chain', 'chain'), example(null, 'default')]);

      expect([for (final item in shown) item.heading], ['Default', '`chain`']);
    });

    test('SDK 와 다른 패키지의 import 는 그대로 싣고, 문서의 코드를 쓰는 예제는 뺀다', () {
      final shown = render([
        example('typed', 'typed', imports: ['dart:typed_data']),
        example('dom', 'dom', imports: ['package:jaspr/dom.dart']),
        example('units', 'units', imports: ['package:docs_core/shared/countdown_units_sample.dart']),
        example('local', 'local', imports: ['../../helper.dart']),
        example(null, 'default'),
      ]);

      expect([for (final item in shown) item.heading], ['Default', '`typed`', '`dom`']);
      expect(
        shown[1].code,
        "import 'package:coui_web/coui_web.dart';\nimport 'dart:typed_data' as extra;\n\nclass ButtonTypedExample {}",
      );
    });

    test('코드 안의 백틱보다 긴 펜스로 감싼다', () {
      final arms = [
        const SkillExample(
          variants: [null],
          file: 'button/button_default_example.dart',
          code: "const a = '''\n```dart\nb\n```\n''';",
        ),
      ];
      final reference = renderAgentSkills(withExamples(AgentSkill.web, arms))['coui-web/references/$slug.md']!;

      expect(reference, contains("\n````dart\nconst a = '''\n```dart\nb\n```\n''';\n````\n"));
      expect(_examplesIn(reference).single.code, "const a = '''\n```dart\nb\n```\n''';");
    });
  });
}

/// [from] 아래의 파일을 [to] 아래 같은 자리로 복사한다.
void _copyTree(String from, String to) {
  for (final entity in Directory(from).listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final target = File('$to/${entity.path.substring(from.length + 1)}');
    target.parent.createSync(recursive: true);
    entity.copySync(target.path);
  }
}

/// [directory] 아래의 파일 — 그 디렉터리 기준 경로마다 그 내용.
Map<String, String> _treeOf(String directory) => {
  for (final entity in Directory(directory).listSync(recursive: true, followLinks: false))
    if (entity is File) entity.path.substring(directory.length + 1).replaceAll(r'\', '/'): entity.readAsStringSync(),
};

/// [markdown] 의 코드 블록 — 여는 펜스의 언어와 그 안의 글. 닫히지 않는 펜스는
/// [StateError] 다.
List<({String language, String code, int line})> _blocksIn(String markdown) {
  final lines = markdown.split('\n');
  final blocks = <({String language, String code, int line})>[];
  final open = RegExp(r'^(`{3,})([^`]*)$');
  var index = 0;
  while (index < lines.length) {
    final match = open.firstMatch(lines[index]);
    if (match == null) {
      index++;
      continue;
    }
    final close = RegExp('^`{${match[1]!.length},}\$');
    var end = index + 1;
    while (end < lines.length && !close.hasMatch(lines[end])) {
      end++;
    }
    if (end == lines.length) throw StateError('${index + 1}번째 줄의 펜스가 닫히지 않는다');
    blocks.add((language: match[2]!.trim(), code: lines.sublist(index + 1, end).join('\n'), line: index));
    index = end + 1;
  }
  return blocks;
}

/// [markdown] 에서 코드 블록을 뺀 글.
String _proseOf(String markdown) {
  final lines = markdown.split('\n');
  final code = <int>{};
  for (final block in _blocksIn(markdown)) {
    for (var line = block.line; line <= block.line + '\n'.allMatches(block.code).length + 2; line++) {
      code.add(line);
    }
  }
  return [
    for (var index = 0; index < lines.length; index++)
      if (!code.contains(index)) lines[index],
  ].join('\n');
}

/// 레퍼런스 [reference] 의 예제 — 제목(`### …`)과 그 아래 펜스의 글.
List<({String heading, List<String> variants, String code})> _examplesIn(String reference) {
  final lines = reference.split('\n');
  final variant = RegExp('`([^`]+)`');
  return [
    for (final block in _blocksIn(reference))
      (
        heading: lines[block.line - 2].substring('### '.length),
        variants: [for (final match in variant.allMatches(lines[block.line - 2])) match[1]!],
        code: block.code,
      ),
  ];
}
