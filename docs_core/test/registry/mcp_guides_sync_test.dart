@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/shared/agent_skills.dart';
import 'package:docs_core/shared/component_catalog.dart';
import 'package:docs_core/shared/mcp_component_data.dart';
import 'package:docs_core/shared/mcp_guides.dart';
import 'package:test/test.dart';

import '../../tool/gen_mcp_data.dart';
import '../../tool/generated_tree.dart';

/// MCP 서버가 통째로 내주는 안내서 셋과 화면 패턴의 표
/// (`packages/coui_mcp/data/docs/**`)가
/// 카탈로그 · 페이지 · 예제 · 빠른 시작 · 공개 API 스냅샷에서 파생된 그대로인지
/// 게이트한다.
///
/// 왜 테스트인가: 그 셋은 손으로 쓴 사본이었고, `PrimaryButton` 처럼 킷이
/// 내보내지 않는 이름을 가르쳤다. 그래서 안내서는 생성물이고, 생성기 재실행을 잊으면 이 테스트가
/// 깨진다.
///
/// 안내서의 코드가 킷이 내보내는 이름만 쓰는지는 여기서 보지 않는다 — 저장소
/// 루트의 `tool/doc_fences.dart` 가 그 파일을 직접 읽는다.
void main() {
  late final McpDataSources sources = readMcpDataSources();
  late final Map<String, String> guides = renderMcpGuides(sources);
  late final List<McpComponent> components = buildMcpComponents(sources);
  late final String llmGuide = guides[kMcpLlmGuidePath]!;
  late final String quickReference = guides[kMcpQuickReferencePath]!;
  late final String commonPatterns = guides[kMcpCommonPatternsPath]!;

  McpDataSources edited({
    Map<String, String>? pages,
    Map<AgentSkill, Map<String, List<SkillExample>>>? examples,
    String? quickStart,
  }) => McpDataSources(
    skills: AgentSkillSources(
      pages: {...sources.skills.pages, ...?pages},
      examples: examples ?? sources.skills.examples,
      quickStart: quickStart ?? sources.skills.quickStart,
    ),
    snapshots: sources.snapshots,
  );

  /// Web 을 지원하지 않게 고친 [slug] — 페이지의 `platforms` 와 예제에서 뺀다.
  McpDataSources flutterOnly(String slug) {
    const both = 'platforms: [flutter, web]';
    final page = sources.skills.pages[slug]!;
    expect(both.allMatches(page), hasLength(1), reason: slug);

    return edited(
      pages: {slug: page.replaceFirst(both, 'platforms: [flutter]')},
      examples: {
        for (final MapEntry(key: skill, value: bySlug) in sources.skills.examples.entries)
          skill: skill == AgentSkill.web ? ({...bySlug}..remove(slug)) : bySlug,
      },
    );
  }

  Matcher failsWith(Object message) =>
      throwsA(isA<FormatException>().having((error) => error.message, 'message', message));

  group('커밋된 MCP 안내서 ≡ 생성 결과', () {
    late final GeneratedTreeDrift drift = checkMcpGuides();

    test('내용이 카탈로그 · 페이지 · 예제 · 빠른 시작 · 공개 API 스냅샷과 같다', () {
      expect(
        drift.changed,
        isEmpty,
        reason: '원본과 다른 MCP 안내서가 있다 — `$kMcpDataCommand` 로 다시 굽는다',
      );
    });

    test('빠진 파일이 없다', () {
      expect(
        drift.missing,
        isEmpty,
        reason: '아직 만들지 않은 MCP 안내서가 있다 — `$kMcpDataCommand` 로 굽는다',
      );
    });

    test('굽는 것이 아닌 파일이 없다', () {
      expect(
        drift.stale,
        isEmpty,
        reason:
            '$kMcpGuidesOutputPath 의 파일은 모두 생성물이다. 손으로 쓴 파일은 두지 않는다 — '
            '서버가 내줄 글이면 생성기에 더하고, 아니면 지운다',
      );
    });

    test('같은 입력이면 같은 바이트다', () {
      expect(renderMcpGuides(readMcpDataSources()), guides);
    });

    test('굽는 파일은 서버가 읽는 파일이다 — 안내서 셋과 패턴의 표', () {
      // 서버는 URI 마다 파일 이름 하나를 읽는다. 생성기가 이름을 바꾸면 서버는
      // 없는 파일을 찾는다.
      final server = File('../packages/coui_mcp/lib/src/server/coui_mcp_server.dart').readAsStringSync();
      final read = {
        for (final match in RegExp(r"p\.join\(docsPath, '([a-z_]+\.md)'\)").allMatches(server)) match.group(1)!,
      };
      // 패턴의 표는 툴이 읽는다 — 파일 이름은 그 코드의 상수 하나다.
      final tools = File('../packages/coui_mcp/lib/src/tools/example_tools.dart').readAsStringSync();
      final table = RegExp(r"const String kPatternsFile = '([a-z_.]+)';").firstMatch(tools)?.group(1);

      expect(read, isNotEmpty, reason: '서버가 안내서를 읽는 곳이 이 테스트가 읽는 꼴이 아니다');
      expect(table, kMcpPatternsPath, reason: '툴이 패턴의 표를 읽는 곳이 이 테스트가 읽는 꼴이 아니다');
      expect(guides.keys.toSet(), {...read, kMcpPatternsPath});
    });
  });

  group('전체 안내서', () {
    test('컴포넌트마다 한 줄이고, 카탈로그의 그룹과 순서를 따른다', () {
      final lines = [
        for (final line in llmGuide.split('\n'))
          if (line.startsWith('- [') && line.contains('/components/')) line,
      ];

      expect(lines, [
        for (final component in components)
          '- [${component.reference.entry.name}](${component.reference.url}) '
              '(`${component.name}`; '
              // 한 플랫폼에만 있는 컴포넌트는 그 플랫폼만 적는다.
              '${[
                for (final platform in McpPlatform.values)
                  if (component.classNames[platform] case final name?) '${platform.label} `$name`',
              ].join(', ')}): '
              '${component.reference.entry.llmsSummary}',
      ]);
      expect(lines, hasLength(greaterThan(100)));

      final sections = [
        for (final line in llmGuide.substring(llmGuide.indexOf('\n## Components\n')).split('\n'))
          if (line.startsWith('### ')) line.substring(4),
      ];
      expect(sections, [for (final group in kDocsComponentGroups) group.title]);
    });

    test('플랫폼마다 그 플랫폼의 설치 코드를 빠른 시작의 순서대로 싣는다', () {
      final setup = parseSetupSnippets(sources.skills.quickStart, path: kQuickStartContentPath);
      final section = llmGuide.substring(llmGuide.indexOf('\n## Setup\n'), llmGuide.indexOf('\n## Guides\n'));

      final expected = StringBuffer()
        ..writeln()
        ..writeln('## Setup')
        ..writeln()
        ..writeln(kSetupNote);
      for (final platform in McpPlatform.values) {
        // 탭 밖의 조각은 두 플랫폼 모두의 것이고, 탭 안의 조각은 그 플랫폼의
        // 것이다.
        final own = [
          for (final snippet in setup)
            if (snippet.platform == null || snippet.platform == platform.skill.platform) snippet,
        ];
        expect(own.where((snippet) => snippet.platform != null), isNotEmpty, reason: platform.label);
        expected
          ..writeln()
          ..writeln('### ${platform.label}');
        for (final snippet in own) {
          expected.writeln();
          if (snippet.title case final title?) {
            expected
              ..writeln('`$title`')
              ..writeln();
          }
          expected
            ..writeln('```${snippet.language}')
            ..writeln(snippet.code)
            ..writeln('```');
        }
      }

      expect(section, expected.toString());
      expect(setup.map((snippet) => snippet.platform).toSet(), {
        for (final platform in McpPlatform.values) platform.skill.platform,
      });
    });

    test('스킬의 색인과 같은 설치 코드 · 같은 안내 링크다', () {
      final skills = renderAgentSkills(sources.skills);
      String between(String text, String from, String to) {
        final start = text.indexOf(from);
        expect(start, isNonNegative, reason: from);
        final end = text.indexOf(to, start + from.length);
        expect(end, isNonNegative, reason: to);

        return text.substring(start + from.length, end);
      }

      for (final platform in McpPlatform.values) {
        final index = skills['${platform.skill.id}/SKILL.md']!;
        // 스킬의 Setup 은 한 줄 안내 다음에 조각이 온다. 안내서는 플랫폼의
        // 제목 다음에 같은 조각이 온다.
        final setup = between(index, '\n## Setup\n\n$kSetupNote\n', '\n## Guides\n');
        final own = between('$llmGuide\n### ', '\n### ${platform.label}\n', '\n##');

        expect(own.trimRight(), setup.trimRight(), reason: platform.label);
        expect(
          between(llmGuide, '\n## Guides\n', '\n## Components\n'),
          between(index, '\n## Guides\n', '\n## Components\n'),
        );
      }
    });

    test('예제를 읽으라고 보내는 주소는 서버가 등록한 템플릿이다', () {
      final server = File('../packages/coui_mcp/lib/src/server/coui_mcp_server.dart').readAsStringSync();
      final registered = {
        for (final match in RegExp(r"'(coui://[^']+)'").allMatches(server)) match.group(1)!,
      };

      expect(registered, isNotEmpty);
      for (final uri in [kMcpExamplesUriTemplate, kMcpOverviewUriTemplate]) {
        expect(registered, contains(uri));
      }
      for (final text in guides.values) {
        for (final match in RegExp(r'`(coui://[^`]+)`').allMatches(text)) {
          expect(registered, contains(match.group(1)), reason: '안내서가 적는 주소를 서버가 등록하지 않는다');
        }
      }
      expect(llmGuide, contains('`$kMcpExamplesUriTemplate`'));
      expect(quickReference, contains('`$kMcpOverviewUriTemplate`'));
      expect(commonPatterns, contains('`$kMcpExamplesUriTemplate`'));
    });

    test('`target` 으로 적는 값은 서버가 받는 플랫폼 이름이다', () {
      final target = File('../packages/coui_mcp/lib/src/tools/platform_target.dart').readAsStringSync();

      for (final platform in McpPlatform.values) {
        expect(target, contains("'${platform.key}'"), reason: platform.key);
        expect(llmGuide, contains('`${platform.key}`'));
        expect(quickReference, contains('| `${platform.key}` |'));
      }
    });

    test('빠른 시작에 한 플랫폼의 코드가 없으면 실패한다', () {
      final quickStart = sources.skills.quickStart;
      const tab = 'value="web">';
      expect(tab.allMatches(quickStart), hasLength(1));

      expect(
        () => renderMcpGuides(edited(quickStart: quickStart.replaceAll(tab, 'value="other">'))),
        failsWith(
          '$kQuickStartContentPath: `<TabItem value="web">` 안에 코드가 없다 — '
          '$kMcpLlmGuidePath 의 Jaspr 설치 안내가 비게 된다.',
        ),
      );
    });
  });

  group('빠른 참조', () {
    List<List<String>> rowsOf(String text) => [
      for (final line in text.split('\n'))
        if (line.startsWith('| `') && !line.contains('package:'))
          [for (final cell in line.split('|')) cell.trim()]..removeWhere((cell) => cell.isEmpty),
    ];

    test('컴포넌트마다 한 행이고, 메타데이터와 같은 이름 · 클래스 이름이다', () {
      final metadata = (json.decode(renderMcpComponentData(sources)[kMcpMetadataPath]!) as List<dynamic>)
          .cast<Map<String, dynamic>>();

      expect(rowsOf(quickReference), [
        for (final item in metadata)
          [
            '`${item['name']}`',
            item['displayName'],
            // 한 플랫폼에만 있는 컴포넌트는 없는 쪽 칸이 `—` 다.
            for (final platform in McpPlatform.values)
              switch ((item['platforms'] as Map<String, dynamic>)[platform.key]) {
                {'className': final String name} => '`$name`',
                _ => '—',
              },
          ],
      ]);
      expect(metadata, hasLength(components.length));
    });

    test('표의 머리는 플랫폼의 이름이고, 그룹마다 표 하나다', () {
      final heads = [
        for (final line in quickReference.split('\n'))
          if (line.startsWith('| Name |')) line,
      ];
      final sections = [
        for (final line in quickReference.split('\n'))
          if (line.startsWith('## ')) line.substring(3),
      ];

      expect(heads.toSet(), {
        '| Name | Component | ${McpPlatform.values.map((platform) => platform.label).join(' | ')} |',
      });
      expect(sections, [for (final group in kDocsComponentGroups) group.title]);
      expect(heads, hasLength(sections.length));
    });

    test('플랫폼마다 패키지와 배럴을 적는다', () {
      for (final platform in McpPlatform.values) {
        expect(
          quickReference,
          contains(
            '| ${platform.label} | `${platform.skill.package}` | `${platform.skill.barrel}` | `${platform.key}` |',
          ),
        );
      }
    });

    test('지원하지 않는 플랫폼의 칸은 `—` 다', () {
      // 지금은 모든 컴포넌트가 두 플랫폼을 지원해서, 커밋된 표에는 이 경우가
      // 없다.
      expect(quickReference, isNot(contains('| — |')));

      final rows = rowsOf(renderMcpGuides(flutterOnly('date-picker'))[kMcpQuickReferencePath]!);

      expect(rows.singleWhere((row) => row.first == '`date_picker`'), [
        '`date_picker`',
        'DatePicker',
        '`DatePicker`',
        '—',
      ]);
      expect(rows.where((row) => row.contains('—')), hasLength(1));
    });

    test('코드는 싣지 않는다', () {
      expect(quickReference, isNot(contains('```')));
    });
  });

  group('화면 패턴', () {
    final bySlug = {for (final component in components) component.reference.entry.slug: component};

    test('패턴마다 섹션 하나고, 컴포넌트마다 지원하는 플랫폼의 기본 예제를 싣는다', () {
      final expected = StringBuffer();
      for (final pattern in kMcpPatterns) {
        expected
          ..writeln()
          ..writeln('## ${pattern.title}')
          ..writeln()
          ..writeln(pattern.summary);
        for (final slug in pattern.components) {
          final component = bySlug[slug]!;
          final reference = component.reference;
          expected
            ..writeln()
            ..writeln('### ${reference.entry.name}')
            ..writeln()
            ..writeln(reference.entry.llmsSummary)
            ..writeln()
            ..writeln('- Name: `${component.name}`')
            ..writeln('- Documentation: ${reference.url}');
          for (final platform in McpPlatform.values) {
            final examples = reference.examples[platform.skill];
            // 한 플랫폼에만 있는 컴포넌트는 그 플랫폼의 코드만 싣는다.
            if (examples == null) continue;
            final example = examples.first;
            expect(example.isDefault, isTrue, reason: '$slug (${platform.key})');
            expected
              ..writeln()
              ..writeln('#### ${platform.label}')
              ..writeln()
              ..writeln('```dart')
              ..writeln(example.source)
              ..writeln('```');
          }
        }
      }

      expect(commonPatterns, endsWith(expected.toString()));
      expect(kMcpPatterns, hasLength(greaterThan(5)));
    });

    test('예제는 서버가 그 컴포넌트의 예제 파일 맨 앞에 싣는 것과 같은 글이다', () {
      final data = renderMcpComponentData(sources);
      var compared = 0;

      for (final pattern in kMcpPatterns) {
        for (final slug in pattern.components) {
          final component = bySlug[slug]!;
          for (final platform in McpPlatform.values) {
            final source = component.reference.examples[platform.skill]!.first.source;
            final file = data[mcpExamplesPath(platform, component.name)]!;
            final first = file.substring(file.indexOf('```dart\n') + '```dart\n'.length);

            expect(first, startsWith('$source\n```'), reason: '$slug (${platform.key})');
            expect('```dart\n$source\n```'.allMatches(commonPatterns), hasLength(1), reason: '$slug (${platform.key})');
            compared++;
          }
        }
      }
      expect(compared, greaterThan(30));
    });

    test('표가 적는 slug 는 카탈로그에 있고, 한 번씩만 나온다', () {
      final slugs = [for (final pattern in kMcpPatterns) ...pattern.components];

      expect(slugs.toSet(), hasLength(slugs.length));
      expect(bySlug.keys, containsAll(slugs));
    });

    test('한 플랫폼만 지원하는 컴포넌트는 그 플랫폼의 예제만 싣는다', () {
      final text = renderMcpGuides(flutterOnly('table'))[kMcpCommonPatternsPath]!;
      final start = text.indexOf('\n### Table\n');
      final section = text.substring(start, text.indexOf('\n### ', start + 1));

      expect(section, contains('\n#### Flutter\n'));
      expect(section, isNot(contains('\n#### Jaspr\n')));
      expect('```dart'.allMatches(section), hasLength(1));
    });

    test('카탈로그에 없는 slug 는 실패한다', () {
      expect(
        () => renderMcpGuides(
          sources,
          patterns: const [
            McpPattern(title: 'Wizard', summary: 'Steps.', components: ['button', 'stepper-wizard']),
          ],
        ),
        failsWith(
          'kMcpPatterns: `Wizard` 의 `stepper-wizard` 는 카탈로그에 없거나 deprecated 인 컴포넌트다 — '
          '그 slug 를 지우거나 고친다.',
        ),
      );
    });

    test('deprecated 컴포넌트는 실을 수 없다', () {
      expect(
        () => renderMcpGuides(sources, isDeprecated: (entry) => entry.slug == 'toast'),
        failsWith(startsWith('kMcpPatterns: `Confirmation and feedback` 의 `toast` 는 카탈로그에 없거나 deprecated 인')),
      );
    });

    test('두 번 적힌 slug 는 실패한다', () {
      expect(
        () => renderMcpGuides(
          sources,
          patterns: const [
            McpPattern(title: 'One', summary: 'First.', components: ['button']),
            McpPattern(title: 'Two', summary: 'Second.', components: ['card', 'button']),
          ],
        ),
        failsWith('kMcpPatterns: `button` 가 두 번 적혀 있다 — 한 패턴에만 둔다.'),
      );
    });

    test('패턴의 표는 패턴마다 이름과 컴포넌트가 서버에서 불리는 이름을 적는다', () {
      // 서버의 `list_patterns` · `generate_pattern` 이 읽는 파일이다. 코드는
      // 없다 — 툴이 컴포넌트의 예제 파일에서 가져온다.
      final table = (json.decode(guides[kMcpPatternsPath]!) as List<dynamic>).cast<Map<String, dynamic>>();

      expect(table, [
        for (final pattern in kMcpPatterns)
          {
            'name': pattern.name,
            'title': pattern.title,
            'summary': pattern.summary,
            'components': [for (final slug in pattern.components) bySlug[slug]!.name],
          },
      ]);
      expect(guides[kMcpPatternsPath], endsWith(']\n'));
      // 서버는 컴포넌트를 메타데이터의 이름으로 찾는다 — slug 가 아니다.
      final metadata = {for (final component in components) component.name};
      for (final pattern in table) {
        expect(metadata, containsAll(pattern['components'] as List<dynamic>), reason: '${pattern['name']}');
      }
      expect(
        table.map((pattern) => pattern['components']).expand((names) => names as List<dynamic>),
        contains('text_field'),
      );
    });

    test('패턴의 이름은 제목에서 나오고, 서버가 가르지 못하는 두 이름은 실패한다', () {
      expect([for (final pattern in kMcpPatterns) pattern.name], containsAll(['sign-in-and-sign-up', 'app-shell']));
      expect(const McpPattern(title: '  Wizard (3 steps)!', summary: '', components: []).name, 'wizard-3-steps');

      McpPattern named(String title, String slug) => McpPattern(title: title, summary: 'Any.', components: [slug]);
      expect(
        () => renderMcpGuides(sources, patterns: [named('App shell', 'button'), named('app-shell', 'card')]),
        failsWith('kMcpPatterns: `App shell` 와 `app-shell` 의 이름이 같다(`app-shell`) — 서버가 둘을 가르지 못한다.'),
      );
      expect(
        () => renderMcpGuides(sources, patterns: [named('App shell', 'button'), named('Appshell', 'card')]),
        failsWith('kMcpPatterns: `App shell` 와 `Appshell` 의 이름이 같다(`appshell`) — 서버가 둘을 가르지 못한다.'),
      );
      expect(
        () => renderMcpGuides(sources, patterns: [named('화면', 'button')]),
        failsWith('kMcpPatterns: `화면` 에서 이름을 만들 수 없다 — 제목에 영문자나 숫자를 둔다.'),
      );
    });

    test('컴포넌트가 없는 패턴은 실패한다', () {
      expect(
        () => renderMcpGuides(
          sources,
          patterns: const [McpPattern(title: 'Empty', summary: 'Nothing.', components: [])],
        ),
        failsWith('kMcpPatterns: `Empty` 에 컴포넌트가 없다.'),
      );
    });

    test('코드 안의 백틱보다 긴 펜스로 감싼다', () {
      // 예제가 ``` 를 담으면 세 개짜리 펜스가 거기서 닫힌다.
      const slug = 'button';
      final arms = sources.skills.examples[AgentSkill.flutter]![slug]!;
      // 같은 파일을 가리키는 변형은 예제 하나다. 기본 예제의 파일을 가리키는
      // 변형을 모두 고친다.
      final file = arms.singleWhere((arm) => arm.variants.contains(null)).file;
      final fenced = [
        for (final arm in arms)
          arm.file == file
              ? SkillExample(
                  variants: arm.variants,
                  file: arm.file,
                  imports: arm.imports,
                  code: "const text = '''\n```\n''';",
                )
              : arm,
      ];
      final text = renderMcpGuides(
        edited(
          examples: {
            ...sources.skills.examples,
            AgentSkill.flutter: {...sources.skills.examples[AgentSkill.flutter]!, slug: fenced},
          },
        ),
      )[kMcpCommonPatternsPath]!;

      expect(
        text,
        contains("\n````dart\nimport 'package:coui_flutter/coui_flutter.dart';\n\nconst text = '''\n```\n''';\n````\n"),
      );
    });
  });

  group('안내서 세 파일 모두', () {
    test('CoUI 한 문장으로 열고 영문이다', () {
      final hangul = RegExp('[가-힣]');
      final documents = {
        for (final MapEntry(key: path, value: text) in guides.entries)
          if (path.endsWith('.md')) path: text,
      };
      expect(documents, hasLength(3));
      for (final MapEntry(key: path, value: text) in documents.entries) {
        expect(text, startsWith('# CoUI '), reason: path);
        expect(text.split('\n')[2], startsWith('> CoUI is a cross-platform UI component library'), reason: path);
        expect(text, endsWith('\n'), reason: path);
        expect(text, isNot(endsWith('\n\n')), reason: path);

        // 코드는 예제 그대로라 그 안의 문자열은 예제의 언어다. 펜스 밖만 본다.
        var inFence = false;
        for (final line in text.split('\n')) {
          if (line.startsWith('```')) {
            inFence = !inFence;
            continue;
          }
          if (!inFence) expect(hangul.hasMatch(line), isFalse, reason: '$path: $line');
        }
        expect(inFence, isFalse, reason: '$path 의 펜스가 닫히지 않는다');
      }
    });

    test('deprecated 컴포넌트는 어느 파일에도 싣지 않는다', () {
      final without = renderMcpGuides(
        sources,
        isDeprecated: (entry) => entry.slug == 'hover-gallery',
      );

      expect(llmGuide, contains('(`hover_gallery`;'));
      expect(quickReference, contains('| `hover_gallery` |'));
      expect(without[kMcpLlmGuidePath], isNot(contains('hover_gallery')));
      expect(without[kMcpQuickReferencePath], isNot(contains('hover_gallery')));
    });
  });

  group('임시 루트에서 읽고 쓴다', () {
    late final Directory repository;
    late final String root;
    late final String output;

    ({int code, String out, String err}) run(List<String> args) {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = runMcpGuides(args, out: out, err: err, root: root, output: output);
      return (code: code, out: out.toString(), err: err.toString());
    }

    setUpAll(() {
      repository = Directory.systemTemp.createTempSync('mcp_guides_cli_');
      root = '${repository.path}/docs_core';
      output = '${repository.path}/docs';
      _copyTree('lib/previews', '$root/lib/previews');
      _copyTree(kComponentPagesPath, '$root/$kComponentPagesPath');
      File('$root/$kQuickStartContentPath').parent.createSync(recursive: true);
      File(kQuickStartContentPath).copySync('$root/$kQuickStartContentPath');
      for (final platform in McpPlatform.values) {
        final path = mcpSnapshotPath(platform);
        File('${repository.path}/$path').parent.createSync(recursive: true);
        File('$kRepositoryRootPath/$path').copySync('${repository.path}/$path');
      }
    });
    tearDownAll(() => repository.deleteSync(recursive: true));
    setUp(() {
      final docs = Directory(output);
      if (docs.existsSync()) docs.deleteSync(recursive: true);
    });

    test('--check 는 없는 파일을 알리기만 하고, 인자 없이 부르면 쓴다', () {
      const sourcesWith = '카탈로그 · 페이지 · 예제 · 빠른 시작 · 공개 API 스냅샷과';
      final check = run(['--check']);

      expect(check.code, 1);
      expect(check.out, isEmpty);
      expect(check.err.split('\n'), [
        for (final path in guides.keys.toList()..sort()) '❌ $output/$path — $sourcesWith 다르다',
        '`$kMcpDataCommand` 로 다시 굽는다.',
        '',
      ]);
      expect(Directory(output).existsSync(), isFalse, reason: '--check 는 쓰지 않는다');

      final write = run(const []);

      expect(write.code, 0);
      expect(write.out, '✅ MCP 안내서 파일 ${guides.length}개 중 ${guides.length}개를 다시 썼다.\n');
      expect(write.err, isEmpty);
      expect(
        {
          for (final entity in Directory(output).listSync())
            if (entity is File) entity.uri.pathSegments.last: entity.readAsStringSync(),
        },
        guides,
      );

      final again = run(['--check']);

      expect(again.code, 0);
      expect(again.out, '✅ MCP 안내서 파일 ${guides.length}개가 $sourcesWith 같다.\n');
    });

    test('손으로 둔 파일은 알리고 지우지 않는다', () {
      run(const []);
      final stale = File('$output/cheat_sheet.md')..writeAsStringSync('# Cheat sheet\n');
      final staleLine = '❌ $output/cheat_sheet.md — 굽는 것이 아닌 파일이다. 지워라';

      final check = run(['--check']);
      final write = run(const []);

      expect(check.code, 1);
      expect(check.err, '$staleLine\n');
      expect(write.code, 1);
      expect(write.err, '$staleLine\n');
      expect(stale.existsSync(), isTrue, reason: '지우는 것은 사람이 한다');
    });

    test('손으로 고친 안내서는 어긋난 것으로 알린다', () {
      run(const []);
      final guide = File('$output/$kMcpQuickReferencePath');
      guide.writeAsStringSync(guide.readAsStringSync().replaceFirst('| `Button` |', '| `PrimaryButton` |'));

      final check = run(['--check']);

      expect(check.code, 1);
      expect(check.err, startsWith('❌ $output/$kMcpQuickReferencePath — '));
      expect(run(const []).code, 0);
      expect(guide.readAsStringSync(), guides[kMcpQuickReferencePath]);
    });
  });

  test('한 명령이 컴포넌트 데이터와 안내서를 함께 굽는다', () {
    // 기여자가 기억할 명령은 하나다. 안내서의 실패 메시지도 그 명령을 적는다.
    final tool = File('tool/gen_mcp_data.dart').readAsStringSync();
    final main = tool.substring(tool.indexOf('void main(List<String> args)'));

    expect(kMcpGuidesTree.command, kMcpDataCommand);
    expect(main, contains('runMcpData(args'));
    expect(main, contains('runMcpGuides(args'));
  });

  test('기여자 가이드가 안내서와 이 테스트, 패턴의 표를 적는다', () {
    final text = File('../docs/contributing/mcp-data.md').readAsStringSync();

    expect(text, contains('test/registry/mcp_guides_sync_test.dart'));
    expect(text, contains('kMcpPatterns'));
    expect(text, contains('`packages/coui_mcp/data/docs/`'));
    for (final path in guides.keys) {
      expect(text, contains('`$path`'), reason: path);
    }
    // 표가 적은 패턴이 실제 표와 같다 — 행이 빠져도, 지운 패턴의 행이 남아도
    // 실패한다.
    final start = text.indexOf('\n### 화면 패턴의 표\n');
    expect(start, isNot(-1));
    final section = text.substring(start + 1);
    final next = RegExp(r'^#{2,3} ', multiLine: true).firstMatch(section.substring(4));
    final rows = [
      for (final line in (next == null ? section : section.substring(0, next.start + 4)).split('\n'))
        if (line.startsWith('| ') && !line.startsWith('| 패턴 ') && !line.startsWith('|---')) line,
    ];

    expect(rows, [
      for (final pattern in kMcpPatterns)
        '| ${pattern.title} | ${pattern.components.map((slug) => '`$slug`').join(', ')} |',
    ]);
  });
}

/// [from] 디렉터리의 파일을 [to] 로 옮겨 적는다.
void _copyTree(String from, String to) {
  for (final entity in Directory(from).listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final target = File('$to/${entity.path.substring(from.length + 1)}');
    target.parent.createSync(recursive: true);
    entity.copySync(target.path);
  }
}
