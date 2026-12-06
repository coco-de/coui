/// MCP 서버(`packages/coui_mcp`)가 싣고 다니는 컴포넌트 데이터를 문서가 이미
/// 지키는 것에서 굽는다.
///
/// 서버는 컴포넌트의 이름 · 설명 · 카테고리 · 플랫폼별 클래스 이름과 예제를
/// 파일로 싣고 다닌다. 손으로 쓴 사본은 킷이 바뀌어도 따라오지 않아서, 없는
/// 컴포넌트를 싣고 있는 컴포넌트를 빠뜨린다. 여기서는 스킬과 같은 모델
/// ([buildComponentReferences])에서 굽는다:
///
/// | 무엇 | 어디에서 |
/// |---|---|
/// | 이름 · 표시 이름 · 설명 · 카테고리 | 컴포넌트 카탈로그 |
/// | 지원 플랫폼 | 컴포넌트 페이지 frontmatter 의 `platforms` |
/// | 클래스 이름 | 페이지 frontmatter 의 `title` — 공개 API 스냅샷에 있는 이름만 |
/// | 예제 | 코드 레지스트리의 예제 — 스킬의 레퍼런스와 같은 글 |
///
/// 순수 Dart 다: 파일을 읽지 않고, 호출자가 글을 넘긴다. 같은 입력이면 항상
/// 같은 바이트를 낸다. `tool/gen_mcp_data.dart` 가 결과를
/// `packages/coui_mcp/data/components/` 에 쓰고,
/// `test/registry/mcp_data_sync_test.dart` 가 커밋된 파일과 견준다.
library;

import 'dart:convert';

import 'agent_skills.dart';
import 'component_catalog.dart';

/// MCP 서버가 아는 플랫폼 — 서버의 `target` 인자와 메타데이터의 키가 쓰는
/// 이름이다. 문서와 스킬은 Web 을 `web` 이라 부르고, 서버는 `jaspr` 라 부른다.
enum McpPlatform {
  /// Flutter — `coui_flutter`.
  flutter(skill: AgentSkill.flutter, key: 'flutter', label: 'Flutter'),

  /// Jaspr Web — `coui_web`.
  jaspr(skill: AgentSkill.web, key: 'jaspr', label: 'Jaspr');

  const McpPlatform({required this.skill, required this.key, required this.label});

  /// 같은 플랫폼의 스킬 — 패키지 이름과 예제의 출처다.
  final AgentSkill skill;

  /// 메타데이터의 `platforms` 키이자 예제 디렉터리의 이름.
  final String key;

  /// 예제 파일의 제목에 쓰는 이름.
  final String label;
}

/// 메타데이터 파일 — 출력 디렉터리 기준 경로.
const String kMcpMetadataPath = 'component_metadata.json';

/// [name] 컴포넌트의 [platform] 예제 파일 — 출력 디렉터리 기준 경로.
String mcpExamplesPath(McpPlatform platform, String name) => 'examples/${platform.key}/$name.md';

/// 카탈로그의 [slug] 가 서버에서 불리는 이름 — `-` 를 `_` 로 쓴다
/// (`date-picker` → `date_picker`). 서버의 URI 와 툴이 처음부터 이 꼴을 썼다.
String mcpComponentName(String slug) => slug.replaceAll('-', '_');

/// 페이지의 `title` 이 클래스 이름이 아닌 컴포넌트의 클래스 이름.
///
/// [reexportedFrom] 은 그 이름이 킷의 것이 아니라 배럴이 통째로 다시 내보내는
/// 라이브러리의 것일 때 적는다 — 스냅샷은 그런 이름을 하나씩 적지 않고
/// 라이브러리만 적는다.
class McpClassName {
  /// 클래스 이름을 만든다.
  const McpClassName(this.name, {this.reexportedFrom = const {}});

  /// 두 플랫폼이 함께 쓰는 클래스 이름.
  final String name;

  /// 플랫폼마다, 이 이름을 가져오는 라이브러리 — 킷이 직접 내보내면 없다.
  final Map<McpPlatform, String> reexportedFrom;
}

/// 페이지의 `title` 대신 쓰는 클래스 이름 — slug 마다.
///
/// 페이지 제목은 거의 모두 클래스 이름이다. 아닌 것만 여기에 적는다: 제목이
/// 약어이거나(`FAB`), 여러 클래스를 묶는 이름이거나(`Drag`), 킷이 아니라
/// Flutter 의 위젯인 경우다. 필요 없는 항목과 카탈로그에 없는 slug 는
/// [renderMcpComponentData] 가 실패시킨다.
const Map<String, McpClassName> kMcpClassNames = {
  'drag': McpClassName('DragScope'),
  'fab': McpClassName('Fab'),
  'formatter': McpClassName('TextInputFormatters'),
  'media-query': McpClassName('MediaQueryVisibility'),
  // Flutter 쪽 `Text` 는 Flutter 의 위젯이고, 배럴이 `widgets.dart` 를 다시
  // 내보내서 닿는다. Web 쪽 `Text` 는 킷의 것이다.
  'text': McpClassName('Text', reexportedFrom: {McpPlatform.flutter: 'package:flutter/widgets.dart'}),
};

