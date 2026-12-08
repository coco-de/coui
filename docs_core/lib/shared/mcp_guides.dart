/// MCP 서버(`packages/coui_mcp`)가 통째로 내주는 안내서 셋과 화면 패턴의 표를
/// 문서가 이미 지키는 것에서 굽는다.
///
/// 서버는 `coui://docs/llm-guide` · `coui://docs/quick-reference` ·
/// `coui://docs/common-patterns` 로 Markdown 파일 하나씩을 내준다. 손으로 쓴
/// 사본은 킷에 없는 이름(`PrimaryButton`)을 가르쳤다 — 킷이 바뀌어도 그대로
/// 남기 때문이다. 여기서는 컴포넌트 데이터([renderMcpComponentData])와 같은
/// 모델에서 굽는다:
///
/// | 파일 | 무엇 | 어디에서 |
/// |---|---|---|
/// | `llm_guide.md` | 설치 코드, 안내 페이지 링크, 컴포넌트 전부의 한 줄 | 빠른 시작 페이지 · 사이트의 탭 · 카탈로그 |
/// | `quick_reference.md` | 컴포넌트마다 서버에서 불리는 이름과 플랫폼별 클래스 이름 | 카탈로그 · 페이지의 `title` · 공개 API 스냅샷 |
/// | `common_patterns.md` | 화면 종류마다 그 화면을 이루는 컴포넌트의 기본 예제 | [kMcpPatterns] · 코드 레지스트리의 예제 |
/// | `patterns.json` | 화면 종류마다 이름, 제목, 한 문장, 컴포넌트의 이름 | [kMcpPatterns] |
///
/// `patterns.json` 은 글이 아니라 서버의 `list_patterns` · `generate_pattern`
/// 툴이 읽는 표다. 코드는 없다 — 툴이 컴포넌트의 예제 파일에서 가져온다.
///
/// 손으로 적는 것은 [kMcpPatterns] 하나다 — 어떤 화면을 어떤 컴포넌트로
/// 짓는지는 카탈로그에 없다. 그 표가 적는 것은 컴포넌트의 slug 뿐이고, 코드는
/// 모두 예제에서 온다.
///
/// **언어는 영문이다** — 스킬과 `llms.txt` 와 같은 AI 표면 정책이다.
///
/// 순수 Dart 다: 파일을 읽지 않고, 호출자가 글을 넘긴다. 같은 입력이면 항상
/// 같은 바이트를 낸다. `tool/gen_mcp_data.dart` 가 결과를
/// `packages/coui_mcp/data/docs/` 에 쓰고,
/// `test/registry/mcp_guides_sync_test.dart` 가 커밋된 파일과 견준다.
library;

import 'dart:convert';

import 'agent_skills.dart';
import 'component_catalog.dart';
import 'llms_txt.dart';
import 'mcp_component_data.dart';

/// 전체 안내서 — 출력 디렉터리 기준 경로. 서버가 `coui://docs/llm-guide` 로
/// 내준다.
const String kMcpLlmGuidePath = 'llm_guide.md';

/// 빠른 참조 — 출력 디렉터리 기준 경로. 서버가 `coui://docs/quick-reference`
/// 로 내준다.
const String kMcpQuickReferencePath = 'quick_reference.md';

/// 화면 패턴 — 출력 디렉터리 기준 경로. 서버가 `coui://docs/common-patterns`
/// 로 내준다.
const String kMcpCommonPatternsPath = 'common_patterns.md';

/// 화면 패턴의 표 — 출력 디렉터리 기준 경로. 서버의 패턴 툴이 읽는다.
const String kMcpPatternsPath = 'patterns.json';

/// 컴포넌트 하나의 한 플랫폼 예제를 내주는 리소스 — 안내서가 이 주소로
/// 보낸다. 서버가 등록한 템플릿과 같은 글이어야 한다(테스트가 견준다).
const String kMcpExamplesUriTemplate = 'coui://component/{name}/examples/{target}';

/// 컴포넌트 하나의 개요를 내주는 리소스 — 문서 주소가 거기 있다.
const String kMcpOverviewUriTemplate = 'coui://component/{name}/overview';

/// 화면 한 종류와 그 화면을 이루는 컴포넌트.
class McpPattern {
  /// 패턴을 만든다.
  const McpPattern({required this.title, required this.summary, required this.components});

