@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/shared/agent_skills.dart';
import 'package:docs_core/shared/component_catalog.dart';
import 'package:docs_core/shared/mcp_component_data.dart';
import 'package:test/test.dart';

import '../../tool/gen_mcp_data.dart';
import '../../tool/generated_tree.dart';

/// MCP 서버가 싣고 다니는 컴포넌트 데이터
/// (`packages/coui_mcp/data/components/**`)가 카탈로그 · 페이지 · 예제 · 공개
/// API 스냅샷에서 파생된 그대로인지 게이트한다.
///
/// 왜 테스트인가: 그 데이터는 손으로 쓴 사본이었고, 킷이 바뀌어도 따라오지
/// 않았다 — 컴포넌트 83개만 실려 있었고, 그중에는 킷에 없는 이름도 있었다.
/// 그래서 데이터는 생성물이고, 생성기 재실행을 잊으면 이 테스트가 깨진다.
///
/// 서버가 그 데이터를 어떻게 읽는지는 여기서 보지 않는다 —
/// `packages/coui_mcp/test` 가 리소스를 통해 본다. `coui_mcp` 는 docs_core 에
/// 의존하지 않으므로, 생성 결과와의 대조는 이쪽에 있다.
void main() {
  late final McpDataSources sources = readMcpDataSources();
  late final Map<String, String> files = renderMcpComponentData(sources);
  late final List<McpComponent> components = buildMcpComponents(sources);
  late final List<Map<String, dynamic>> metadata = (json.decode(files[kMcpMetadataPath]!) as List<dynamic>).cast();
  late final Map<McpPlatform, PublicApiSnapshot> snapshots = {
    for (final platform in McpPlatform.values) platform: PublicApiSnapshot.parse(sources.snapshots[platform]!),
  };

  group('커밋된 MCP 데이터 ≡ 생성 결과', () {
    late final GeneratedTreeDrift drift = checkMcpData();

    test('내용이 카탈로그 · 페이지 · 예제 · 공개 API 스냅샷과 같다', () {
      expect(
        drift.changed,
        isEmpty,
        reason: '원본과 다른 MCP 데이터 파일이 있다 — `$kMcpDataCommand` 로 다시 굽는다',
      );
    });

    test('빠진 파일이 없다', () {
      expect(
        drift.missing,
        isEmpty,
        reason: '아직 만들지 않은 MCP 데이터 파일이 있다 — `$kMcpDataCommand` 로 굽는다',
      );
    });

    test('굽는 것이 아닌 파일이 없다', () {
      expect(
        drift.stale,
        isEmpty,
        reason:
            '$kMcpDataOutputPath 의 파일은 모두 생성물이다. 손으로 쓴 파일은 두지 않고, '
            '카탈로그에서 빠진 컴포넌트의 예제는 지운 뒤 `$kMcpDataCommand` 로 다시 굽는다',
      );
    });

    test('같은 입력이면 같은 바이트다', () {
      expect(renderMcpComponentData(readMcpDataSources()), files);
    });
  });

  group('메타데이터', () {
    test('카탈로그의 컴포넌트마다 항목이 하나고, 카탈로그 순서다', () {
      final expected = [
        for (final group in kDocsComponentGroups)
          for (final entry in group.items)
            if (!entry.isDeprecated) mcpComponentName(entry.slug),
      ];

      expect([for (final entry in metadata) entry['name']], expected);
      expect(expected.toSet(), hasLength(expected.length), reason: '이름이 서로 달라야 한다');
      expect(
        {for (final name in expected) name.replaceAll('_', '')},
        hasLength(expected.length),
        reason: '서버는 구분자를 빼고 이름을 견준다 — slug 가 `-` 만 다른 컴포넌트는 가르지 못한다',
      );
      expect(expected, hasLength(greaterThan(100)));
    });

    test('이름 · 설명 · 카테고리 · 문서 주소가 카탈로그의 것이다', () {
      final entries = {
        for (final group in kDocsComponentGroups)
          for (final entry in group.items) mcpComponentName(entry.slug): (entry: entry, group: group),
      };

      for (final item in metadata) {
        final (:entry, :group) = entries[item['name']]!;

        expect(item['displayName'], entry.name);
        expect(item['description'], entry.llmsSummary);
        expect(item['category'], group.id, reason: entry.slug);
        expect(item['documentation'], 'https://coui.cocode.im/components/${entry.slug}');
        expect(item.keys, ['name', 'displayName', 'description', 'category', 'documentation', 'platforms']);
      }
    });

    test('이름은 slug 의 `-` 를 `_` 로 쓴 것이다', () {
      expect(mcpComponentName('date-picker'), 'date_picker');
      expect(mcpComponentName('button'), 'button');
      expect([for (final item in metadata) item['name']], contains('date_picker'));
      for (final item in metadata) {
        expect(item['name'], matches(RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$')));
      }
    });

    test('플랫폼마다 지원 여부 · 배럴 · 클래스 이름 · 예제 수를 적는다', () {
      for (final component in components) {
        final item = metadata.firstWhere((item) => item['name'] == component.name);
        final platforms = item['platforms'] as Map<String, dynamic>;

        expect(platforms.keys, [for (final platform in McpPlatform.values) platform.key]);
        for (final platform in McpPlatform.values) {
          final examples = component.reference.examples[platform.skill];

          expect(
            platforms[platform.key],
            {
              'supported': examples != null,
              'package': 'package:${platform.skill.package}/${platform.skill.package}.dart',
              'className': component.classNames[platform],
              'exampleCount': examples?.length ?? 0,
            },
            reason: '${component.name} (${platform.key})',
          );
          expect(component.supports(platform), examples != null);
        }
      }
    });

    test('클래스 이름은 그 플랫폼의 공개 API 스냅샷에 있다', () {
      var checked = 0;
      for (final component in components) {
        for (final MapEntry(key: platform, value: className) in component.classNames.entries) {
          final library = kMcpClassNames[component.reference.entry.slug]?.reexportedFrom[platform];
          final snapshot = snapshots[platform]!;

          expect(
            library == null ? snapshot.names.contains(className) : snapshot.reexports(library, className),
            isTrue,
            reason: '${component.name}: ${platform.skill.package} 에 `$className` 이 없다',
          );
          checked++;
        }
      }

      expect(checked, greaterThan(200));
    });

    test('클래스 이름은 페이지의 제목이고, 아닌 것은 표에 적힌 것뿐이다', () {
      final overridden = <String>{};
      for (final component in components) {
        final slug = component.reference.entry.slug;
        final override = kMcpClassNames[slug];
        if (override != null) overridden.add(slug);

        expect(
          component.classNames.values.toSet(),
          {override?.name ?? component.reference.pageTitle},
          reason: slug,
        );
      }

      expect(overridden, kMcpClassNames.keys.toSet(), reason: '표의 항목은 모두 쓰인다');
    });

    test('두 칸 들여쓰기 JSON 이고 개행으로 끝난다', () {
      final text = files[kMcpMetadataPath]!;

      expect(text, startsWith('[\n  {\n    "name": "'));
      expect(text, endsWith('\n]\n'));
      expect(text, isNot(contains('\r')));
    });
  });

  group('예제 파일', () {
    test('지원하는 플랫폼마다 하나고, 그 밖의 파일은 없다', () {
      expect(files.keys.toSet(), {
        kMcpMetadataPath,
        for (final component in components)
          for (final platform in McpPlatform.values)
            if (component.supports(platform)) mcpExamplesPath(platform, component.name),
      });
      expect(mcpExamplesPath(McpPlatform.jaspr, 'date_picker'), 'examples/jaspr/date_picker.md');
    });

    test('머리말이 이름 · 요약 · 패키지 · 클래스 · 문서 주소를 적는다', () {
      for (final component in components) {
        final entry = component.reference.entry;
        for (final MapEntry(key: platform, value: className) in component.classNames.entries) {
          final text = files[mcpExamplesPath(platform, component.name)]!;

          expect(
            text,
            startsWith(
              '# ${entry.name} examples for ${platform.label}\n\n'
              '${entry.llmsSummary}\n\n'
              '- Package: `${platform.skill.package}`\n'
              '- Class: `$className`\n'
              '- Documentation: https://coui.cocode.im/components/${entry.slug}\n\n'
              '$kReferenceExamplesNote\n\n'
              '## Default',
            ),
            reason: '${component.name} (${platform.key})',
          );
        }
      }
    });

    test('예제는 스킬의 레퍼런스가 싣는 것과 같은 글이다', () {
      final skills = renderAgentSkills(sources.skills);
      var compared = 0;
      for (final component in components) {
        for (final platform in component.classNames.keys) {
          final reference = skills['${platform.skill.id}/references/${component.reference.entry.slug}.md']!;
          final examples = files[mcpExamplesPath(platform, component.name)]!;
          final ours = _examplesIn(examples, marker: '## ');

          expect(ours, _examplesIn(reference, marker: '### '), reason: '${component.name} (${platform.key})');
          expect(ours, hasLength(component.reference.examples[platform.skill]!.length));
          compared += ours.length;
        }
      }

      expect(compared, greaterThan(1000));
    });
  });

  // 아래 그룹들은 입력을 고쳐서 굽는다 — 지금의 데이터가 보여 주지 않는 규칙을
  // 고정한다.
  McpDataSources edited({
    Map<String, String>? pages,
    Map<McpPlatform, String>? snapshots,
    Map<AgentSkill, Map<String, List<SkillExample>>>? examples,
  }) => McpDataSources(
    skills: AgentSkillSources(
      pages: {...sources.skills.pages, ...?pages},
      examples: examples ?? sources.skills.examples,
      quickStart: sources.skills.quickStart,
    ),
    snapshots: {...sources.snapshots, ...?snapshots},
  );
  McpDataSources withTitle(String slug, String? title) {
    final page = sources.skills.pages[slug]!;
    final line = RegExp(r'^title:.*\n', multiLine: true);
    expect(line.allMatches(page), hasLength(1), reason: slug);
    return edited(pages: {slug: page.replaceFirst(line, title == null ? '' : 'title: $title\n')});
  }

  Matcher failsWith(Object message) =>
      throwsA(isA<FormatException>().having((error) => error.message, 'message', message));

  group('읽지 못하는 입력은 추측하지 않고 실패한다', () {
    test('스냅샷이 없는 플랫폼', () {
      final missing = McpDataSources(skills: sources.skills, snapshots: {McpPlatform.flutter: ''});

      expect(
        () => renderMcpComponentData(missing),
        failsWith('tool/test/public_api/coui_web/coui_web.txt: coui_web 의 공개 API 스냅샷이 없다.'),
      );
    });

    test('`title` 이 없는 페이지', () {
      expect(
        () => renderMcpComponentData(withTitle('button', null)),
        failsWith('content/components/button.md: frontmatter 에 `title` 이 없다.'),
      );
    });

    test('`title` 이 킷이 내보내는 이름이 아닌 페이지', () {
      expect(
        () => renderMcpComponentData(withTitle('button', 'Buton')),
        failsWith(
          'content/components/button.md: `title` 의 `Buton` 은 coui_flutter 가 내보내는 이름이 아니다 — '
          '제목을 클래스 이름으로 고치거나, kMcpClassNames 에 `button` 의 클래스 이름을 적는다.',
        ),
      );
    });

    test('스냅샷에서 빠진 클래스', () {
      // 킷에서 클래스를 지우면 스냅샷에서 빠진다. 그 뒤에 굽는 데이터는 그
      // 이름을 싣지 못한다.
      final web = sources.snapshots[McpPlatform.jaspr]!;
      expect('\nButton\n'.allMatches(web), hasLength(1));

      expect(
        () => renderMcpComponentData(edited(snapshots: {McpPlatform.jaspr: web.replaceFirst('\nButton\n', '\n')})),
        failsWith(startsWith('content/components/button.md: `title` 의 `Button` 은 coui_web 가 내보내는 이름이 아니다')),
      );
    });
  });

  group('클래스 이름의 표', () {
    List<McpComponent> build(Map<String, McpClassName> classNames, {McpDataSources? from}) =>
        buildMcpComponents(from ?? sources, classNames: classNames);
    Map<McpPlatform, String> classOf(String slug, Map<String, McpClassName> classNames) =>
        build(classNames).firstWhere((component) => component.reference.entry.slug == slug).classNames;

    test('표의 항목은 하나도 뺄 수 없다', () {
      for (final slug in kMcpClassNames.keys) {
        expect(
          () => build({...kMcpClassNames}..remove(slug)),
          failsWith(startsWith('content/components/$slug.md: `title` 의 ')),
          reason: slug,
        );
      }
    });

    test('표에 적힌 이름이 제목을 대신한다', () {
      // 제목도 내보내는 이름이지만, 표가 다른 클래스를 고른 경우다.
      expect(classOf('button', {...kMcpClassNames, 'button': const McpClassName('Badge')}), {
        McpPlatform.flutter: 'Badge',
        McpPlatform.jaspr: 'Badge',
      });
      expect(classOf('button', kMcpClassNames), {McpPlatform.flutter: 'Button', McpPlatform.jaspr: 'Button'});
    });

    test('카탈로그에 없는 slug 는 실패한다', () {
      expect(
        () => build({...kMcpClassNames, 'no-such': const McpClassName('Button')}),
        failsWith('kMcpClassNames: `no-such` 는 카탈로그에 없는 컴포넌트다 — 그 항목을 지운다.'),
      );
    });

    test('제목과 같은 이름을 적은 항목은 필요 없어서 실패한다', () {
      expect(
        () => build({...kMcpClassNames, 'button': const McpClassName('Button')}),
        failsWith('kMcpClassNames: `button` 의 항목은 필요 없다 — 페이지의 `title` 이 이미 `Button` 이다.'),
      );
    });

    test('킷이 내보내지 않는 이름은 실패한다', () {
      expect(
        () => build({...kMcpClassNames, 'button': const McpClassName('Buton')}),
        failsWith('kMcpClassNames: `button` 의 `Buton` 은 coui_flutter 가 내보내는 이름이 아니다.'),
      );
    });

    test('킷이 직접 내보내는 이름에 다시 내보내는 라이브러리를 적으면 실패한다', () {
      const classNames = {
        ...kMcpClassNames,
        'button': McpClassName('Button', reexportedFrom: {McpPlatform.jaspr: 'package:jaspr/jaspr.dart'}),
      };

      expect(
        () => build(classNames),
        failsWith(
          'kMcpClassNames: `button` 의 `Button` 은 coui_web 가 직접 내보낸다 — `reexportedFrom` 의 jaspr 를 지운다.',
        ),
      );
    });

    test('다시 내보내지 않는 라이브러리의 이름은 실패한다', () {
      final classNames = {
        ...kMcpClassNames,
        'text': const McpClassName('Text', reexportedFrom: {McpPlatform.flutter: 'package:flutter/material.dart'}),
      };

      expect(
        () => build(classNames),
        failsWith(
          'kMcpClassNames: `text` 의 `Text` 은 coui_flutter 가 '
          '`package:flutter/material.dart` 로 다시 내보내는 이름이 아니다.',
        ),
      );
    });

    test('다시 내보내면서 숨긴 이름은 실패한다', () {
      final flutter = sources.snapshots[McpPlatform.flutter]!;
      const hidden = 'package:flutter/widgets.dart hide Text\n';
      expect(flutter, isNot(contains(hidden)));
      final hiding = edited(snapshots: {McpPlatform.flutter: '$flutter$hidden'});

      expect(build(kMcpClassNames).map((component) => component.name), contains('text'));
      expect(
        () => build(kMcpClassNames, from: hiding),
        failsWith(
          'kMcpClassNames: `text` 의 `Text` 은 coui_flutter 가 '
          '`package:flutter/widgets.dart` 로 다시 내보내는 이름이 아니다.',
        ),
      );
    });
  });

  group('PublicApiSnapshot', () {
    final snapshot = PublicApiSnapshot.parse(
      '# Public API of package:kit/kit.dart\r\n'
      '\r\n'
      '# Names exported from this package.\r\n'
      'Button\r\n'
      '  Badge  \r\n'
      '\r\n'
      '# Libraries re-exported from other packages.\r\n'
      'package:whole/whole.dart\r\n'
      'package:shown/shown.dart show Shown\r\n'
      'package:shown/shown.dart show Other\r\n'
      'package:hidden/hidden.dart hide Hidden\r\n'
      'package:hidden/hidden.dart hide Other\r\n'
      'dart:core\r\n',
    );

    test('이름과 다시 내보내는 라이브러리를 가른다', () {
      expect(snapshot.names, {'Button', 'Badge'});
    });

    test('통째로 내보내는 라이브러리는 어떤 이름이든 닿는다', () {
      expect(snapshot.reexports('package:whole/whole.dart', 'Anything'), isTrue);
      expect(snapshot.reexports('dart:core', 'String'), isTrue);
    });

    test('`show` 는 고른 이름만 닿는다', () {
      expect(snapshot.reexports('package:shown/shown.dart', 'Shown'), isTrue);
      expect(snapshot.reexports('package:shown/shown.dart', 'Other'), isTrue);
      expect(snapshot.reexports('package:shown/shown.dart', 'Hidden'), isFalse);
    });

    test('`hide` 는 숨긴 이름만 닿지 않는다', () {
      expect(snapshot.reexports('package:hidden/hidden.dart', 'Visible'), isTrue);
      expect(snapshot.reexports('package:hidden/hidden.dart', 'Hidden'), isFalse);
      expect(snapshot.reexports('package:hidden/hidden.dart', 'Other'), isFalse);
    });

    test('적히지 않은 라이브러리는 닿지 않는다', () {
      expect(snapshot.reexports('package:absent/absent.dart', 'Button'), isFalse);
      expect(snapshot.reexports('package:whole/other.dart', 'Button'), isFalse);
    });
  });

  group('한 플랫폼만 지원하는 컴포넌트', () {
    // 지금은 모든 컴포넌트가 두 플랫폼을 지원해서, 커밋된 데이터에는 이 경우가
    // 없다. 페이지의 `platforms` 와 예제에서 Web 을 빼고 굽는다.
    const slug = 'date-picker';
    const name = 'date_picker';
    const both = 'platforms: [flutter, web]';

    McpDataSources flutterOnly({Map<McpPlatform, String>? snapshots}) {
      final page = sources.skills.pages[slug]!;
      expect(both.allMatches(page), hasLength(1), reason: slug);

      return edited(
        pages: {slug: page.replaceFirst(both, 'platforms: [flutter]')},
        examples: {
          for (final MapEntry(key: skill, value: bySlug) in sources.skills.examples.entries)
            skill: skill == AgentSkill.web ? ({...bySlug}..remove(slug)) : bySlug,
        },
        snapshots: snapshots,
      );
    }

    Map<String, dynamic> platformsOf(Map<String, String> rendered) {
      final items = (json.decode(rendered[kMcpMetadataPath]!) as List<dynamic>).cast<Map<String, dynamic>>();

      return items.singleWhere((item) => item['name'] == name)['platforms'] as Map<String, dynamic>;
    }

    test('지원하지 않는 플랫폼은 클래스 이름과 예제가 없다', () {
      final rendered = renderMcpComponentData(flutterOnly());

      expect(platformsOf(rendered), {
        'flutter': platformsOf(files)['flutter'],
        'jaspr': {
          'supported': false,
          'package': 'package:coui_web/coui_web.dart',
          'className': null,
          'exampleCount': 0,
        },
      });
      expect((platformsOf(files)['jaspr'] as Map<String, dynamic>)['supported'], isTrue);
    });

    test('그 플랫폼의 예제 파일만 빠지고 나머지는 그대로다', () {
      final rendered = renderMcpComponentData(flutterOnly());
      final dropped = mcpExamplesPath(McpPlatform.jaspr, name);

      expect(files.keys, contains(dropped));
      expect(rendered.keys.toSet(), files.keys.toSet()..remove(dropped));
      for (final MapEntry(key: path, value: text) in rendered.entries) {
        if (path != kMcpMetadataPath) expect(text, files[path], reason: path);
      }
    });

    test('지원하지 않는 플랫폼의 스냅샷에서는 클래스 이름을 찾지 않는다', () {
      final web = sources.snapshots[McpPlatform.jaspr]!;
      expect(web, contains('\nDatePicker\n'));
      final without = {McpPlatform.jaspr: web.replaceFirst('\nDatePicker\n', '\n')};

      expect(platformsOf(renderMcpComponentData(flutterOnly(snapshots: without))), contains('flutter'));
      // 지원한다고 적힌 채로 이름이 없으면 실패한다.
      expect(
        () => renderMcpComponentData(edited(snapshots: without)),
        failsWith(startsWith('content/components/$slug.md: `title` 의 `DatePicker` 은 coui_web 가 내보내는 이름이 아니다')),
      );
    });
  });

  group('deprecated 컴포넌트', () {
    test('메타데이터에도 예제에도 싣지 않는다', () {
      // 지금은 deprecated 컴포넌트가 없어, 하나를 그렇게 보고 굽는다.
      final without = renderMcpComponentData(sources, isDeprecated: (entry) => entry.slug == 'toggle');
      final names = [
        for (final item in (json.decode(without[kMcpMetadataPath]!) as List<dynamic>).cast<Map<String, dynamic>>())
          item['name'],
      ];

      expect([for (final item in metadata) item['name']], contains('toggle'));
      expect(names, isNot(contains('toggle')));
      expect(names, hasLength(metadata.length - 1));
      expect(without.keys.where((path) => path.endsWith('/toggle.md')), isEmpty);
      expect(files.keys.where((path) => path.endsWith('/toggle.md')), hasLength(McpPlatform.values.length));
    });
  });

  group('임시 루트에서 읽고 쓴다', () {
    // 저장소의 파일을 건드리지 않게, 생성기가 읽는 입력을 임시 디렉터리로 옮겨
    // 놓고 데이터도 그 안에 쓴다. 스냅샷은 docs_core 의 한 단계 위에서 읽으므로
    // 임시 디렉터리 안에 docs_core 를 한 겹 둔다.
    late final Directory repository;
    late final String root;
    late final String output;

    ({int code, String out, String err}) run(List<String> args, {String? from}) {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = runMcpData(args, out: out, err: err, root: from ?? root, output: output);
      return (code: code, out: out.toString(), err: err.toString());
    }

    setUpAll(() {
      repository = Directory.systemTemp.createTempSync('mcp_data_cli_');
      root = '${repository.path}/docs_core';
      output = '${repository.path}/data';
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
      final data = Directory(output);
      if (data.existsSync()) data.deleteSync(recursive: true);
    });

    test('모르는 인자와 다른 디렉터리는 64 로 끝난다', () {
      final unknown = run(['--check', '--fix']);
      final elsewhere = run(const [], from: '$root/lib');

      expect(unknown.code, 64);
      expect(unknown.err, allOf(contains('알 수 없는 인자: --fix'), contains('$kMcpDataCommand [--check]')));
      expect(elsewhere.code, 64);
      expect(elsewhere.err, contains('docs_core 디렉터리에서 실행한다 — $kMcpDataCommand'));
      expect(Directory(output).existsSync(), isFalse);
    });

    test('--check 는 없는 파일을 알리기만 하고, 인자 없이 부르면 쓴다', () {
      const sourcesWith = '카탈로그 · 페이지 · 예제 · 공개 API 스냅샷과';
      final check = run(['--check']);

      expect(check.code, 1);
      expect(check.out, isEmpty);
      expect(check.err.split('\n'), [
        for (final path in files.keys.toList()..sort()) '❌ $output/$path — $sourcesWith 다르다',
        '`$kMcpDataCommand` 로 다시 굽는다.',
        '',
      ]);
      expect(Directory(output).existsSync(), isFalse, reason: '--check 는 쓰지 않는다');

      final write = run(const []);

      expect(write.code, 0);
      expect(write.out, '✅ MCP 데이터 파일 ${files.length}개 중 ${files.length}개를 다시 썼다.\n');
      expect(write.err, isEmpty);
      expect(_treeOf(output), files);

      final again = run(['--check']);

      expect(again.code, 0);
      expect(again.out, '✅ MCP 데이터 파일 ${files.length}개가 $sourcesWith 같다.\n');
      expect(again.err, isEmpty);
    });

    test('손으로 둔 파일은 알리고 지우지 않는다', () {
      run(const []);
      final stale = File('$output/examples/button_examples.md')..writeAsStringSync('# Button\n');
      final staleLine = '❌ $output/examples/button_examples.md — 굽는 것이 아닌 파일이다. 지워라';

      final check = run(['--check']);
      final write = run(const []);

      expect(check.code, 1);
      expect(check.err, '$staleLine\n');
      expect(write.code, 1);
      expect(write.err, '$staleLine\n');
      expect(stale.existsSync(), isTrue, reason: '지우는 것은 사람이 한다');
    });

    test('스냅샷이 없으면 2 로 끝나고 다시 쓰는 명령을 알린다', () {
      final path = mcpSnapshotPath(McpPlatform.jaspr);
      final snapshot = File('${repository.path}/$path');
      final original = snapshot.readAsStringSync();
      addTearDown(() => snapshot.writeAsStringSync(original));
      snapshot.deleteSync();

      for (final args in [
        const <String>[],
        const ['--check'],
      ]) {
        final result = run(args);

        expect(result.code, 2, reason: '$args');
        expect(result.out, isEmpty);
        expect(result.err, '❌ $path: 공개 API 스냅샷이 없다 — 저장소 루트에서 `$kPublicApiUpdateCommand`.\n');
        expect(Directory(output).existsSync(), isFalse, reason: '아무것도 쓰지 않는다');
      }
    });

    test('스냅샷에서 클래스가 빠지면 2 로 끝난다', () {
      final snapshot = File('${repository.path}/${mcpSnapshotPath(McpPlatform.flutter)}');
      final original = snapshot.readAsStringSync();
      addTearDown(() => snapshot.writeAsStringSync(original));
      expect('\nBadge\n'.allMatches(original), hasLength(1));
      snapshot.writeAsStringSync(original.replaceFirst('\nBadge\n', '\n'));

      final result = run(['--check']);

      expect(result.code, 2);
      expect(
        result.err,
        startsWith('❌ content/components/badge.md: `title` 의 `Badge` 은 coui_flutter 가 내보내는 이름이 아니다'),
      );
    });
  });

  test('기여자 가이드가 생성 명령과 이 테스트를 적는다', () {
    final text = File('../docs/contributing/mcp-data.md').readAsStringSync();

    expect(text, contains('dart run tool/gen_mcp_data.dart'));
    expect(kMcpDataCommand, endsWith('dart run tool/gen_mcp_data.dart'));
    expect(text, contains('test/registry/mcp_data_sync_test.dart'));
    expect(text, contains('kMcpClassNames'));
    expect(text, contains(kPublicApiUpdateCommand));
    // 표가 적은 항목이 실제 표와 같다.
    for (final MapEntry(key: slug, value: className) in kMcpClassNames.entries) {
      expect(text, contains('| `$slug` |'), reason: slug);
      expect(text, contains('`${className.name}`'), reason: slug);
    }
    expect(
      RegExp(r'^\| `[a-z-]+` \| [A-Za-z]+ \| `', multiLine: true).allMatches(text),
      hasLength(kMcpClassNames.length),
    );
    expect(File('../docs/contributing/README.md').readAsStringSync(), contains('](mcp-data.md)'));
  });

  test('기여자 가이드가 적는 명령과 경로는 있는 파일을 가리킨다', () {
    final text = File('../docs/contributing/mcp-data.md').readAsStringSync();

    // `dart run tool/x.dart` · `dart test test/x_test.dart` — docs_core 나 저장소
    // 루트, MCP 서버의 패키지에서 실행한다고 적는다. 셋 중 한 곳에 그 파일이
    // 있어야 한다.
    const roots = ['.', kRepositoryRootPath, '$kRepositoryRootPath/packages/coui_mcp'];
    final commands = RegExp(r'dart (?:run|test) ([A-Za-z0-9_./-]+\.dart)').allMatches(text).toList();
    expect(commands, hasLength(greaterThan(3)));
    for (final match in commands) {
      final path = match.group(1)!;
      expect(
        roots.any((root) => File('$root/$path').existsSync()),
        isTrue,
        reason: '가이드가 `${match.group(0)}` 를 적는데 `$path` 가 docs_core 에도 저장소 루트에도 packages/coui_mcp 에도 없다',
      );
    }

    // 백틱으로 적은 `.dart` 경로 — 저장소 루트 기준이다. 파일 이름만 적은 것은
    // 링크의 글이라 보지 않는다.
    final paths = [
      for (final match in RegExp(r'`([A-Za-z0-9_./-]+/[A-Za-z0-9_.-]+\.dart)`').allMatches(text)) match.group(1)!,
    ];
    expect(paths, hasLength(greaterThan(2)));
    for (final path in paths) {
      expect(File('$kRepositoryRootPath/$path').existsSync(), isTrue, reason: '가이드가 적는 `$path` 가 없다');
    }
  });

  test('스냅샷을 다시 쓰라고 알려 주는 명령은 그 도구가 받는 것이다', () {
    // 스냅샷이 없을 때의 메시지와 기여자 가이드가 이 명령을 그대로 보여 준다.
    final parts = kPublicApiUpdateCommand.split(' ');
    expect(parts, hasLength(4));
    expect(parts.take(2), ['dart', 'run']);

    final tool = File('$kRepositoryRootPath/${parts[2]}');
    expect(tool.existsSync(), isTrue, reason: parts[2]);
    expect(parts[3], startsWith('--'));
    expect(tool.readAsStringSync(), contains("case '${parts[3]}':"));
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

/// [directory] 아래의 파일 — 그 디렉터리 기준 경로마다 그 내용.
Map<String, String> _treeOf(String directory) => {
  for (final entity in Directory(directory).listSync(recursive: true, followLinks: false))
    if (entity is File) entity.path.substring(directory.length + 1).replaceAll(r'\', '/'): entity.readAsStringSync(),
};

/// [markdown] 의 예제 — [marker] 로 시작하는 제목과 그 아래 `dart` 펜스의 글.
/// 닫히지 않는 펜스는 [StateError] 다.
List<(String heading, String code)> _examplesIn(String markdown, {required String marker}) {
  final lines = markdown.split('\n');
  final open = RegExp(r'^(`{3,})dart$');
  final examples = <(String, String)>[];
  String? heading;
  var index = 0;
  while (index < lines.length) {
    final line = lines[index];
    final match = open.firstMatch(line);
    if (match == null) {
      if (line.startsWith(marker)) heading = line.substring(marker.length);
      index++;
      continue;
    }
    final close = RegExp('^`{${match[1]!.length},}\$');
    var end = index + 1;
    while (end < lines.length && !close.hasMatch(lines[end])) {
      end++;
    }
    if (end == lines.length) throw StateError('${index + 1}번째 줄의 펜스가 닫히지 않는다');
    if (heading == null) throw StateError('${index + 1}번째 줄의 펜스에 제목이 없다');
    examples.add((heading, lines.sublist(index + 1, end).join('\n')));
    heading = null;
    index = end + 1;
  }
  return examples;
}