/// 공개 API 스냅샷 한 파일(`tool/test/public_api/<패키지>/<패키지>.txt`)을 읽은
/// 것.
class PublicApiSnapshot {
  PublicApiSnapshot._(this.names, this._reexports);

  /// 스냅샷 원문 [text] 를 읽는다.
  ///
  /// `#` 으로 시작하는 줄과 빈 줄은 설명이다. `package:` 나 `dart:` 로 시작하는
  /// 줄은 다시 내보내는 라이브러리이고(`show 이름` · `hide 이름` 이 붙을 수
  /// 있다), 나머지 줄은 이름이다.
  factory PublicApiSnapshot.parse(String text) {
    final names = <String>{};
    final reexports = <String, List<({String? combinator, String? name})>>{};
    for (final raw in text.replaceAll('\r\n', '\n').split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (!line.startsWith('package:') && !line.startsWith('dart:')) {
        names.add(line);
        continue;
      }
      final parts = line.split(RegExp(r'\s+'));
      reexports.putIfAbsent(parts.first, () => []).add((
        combinator: parts.length > 1 ? parts[1] : null,
        name: parts.length > 2 ? parts[2] : null,
      ));
    }
    return PublicApiSnapshot._(names, reexports);
  }

  /// 이 라이브러리가 직접 내보내는 이름.
  final Set<String> names;

  final Map<String, List<({String? combinator, String? name})>> _reexports;

  /// [uri] 를 다시 내보내면서 [name] 을 가리지 않는지.
  ///
  /// 통째로 내보내거나 `show` 로 그 이름을 골랐으면 닿는다. `hide` 만 있으면
  /// 그 이름을 숨기지 않았을 때 닿는다. [uri] 가 그 이름을 실제로 갖는지는
  /// 스냅샷이 말하지 않는다 — 그것은 [kMcpClassNames] 를 적는 사람이 본다.
  bool reexports(String uri, String name) {
    final lines = _reexports[uri];
    if (lines == null) return false;
    if (lines.any((line) => line.combinator == null)) return true;
    if (lines.any((line) => line.combinator == 'show' && line.name == name)) return true;
    final hides = [
      for (final line in lines)
        if (line.combinator == 'hide') line.name,
    ];
    return hides.isNotEmpty && !hides.contains(name);
  }
}

/// MCP 데이터가 읽는 글 전부.
class McpDataSources {
  /// 소스를 만든다.
  const McpDataSources({required this.skills, required this.snapshots});

  /// 스킬이 읽는 것과 같은 글 — 페이지와 예제.
  final AgentSkillSources skills;

  /// 플랫폼마다 그 배럴의 공개 API 스냅샷 원문.
  final Map<McpPlatform, String> snapshots;
}

/// [platform] 배럴의 공개 API 스냅샷 경로 — 저장소 루트 기준.
String mcpSnapshotPath(McpPlatform platform) {
  final package = platform.skill.package;
  return 'tool/test/public_api/$package/$package.txt';
}

/// 컴포넌트 하나의 메타데이터 — `component_metadata.json` 의 항목이다.
class McpComponent {
  /// 항목을 만든다.
  const McpComponent({required this.reference, required this.name, required this.classNames});

  /// 스킬과 함께 쓰는 모델 — 카탈로그 엔트리, 그룹, 플랫폼별 예제.
  final ComponentReference reference;

  /// 서버에서 불리는 이름.
  final String name;

  /// 지원하는 플랫폼마다 그 클래스 이름.
  final Map<McpPlatform, String> classNames;

  /// 이 컴포넌트가 [platform] 을 지원하는지.
  bool supports(McpPlatform platform) => reference.examples.containsKey(platform.skill);

  /// 서버가 읽는 JSON 꼴. 키의 순서가 곧 파일에 쓰이는 순서다.
  Map<String, Object?> toJson() => {
    'name': name,
    'displayName': reference.entry.name,
    'description': reference.entry.llmsSummary,
    'category': reference.group.id,
    'documentation': reference.url,
    'platforms': {
      for (final platform in McpPlatform.values)
        platform.key: {
          'supported': supports(platform),
          'package': platform.skill.barrel,
          'className': classNames[platform],
          'exampleCount': reference.examples[platform.skill]?.length ?? 0,
        },
    },
  };
}