  /// 섹션의 제목 — 화면의 종류.
  final String title;

  /// 그 화면이 무엇을 하는지 한 문장.
  final String summary;

  /// 그 화면을 이루는 컴포넌트의 slug — 보여 줄 순서대로.
  final List<String> components;

  /// 서버의 툴이 이 패턴을 부르는 이름 — [title] 의 소문자에서 영문자(`a`–`z`)와
  /// 숫자가 아닌 것을 `-` 하나로 바꾸고 앞뒤의 `-` 를 뗀 것
  /// (`Sign-in and sign-up` → `sign-in-and-sign-up`).
  String get name => title.toLowerCase().replaceAll(_notNameCharacters, '-').replaceAll(_edgeHyphens, '');
}

final RegExp _notNameCharacters = RegExp('[^a-z0-9]+');
final RegExp _edgeHyphens = RegExp(r'^-+|-+$');

/// 화면 패턴 — `common_patterns.md` 의 섹션이다.
///
/// 손으로 적는 것은 화면의 종류와 그 화면을 이루는 컴포넌트의 slug 다. 코드는
/// 적지 않는다 — 컴포넌트마다 문서의 기본 예제가 실린다. 카탈로그에 없거나
/// deprecated 인 slug, 두 번 적힌 slug, 컴포넌트가 없는 패턴은
/// [renderMcpGuides] 가 실패시킨다.
const List<McpPattern> kMcpPatterns = [
  McpPattern(
    title: 'Sign-in and sign-up',
    summary: 'A few fields that are validated, and a button that submits them.',
    components: ['form', 'text-field', 'checkbox', 'button'],
  ),
  McpPattern(
    title: 'Dashboard',
    summary: 'Figures to read at a glance, grouped into cards and sections.',
    components: ['stat', 'card', 'progress', 'tabs'],
  ),
  McpPattern(
    title: 'Profile',
    summary: 'Who someone is, and the facts about them.',
    components: ['avatar', 'description-card', 'badge'],
  ),
  McpPattern(
    title: 'List',
    summary: 'Rows of records, with paging and a state for when there are none.',
    components: ['table', 'pagination', 'empty-state'],
  ),
  McpPattern(
    title: 'Settings',
    summary: 'Preferences that are switched on and off, or picked from a few options.',
    components: ['switch-field', 'select', 'radio-group'],
  ),
  McpPattern(
    title: 'Search',
    summary: 'Finding an item or a command by typing.',
    components: ['command-search', 'autocomplete'],
  ),
  McpPattern(
    title: 'Confirmation and feedback',
    summary: 'Asking before an action, and saying what happened after it.',
    components: ['dialog', 'toast', 'alert'],
  ),
  McpPattern(
    title: 'App shell',
    summary: 'The frame every screen sits in: the bar at the top and the navigation.',
    components: ['scaffold', 'app-bar', 'navigation-bar'],
  ),
];

/// 안내서 파일 전부 — `packages/coui_mcp/data/docs/` 기준 경로마다 그 내용.
/// 같은 [sources] 면 항상 같은 바이트를 낸다.
///
/// 어긋난 입력은 건너뛰지 않고 [FormatException] 으로 실패한다.
Map<String, String> renderMcpGuides(
  McpDataSources sources, {
  bool Function(DocsComponentEntry entry)? isDeprecated,
  Map<String, McpClassName> classNames = kMcpClassNames,
  List<McpPattern> patterns = kMcpPatterns,
}) {
  final components = buildMcpComponents(sources, isDeprecated: isDeprecated, classNames: classNames);
  final setup = parseSetupSnippets(sources.skills.quickStart, path: kQuickStartContentPath);
  return {
    kMcpLlmGuidePath: _renderLlmGuide(components, setup),
    kMcpQuickReferencePath: _renderQuickReference(components),
    kMcpCommonPatternsPath: _renderCommonPatterns(components, patterns),
    kMcpPatternsPath: _renderPatternTable(components, patterns),
  };
}

/// 세 파일이 함께 여는 머리말 — 제목과 CoUI 한 문장.
StringBuffer _open(String title) => StringBuffer()
  ..writeln('# $title')
  ..writeln()
  ..writeln('> $kCouiSummary')
  ..writeln();

/// [component] 가 [platform] 에서 불리는 클래스 이름 — 그 플랫폼에 없으면
/// `—` 다.
String _classCell(McpComponent component, McpPlatform platform) {
  final name = component.classNames[platform];
  return name == null ? '—' : '`$name`';
}

/// [group] 에 놓인 컴포넌트 — 카탈로그 순서대로.
List<McpComponent> _membersOf(DocsComponentGroup group, List<McpComponent> components) => [
  for (final component in components)
    if (identical(component.reference.group, group)) component,
];

String _renderLlmGuide(List<McpComponent> components, List<SetupSnippet> setup) {
  final buffer = _open('CoUI guide for coding agents');
  for (final platform in McpPlatform.values) {
    buffer.writeln(
      '- ${platform.label}: the `${platform.skill.package}` package. '
      'Import one barrel, `${platform.skill.barrel}`.',
    );
  }
  buffer
    ..writeln('- $kCouiStyleRule')
    ..writeln('- $kCouiPagesLanguageNote')
    ..writeln()
    ..writeln('## How to use this guide')
    ..writeln()
    ..writeln('1. Set the app up once, as shown under Setup for your platform.')
    ..writeln(
      '2. Find the component under Components. Each line gives the name this '
      'server knows it by, its class on each platform, and what it is for.',
    )
    ..writeln(
      '3. Read its examples from `$kMcpExamplesUriTemplate`, where `{target}` is '
      '${[for (final platform in McpPlatform.values) '`${platform.key}`'].join(' or ')}. '
      'They are the examples that the documentation page runs, each with the '
      'imports of its file.',
    )
    ..writeln(
      '4. Write code with the names you find there. Do not guess a class '
      'name. If the examples do not show what you need, read the '
      'documentation page the component links to.',
    )
    ..writeln()
    ..writeln('## Setup')
    ..writeln()
    ..writeln(kSetupNote);
  for (final platform in McpPlatform.values) {
    final steps = [
      for (final snippet in setup)
        if (snippet.platform == null || snippet.platform == platform.skill.platform) snippet,
    ];
    if (!steps.any((snippet) => snippet.platform == platform.skill.platform)) {
      throw FormatException(
        '$kQuickStartContentPath: `<TabItem value="${platform.skill.platform}">` 안에 코드가 없다 — '
        '$kMcpLlmGuidePath 의 ${platform.label} 설치 안내가 비게 된다.',
      );
    }
    buffer
      ..writeln()
      ..writeln('### ${platform.label}');
    writeSetupSnippets(buffer, steps);
  }
  buffer
    ..writeln()
    ..writeln('## Guides')
    ..writeln();
  writeGuideLinks(buffer);
  buffer
    ..writeln()
    ..writeln('## Components')
    ..writeln();

  for (final group in kDocsComponentGroups) {
    final members = _membersOf(group, components);
    if (members.isEmpty) continue;
    buffer
      ..writeln('### ${group.title}')
      ..writeln();
    final description = group.description;
    if (description != null) {
      buffer
        ..writeln(description)
        ..writeln();
    }
    for (final component in members) {
      final reference = component.reference;
      final classes = [
        for (final platform in McpPlatform.values)
          if (component.classNames[platform] case final name?) '${platform.label} `$name`',
      ];
      buffer.writeln(
        '- [${reference.entry.name}](${reference.url}) '
        '(`${component.name}`; ${classes.join(', ')}): ${reference.entry.llmsSummary}',
      );
    }
    buffer.writeln();
  }
  return '${buffer.toString().trimRight()}\n';
}

String _renderQuickReference(List<McpComponent> components) {
  final buffer = _open('CoUI quick reference')
    ..writeln('| Platform | Package | Import | `target` |')
    ..writeln('|---|---|---|---|');
  for (final platform in McpPlatform.values) {
    buffer.writeln(
      '| ${platform.label} | `${platform.skill.package}` | `${platform.skill.barrel}` | `${platform.key}` |',
    );
  }
  buffer
    ..writeln()
    ..writeln(
      'Each row below is one component: the name this server knows it by, '
      'and its class on each platform. `—` means the platform does not have '
      'it. Read the examples of a component from `$kMcpExamplesUriTemplate`, '
      'and its documentation address from `$kMcpOverviewUriTemplate`.',
    )
    ..writeln()
    ..writeln(kCouiStyleRule)
    ..writeln();

  for (final group in kDocsComponentGroups) {
    final members = _membersOf(group, components);
    if (members.isEmpty) continue;
    buffer
      ..writeln('## ${group.title}')
      ..writeln()
      ..writeln('| Name | Component | ${[for (final platform in McpPlatform.values) platform.label].join(' | ')} |')
      ..writeln('|---|---|${'---|' * McpPlatform.values.length}');
    for (final component in members) {
      final cells = [
        '`${component.name}`',
        component.reference.entry.name,
        for (final platform in McpPlatform.values) _classCell(component, platform),
      ];
      buffer.writeln('| ${cells.join(' | ')} |');
    }
    buffer.writeln();
  }
  return '${buffer.toString().trimRight()}\n';
}