/// 카탈로그의 컴포넌트마다 [McpComponent] 를 만든다 — 카탈로그 순서대로.
///
/// 클래스 이름은 페이지의 `title` 이고, [kMcpClassNames] 에 적힌 slug 는 그
/// 이름이다. 그 이름이 그 플랫폼의 스냅샷에 없으면 실패한다 — 없는 클래스를
/// 에이전트에게 알려 주지 않는다.
List<McpComponent> buildMcpComponents(
  McpDataSources sources, {
  bool Function(DocsComponentEntry entry)? isDeprecated,
  Map<String, McpClassName> classNames = kMcpClassNames,
}) {
  final snapshots = <McpPlatform, PublicApiSnapshot>{};
  for (final platform in McpPlatform.values) {
    final text = sources.snapshots[platform];
    if (text == null) {
      throw FormatException('${mcpSnapshotPath(platform)}: ${platform.skill.package} 의 공개 API 스냅샷이 없다.');
    }
    snapshots[platform] = PublicApiSnapshot.parse(text);
  }

  final references = buildComponentReferences(sources.skills, isDeprecated: isDeprecated);
  final slugs = {for (final entry in kDocsComponentEntries) entry.slug};
  for (final slug in classNames.keys) {
    if (!slugs.contains(slug)) {
      throw FormatException('kMcpClassNames: `$slug` 는 카탈로그에 없는 컴포넌트다 — 그 항목을 지운다.');
    }
  }

  final components = <McpComponent>[];
  for (final reference in references) {
    final slug = reference.entry.slug;
    final path = componentPageContentPath(slug);

    final title = reference.pageTitle;
    if (title == null) throw FormatException('$path: frontmatter 에 `title` 이 없다.');
    final override = classNames[slug];
    final resolved = <McpPlatform, String>{};
    var needed = false;
    for (final platform in McpPlatform.values) {
      if (!reference.examples.containsKey(platform.skill)) continue;
      final snapshot = snapshots[platform]!;
      if (override == null) {
        if (!snapshot.names.contains(title)) {
          throw FormatException(
            '$path: `title` 의 `$title` 은 ${platform.skill.package} 가 내보내는 이름이 아니다 — '
            '제목을 클래스 이름으로 고치거나, kMcpClassNames 에 `$slug` 의 클래스 이름을 적는다.',
          );
        }
        resolved[platform] = title;
        continue;
      }
      final library = override.reexportedFrom[platform];
      final direct = snapshot.names.contains(override.name);
      if (library == null && !direct) {
        throw FormatException(
          'kMcpClassNames: `$slug` 의 `${override.name}` 은 ${platform.skill.package} 가 내보내는 이름이 아니다.',
        );
      }
      if (library != null && direct) {
        throw FormatException(
          'kMcpClassNames: `$slug` 의 `${override.name}` 은 ${platform.skill.package} 가 직접 내보낸다 — '
          '`reexportedFrom` 의 ${platform.key} 를 지운다.',
        );
      }
      if (library != null && !snapshot.reexports(library, override.name)) {
        throw FormatException(
          'kMcpClassNames: `$slug` 의 `${override.name}` 은 ${platform.skill.package} 가 '
          '`$library` 로 다시 내보내는 이름이 아니다.',
        );
      }
      // 제목이 그대로 답이면 이 항목은 필요 없다.
      if (override.name != title || library != null) needed = true;
      resolved[platform] = override.name;
    }
    if (override != null && !needed) {
      throw FormatException(
        'kMcpClassNames: `$slug` 의 항목은 필요 없다 — 페이지의 `title` 이 이미 `${override.name}` 이다.',
      );
    }
    components.add(McpComponent(reference: reference, name: mcpComponentName(slug), classNames: resolved));
  }
  return components;
}

/// MCP 데이터 파일 전부 — `packages/coui_mcp/data/components/` 기준 경로마다 그
/// 내용. 같은 [sources] 면 항상 같은 바이트를 낸다.
///
/// 어긋난 입력은 건너뛰지 않고 [FormatException] 으로 실패한다.
Map<String, String> renderMcpComponentData(
  McpDataSources sources, {
  bool Function(DocsComponentEntry entry)? isDeprecated,
  Map<String, McpClassName> classNames = kMcpClassNames,
}) {
  final components = buildMcpComponents(sources, isDeprecated: isDeprecated, classNames: classNames);
  final files = <String, String>{
    kMcpMetadataPath:
        '${const JsonEncoder.withIndent('  ').convert([for (final component in components) component.toJson()])}\n',
  };
  for (final component in components) {
    for (final platform in McpPlatform.values) {
      if (!component.supports(platform)) continue;
      files[mcpExamplesPath(platform, component.name)] = _renderExamples(platform, component);
    }
  }
  return files;
}

String _renderExamples(McpPlatform platform, McpComponent component) {
  final reference = component.reference;
  final buffer = StringBuffer()
    ..writeln('# ${reference.entry.name} examples for ${platform.label}')
    ..writeln()
    ..writeln(reference.entry.llmsSummary)
    ..writeln()
    ..writeln('- Package: `${platform.skill.package}`')
    ..writeln('- Class: `${component.classNames[platform]}`')
    ..writeln('- Documentation: ${reference.url}')
    ..writeln()
    ..writeln(kReferenceExamplesNote);
  writeReferenceExamples(buffer, reference.examples[platform.skill]!, level: 2);
  return buffer.toString();
}