/// 서버가 읽는 패턴의 표 — 패턴마다 이름, 제목, 한 문장, 컴포넌트가 서버에서
/// 불리는 이름. 표의 검사는 [_renderCommonPatterns] 가 먼저 한다.
///
/// 서버는 이름을 구분자 없이 견준다. 그래서 제목이 달라도 그 키가 같은 두
/// 패턴은 실패시킨다.
String _renderPatternTable(List<McpComponent> components, List<McpPattern> patterns) {
  final bySlug = {for (final component in components) component.reference.entry.slug: component};
  final keys = <String, String>{};
  for (final pattern in patterns) {
    final key = pattern.name.replaceAll('-', '');
    if (key.isEmpty) {
      throw FormatException('kMcpPatterns: `${pattern.title}` 에서 이름을 만들 수 없다 — 제목에 영문자나 숫자를 둔다.');
    }
    final other = keys[key];
    if (other != null) {
      throw FormatException(
        'kMcpPatterns: `$other` 와 `${pattern.title}` 의 이름이 같다(`${pattern.name}`) — 서버가 둘을 가르지 못한다.',
      );
    }
    keys[key] = pattern.title;
  }
  return '${const JsonEncoder.withIndent('  ').convert([
    for (final pattern in patterns) {
        'name': pattern.name,
        'title': pattern.title,
        'summary': pattern.summary,
        'components': [for (final slug in pattern.components) bySlug[slug]!.name],
      },
  ])}\n';
}

String _renderCommonPatterns(List<McpComponent> components, List<McpPattern> patterns) {
  final bySlug = {for (final component in components) component.reference.entry.slug: component};
  final used = <String>{};
  final buffer = _open('CoUI common patterns')
    ..writeln(
      'What common screens are built from. Each section names a kind of '
      'screen and the components it is usually made of, and shows the '
      'default example of each, with the imports of its file.',
    )
    ..writeln()
    ..writeln(
      'An example shows one component, not a finished screen. The other '
      'examples of a component are at `$kMcpExamplesUriTemplate`.',
    );

  for (final pattern in patterns) {
    if (pattern.components.isEmpty) {
      throw FormatException('kMcpPatterns: `${pattern.title}` 에 컴포넌트가 없다.');
    }
    buffer
      ..writeln()
      ..writeln('## ${pattern.title}')
      ..writeln()
      ..writeln(pattern.summary);
    for (final slug in pattern.components) {
      final component = bySlug[slug];
      if (component == null) {
        throw FormatException(
          'kMcpPatterns: `${pattern.title}` 의 `$slug` 는 카탈로그에 없거나 deprecated 인 컴포넌트다 — '
          '그 slug 를 지우거나 고친다.',
        );
      }
      if (!used.add(slug)) {
        throw FormatException('kMcpPatterns: `$slug` 가 두 번 적혀 있다 — 한 패턴에만 둔다.');
      }
      final reference = component.reference;
      buffer
        ..writeln()
        ..writeln('### ${reference.entry.name}')
        ..writeln()
        ..writeln(reference.entry.llmsSummary)
        ..writeln()
        ..writeln('- Name: `${component.name}`')
        ..writeln('- Documentation: ${reference.url}');
      for (final platform in McpPlatform.values) {
        final examples = reference.examples[platform.skill];
        if (examples == null) continue;
        // 기본 예제가 맨 앞이다 — [buildComponentReferences] 가 그렇게 놓는다.
        final source = examples.first.source;
        final fence = fenceFor(source);
        buffer
          ..writeln()
          ..writeln('#### ${platform.label}')
          ..writeln()
          ..writeln('${fence}dart')
          ..writeln(source)
          ..writeln(fence);
      }
    }
  }
  return buffer.toString();
}
