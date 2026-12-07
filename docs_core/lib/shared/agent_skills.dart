/// 에이전트 스킬 — 코딩 에이전트가 CoUI 코드를 쓰기 전에 읽는 안내.
/// **카탈로그 · 페이지 · 예제에서 파생**한다.
///
/// 손으로 쓴 스킬은 킷에 없는 이름(`PrimaryButton`)을 가르쳤다. 손으로
/// 관리하는 사본은 원본이 바뀌어도 그대로 남기 때문이다. 그래서 스킬이 담는
/// 것은 파생할 수 있는 것뿐이다.
///
/// - 카탈로그의 이름과 영문 한 줄 요약 ([kDocsComponentGroups]).
/// - 페이지 frontmatter 의 지원 플랫폼과 관련 컴포넌트.
/// - 문서 프리뷰가 실행하는 예제의 코드와 그 파일의 `import`.
/// - 빠른 시작 페이지가 플랫폼 탭에서 보여 주는 설치 코드.
///
/// 어떤 변형을 언제 쓰는지 같은 산문은 한국어 본문에 있고 여기로 옮기지
/// 않는다 — 레퍼런스가 그 페이지로 링크한다.
///
/// **플랫폼마다 스킬 하나다** ([AgentSkill]). 스킬의 `SKILL.md` 는 색인이고,
/// 컴포넌트마다 `references/<slug>.md` 가 하나씩 있다. 에이전트는 색인에서
/// 컴포넌트를 찾아 그 레퍼런스만 연다. 컴포넌트마다 스킬을 두면 스킬 설명
/// 백수십 개가 항상 컨텍스트에 실리고, 두 플랫폼을 한 파일에 두면 Flutter
/// 앱을 고치는 에이전트가 Jaspr 코드를 함께 읽는다.
///
/// **언어는 영문이다** — `llms.txt` 와 같은 AI 표면 정책이다. 코드는 예제
/// 그대로라 그 안의 주석과 문자열 리터럴은 예제의 언어다.
///
/// 순수 Dart 다(jaspr · Flutter import 없음, 파일을 읽지 않는다). 읽을 글은
/// 부르는 쪽이 [AgentSkillSources] 로 넘긴다. 생성기
/// `tool/gen_agent_skills.dart` 가 결과를 `packages/coui/skills/` 에 쓰고,
/// `test/registry/agent_skills_sync_test.dart` 가 커밋된 파일이 같은지
/// 게이트한다.
library;

import 'component_catalog.dart';
import 'docs_navigation.dart';
import 'llms_txt.dart';

/// 플랫폼마다 하나씩 있는 스킬.
enum AgentSkill {
  /// Flutter — `coui_flutter`.
  flutter(
    id: 'coui-flutter',
    platform: 'flutter',
    package: 'coui_flutter',
    title: 'CoUI for Flutter',
    target: 'a Flutter app',
  ),

  /// Jaspr Web — `coui_web`.
  web(
    id: 'coui-web',
    platform: 'web',
    package: 'coui_web',
    title: 'CoUI for Jaspr',
    target: 'a Jaspr web app',
  );

  const AgentSkill({
    required this.id,
    required this.platform,
    required this.package,
    required this.title,
    required this.target,
  });

  /// 스킬 이름 — 디렉터리 이름이자 `SKILL.md` frontmatter 의 `name`. 패키지
  /// 이름의 `_` 를 `-` 로 바꾼 것이다: 펜스 검사(`tool/doc_fences.dart`)가 이
  /// 이름으로 스킬의 플랫폼을 안다.
  final String id;

  /// 페이지 frontmatter 의 `platforms` 와 탭의 `value` 가 이 플랫폼을 가리키는
  /// 값.
  final String platform;

  /// 이 플랫폼의 패키지.
  final String package;

  /// `SKILL.md` 의 제목.
  final String title;

  /// 이 스킬을 쓰는 코드가 놓이는 곳 — 설명 문장에 들어간다.
  final String target;

  /// 이 플랫폼의 배럴.
  String get barrel => 'package:$package/$package.dart';

  /// `SKILL.md` frontmatter 의 `description` — 에이전트가 이 스킬을 열지
  /// 정하는 문장이다. YAML 한 줄 값이라 `: ` 와 ` #` 을 쓰지 않는다.
  String get description =>
      'Build UI with CoUI in $target, using the $package package. '
      'Shows how to set the app up, indexes every CoUI component with a '
      'one-line summary, and routes to a reference that holds the examples '
      'its documentation page runs. Use when adding, choosing or wiring a '
      'CoUI component in $target.';
}

/// 스킬을 만드는 데 읽는 글 전부. 파일은 부르는 쪽이 읽는다.
class AgentSkillSources {
  /// 읽을 글을 묶는다.
  const AgentSkillSources({required this.pages, required this.examples, required this.quickStart});

  /// 컴포넌트 페이지 원문 — slug 마다.
  final Map<String, String> pages;

  /// 플랫폼마다, 컴포넌트 slug 마다 그 예제 — 코드 레지스트리의 변형 순서대로.
  final Map<AgentSkill, Map<String, List<SkillExample>>> examples;

  /// 빠른 시작 페이지 원문.
  final String quickStart;
}

/// 문서 프리뷰가 실행하는 예제 하나 — 코드 레지스트리의 `switch` 팔 하나에
/// 대응한다.
class SkillExample {
  /// 예제를 만든다.
  const SkillExample({required this.variants, required this.file, required this.code, this.imports = const []});

  /// 이 팔이 받는 변형 이름 — `null` 은 기본(`_`)이다.
  final List<String?> variants;

  /// 예제 파일 — 플랫폼의 예제 디렉터리 기준. 변형 둘이 같은 파일을 가리키면
  /// 같은 예제다.
  final String file;

  /// 그 파일의 `import` — 쓰인 순서대로.
  final List<SkillImport> imports;

  /// 보여 줄 코드 — 생성된 코드 샘플과 같은 글이다.
  final String code;
}

/// 예제 파일의 `import` 지시문 하나.
class SkillImport {
  /// 지시문을 만든다.
  const SkillImport({required this.uri, required this.directive});

  /// 가리키는 곳 — `package:coui_flutter/coui_flutter.dart`.
  final String uri;

  /// 파일에 쓰인 그대로 — `import '…' as prefix show Name;`.
  final String directive;
}

/// 스킬 파일 전부 — `packages/coui/skills/` 기준 경로마다 그 내용. 같은
/// [sources] 면 항상 같은 바이트를 낸다.
///
/// 어긋난 입력은 건너뛰지 않고 [FormatException] 으로 실패한다 — 빠진
/// 컴포넌트나 빠진 설치 단계는 스킬에서 드러나지 않기 때문이다.
///
/// [isDeprecated] 가 참인 컴포넌트는 싣지 않는다. 주지 않으면 소스에서 읽은
/// deprecation 상태([DocsComponentEntryDeprecation.isDeprecated])를 쓴다.
Map<String, String> renderAgentSkills(
  AgentSkillSources sources, {
  bool Function(DocsComponentEntry entry)? isDeprecated,
}) {
  final references = buildComponentReferences(sources, isDeprecated: isDeprecated);
  final setup = parseSetupSnippets(sources.quickStart, path: kQuickStartContentPath);

  final files = <String, String>{};
  for (final skill in AgentSkill.values) {
    final own = [
      for (final reference in references)
        if (reference.examples.containsKey(skill)) reference,
    ];
    final steps = [
      for (final snippet in setup)
        if (snippet.platform == null || snippet.platform == skill.platform) snippet,
    ];
    if (!steps.any((snippet) => snippet.platform == skill.platform)) {
      throw FormatException(
        '$kQuickStartContentPath: `<TabItem value="${skill.platform}">` 안에 코드가 없다 — '
        '${skill.id} 스킬의 설치 안내가 비게 된다.',
      );
    }

    final slugs = {for (final reference in own) reference.entry.slug};
    files['${skill.id}/SKILL.md'] = _renderIndex(skill, own, steps);
    for (final reference in own) {
      files['${skill.id}/references/${reference.entry.slug}.md'] = _renderReference(skill, reference, slugs);
    }
  }
  return files;
}

// ---------------------------------------------------------------------------
// 컴포넌트
// ---------------------------------------------------------------------------

/// 컴포넌트 페이지의 frontmatter 에서 스킬과 MCP 데이터가 읽는 값.
class ComponentPageFacts {
  /// 값을 만든다.
  const ComponentPageFacts({required this.platforms, this.related = const [], this.title});

  /// `platforms:` — 이 컴포넌트를 지원하는 플랫폼 (`flutter`, `web`).
  final List<String> platforms;

  /// `related:` — 관련 컴포넌트의 slug.
  final List<String> related;

  /// `title:` — 페이지의 제목. 대부분 그 컴포넌트의 클래스 이름이다. 스킬은
  /// 쓰지 않고, MCP 데이터가 클래스 이름으로 읽는다.
  final String? title;
}

final RegExp _frontmatterField = RegExp(r'^([A-Za-z_]+):(.*)$');
final RegExp _flowList = RegExp(r'^\[(.*)\]$');

/// 컴포넌트 페이지 원문 [markdown] 의 frontmatter 를 읽는다. [path] 는 실패
/// 메시지에 쓴다.
///
/// `platforms` 와 `related` 는 `[a, b]` 꼴 한 줄이어야 한다. 모든 페이지가
/// 그렇게 쓰고, 다른 꼴을 빈 목록으로 읽으면 그 컴포넌트가 스킬에서 조용히
/// 빠진다. 그래서 읽지 못하는 값은 실패한다. `platforms` 는 필수다.
ComponentPageFacts parseComponentPageFacts(String markdown, {required String path}) {
  final text = markdown.replaceAll('\r\n', '\n');
  final end = text.startsWith('---\n') ? text.indexOf('\n---', 3) : -1;
  if (end < 0) throw FormatException('$path: frontmatter 가 없다.');

  final fields = <String, String>{};
  for (final line in text.substring(3, end).split('\n')) {
    final match = _frontmatterField.firstMatch(line);
    if (match != null) fields[match[1]!] = match[2]!.trim();
  }

  List<String>? list(String key) {
    final value = fields[key];
    if (value == null) return null;
    final match = _flowList.firstMatch(value);
    if (match == null) {
      throw FormatException('$path: `$key` 는 `[a, b]` 꼴 한 줄이어야 한다 — `$key: $value`.');
    }
    return [
      for (final item in match[1]!.split(','))
        if (item.trim().isNotEmpty) item.trim(),
    ];
  }

  final platforms = list('platforms');
  if (platforms == null) {
    throw FormatException('$path: frontmatter 에 `platforms` 가 없다.');
  }
  if (platforms.isEmpty) throw FormatException('$path: `platforms` 가 비어 있다.');
  final title = fields['title'];
  return ComponentPageFacts(
    platforms: platforms,
    related: list('related') ?? const [],
    title: title == null || title.isEmpty ? null : title,
  );
}

/// 레퍼런스에 실리는 예제 하나 — 같은 파일을 가리키는 변형을 하나로 묶은 것.
class ReferenceExample {
  /// 예제를 만든다.
  const ReferenceExample({
    required this.isDefault,
    required this.variants,
    required this.imports,
    required this.code,
  });

  /// 코드 레지스트리가 변형 이름 없이 돌려주는 예제인지.
  final bool isDefault;

  /// 이 예제를 가리키는 변형 이름 — 레지스트리 순서대로.
  final List<String> variants;

  /// 예제 파일의 `import` 지시문 — 쓰인 그대로.
  final List<String> imports;

  /// 예제의 코드.
  final String code;

  /// 레퍼런스에서 이 예제의 제목.
  String get heading {
    final names = [for (final variant in variants) '`$variant`'].join(', ');
    if (!isDefault) return names;
    return names.isEmpty ? 'Default' : 'Default ($names)';
  }

  /// 붙여 넣으면 그대로 파일이 되는 글 — `import` 다음에 코드.
  String get source => imports.isEmpty ? code : '${imports.join('\n')}\n\n$code';
}

/// 스킬이 한 컴포넌트에 대해 아는 것.
class ComponentReference {
  /// 레퍼런스를 만든다.
  const ComponentReference({
    required this.entry,
    required this.group,
    required this.examples,
    this.related = const [],
    this.pageTitle,
  });

  /// 카탈로그 엔트리 — 이름, slug, 영문 요약.
  final DocsComponentEntry entry;

  /// 이 컴포넌트가 놓인 카탈로그 그룹 — 색인의 섹션이다.
  final DocsComponentGroup group;

  /// 지원하는 플랫폼마다 그 예제 — 기본 예제가 맨 앞이다. 키가 곧 지원
  /// 플랫폼이다.
  final Map<AgentSkill, List<ReferenceExample>> examples;

  /// 관련 컴포넌트 — 페이지에 적힌 순서대로. 레퍼런스가 없는 컴포넌트(다른
  /// 플랫폼에만 있거나 deprecated)는 그 스킬의 레퍼런스가 링크하지 않는다.
  final List<DocsComponentEntry> related;

  /// 페이지 frontmatter 의 `title` — 없으면 null. 카탈로그의 이름
  /// ([DocsComponentEntry.name])과 다른 값이다: 대부분 클래스 이름이다.
  final String? pageTitle;

  /// 이 컴포넌트의 문서 페이지.
  String get url => '$kDocsSiteOrigin/components/${entry.slug}';
}

/// 카탈로그의 컴포넌트마다 [ComponentReference] 를 만든다 — 카탈로그 순서대로.
///
/// deprecated 컴포넌트는 뺀다: 새 코드가 쓰지 말아야 할 것을 에이전트에게
/// 예제로 보여 주지 않는다.
///
/// 페이지가 말하는 플랫폼과 예제가 있는 플랫폼은 같아야 한다. 어긋나면 그
/// 컴포넌트가 한쪽 스킬에서 조용히 빠지므로 실패한다.
List<ComponentReference> buildComponentReferences(
  AgentSkillSources sources, {
  bool Function(DocsComponentEntry entry)? isDeprecated,
}) {
  final deprecated = isDeprecated ?? (DocsComponentEntry entry) => entry.isDeprecated;
  final bySlug = {for (final entry in kDocsComponentEntries) entry.slug: entry};
  final skillOf = {for (final skill in AgentSkill.values) skill.platform: skill};
  final references = <ComponentReference>[];

  for (final group in kDocsComponentGroups) {
    for (final entry in group.items) {
      if (deprecated(entry)) continue;
      final slug = entry.slug;
      final path = componentPageContentPath(slug);
      final page = sources.pages[slug];
      if (page == null) throw FormatException('$path: 카탈로그의 `$slug` 에 페이지가 없다.');
      final facts = parseComponentPageFacts(page, path: path);

      final examples = <AgentSkill, List<ReferenceExample>>{};
      for (final platform in facts.platforms) {
        final skill = skillOf[platform];
        if (skill == null) {
          throw FormatException(
            '$path: `platforms` 의 `$platform` 은 모르는 플랫폼이다 — ${skillOf.keys.join(', ')} 중 하나여야 한다.',
          );
        }
        if (examples.containsKey(skill)) {
          throw FormatException('$path: `platforms` 에 `$platform` 이 두 번 있다.');
        }
        final arms = sources.examples[skill]?[slug];
        if (arms == null || arms.isEmpty) {
          throw FormatException('$path: `platforms` 에 `$platform` 이 있는데 그 플랫폼의 예제가 없다.');
        }
        examples[skill] = _examplesOf(arms, where: '$slug (${skill.platform})');
      }
      for (final skill in AgentSkill.values) {
        if (!examples.containsKey(skill) && (sources.examples[skill]?[slug]?.isNotEmpty ?? false)) {
          throw FormatException(
            '$path: `platforms` 에 `${skill.platform}` 이 없는데 그 플랫폼의 예제가 있다 — '
            '플랫폼을 적거나, 그 예제를 코드 레지스트리에서 뺀다.',
          );
        }
      }

      final related = <DocsComponentEntry>[];
      for (final other in facts.related) {
        final target = bySlug[other];
        if (target == null) {
          throw FormatException('$path: `related` 의 `$other` 는 카탈로그에 없는 컴포넌트다.');
        }
        related.add(target);
      }

      references.add(
        ComponentReference(
          entry: entry,
          group: group,
          examples: examples,
          related: related,
          pageTitle: facts.title,
        ),
      );
    }
  }
  return references;
}

/// 컴포넌트 페이지의 원문 경로 — docs_core 패키지 루트 기준.
String componentPageContentPath(String slug) => 'content/components/$slug.md';

/// 문서의 예제만 쓸 수 있는 코드가 사는 패키지 — 이 패키지다.
const String _kDocsPackage = 'docs_core';

/// 독자가 그대로 쓸 수 있는 `import` 인지 — SDK 이거나, 문서 밖의 패키지다.
/// 상대 경로와 이 패키지의 파일은 문서의 예제만 쓸 수 있다.
bool _isPortable(String uri) =>
    uri.startsWith('dart:') || (uri.startsWith('package:') && !uri.startsWith('package:$_kDocsPackage/'));

/// 코드 레지스트리의 변형 [arms] 를 레퍼런스의 예제로 묶는다.
///
/// - 같은 파일을 가리키는 변형은 예제 하나다.
/// - 기본 예제가 맨 앞이고, 나머지는 레지스트리 순서다.
/// - 문서의 코드를 `import` 하는 예제는 뺀다 — 독자가 붙여 넣어도 컴파일되지
///   않는다. 기본 예제가 그런 예제면 실패한다: 레퍼런스에는 기본 예제가
///   있어야 한다.
List<ReferenceExample> _examplesOf(List<SkillExample> arms, {required String where}) {
  final byFile = <String, List<SkillExample>>{};
  for (final arm in arms) {
    byFile.putIfAbsent(arm.file, () => []).add(arm);
  }
  if (arms.expand((arm) => arm.variants).where((variant) => variant == null).length != 1) {
    throw FormatException('$where: 기본 예제는 정확히 하나여야 한다.');
  }

  final examples = <ReferenceExample>[];
  for (final MapEntry(key: file, value: group) in byFile.entries) {
    final first = group.first;
    final isDefault = group.any((arm) => arm.variants.contains(null));
    final internal = [
      for (final import in first.imports)
        if (!_isPortable(import.uri)) import.uri,
    ];
    if (internal.isNotEmpty) {
      if (isDefault) {
        throw FormatException(
          '$where: 기본 예제 $file 이 문서의 코드를 import 한다 — ${internal.join(', ')}. '
          '스킬은 독자가 그대로 쓸 수 있는 예제만 싣는다.',
        );
      }
      continue;
    }
    final example = ReferenceExample(
      isDefault: isDefault,
      variants: [
        for (final arm in group)
          for (final variant in arm.variants) ?variant,
      ],
      imports: [for (final import in first.imports) import.directive],
      code: first.code,
    );
    if (isDefault) {
      examples.insert(0, example);
    } else {
      examples.add(example);
    }
  }
  return examples;
}

// ---------------------------------------------------------------------------
// 설치
// ---------------------------------------------------------------------------

/// 빠른 시작 페이지의 원문 경로 — docs_core 패키지 루트 기준.
final String kQuickStartContentPath = 'content${kDocsQuickStartPage.path}.md';

/// 빠른 시작 페이지가 보여 주는 코드 한 조각.
class SetupSnippet {
  /// 조각을 만든다.
  const SetupSnippet({required this.language, required this.code, this.title, this.platform});

  /// 펜스의 언어 — `bash`, `dart`. 적지 않았으면 빈 문자열이다.
  final String language;

  /// `<Code title="main.dart">` 의 제목.
  final String? title;

  /// 이 조각이 놓인 플랫폼 탭의 `value`. 탭 밖이면 `null` 이고, 모든 플랫폼에
  /// 보인다.
  final String? platform;

  /// 코드 — 쓰인 그대로.
  final String code;
}

// 문서 사이트가 코드 블록을 읽는 모양 그대로다. 펜스는 CommonMark 의 것이고,
// `<Code>` 블록은 `lib/markdown/code_tag_block_syntax.dart` 의 두 줄이다 —
// 여는 태그가 한 줄을 혼자 쓰고, 닫는 태그도 한 줄을 혼자 쓴다.
final RegExp _fenceOpen = RegExp(r'^[ \t]*(`{3,}|~{3,})[ \t]*([^`]*)$');
final RegExp _codeOpen = RegExp(r'^ {0,3}<Code((?:\s[^>]*)?)>\s*$');
final RegExp _codeClose = RegExp(r'^\s*</Code>\s*$');
final RegExp _tabTag = RegExp(r'<TabItem\b([^>]*)>|</TabItem>|</Tabs>');
final RegExp _attribute = RegExp(r'''([^\s"'=<>/]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>]+)))?''');

Map<String, String> _attributesOf(String source) => {
  for (final match in _attribute.allMatches(source)) match[1]!: match[2] ?? match[3] ?? match[4] ?? '',
};

/// 페이지 원문 [markdown] 의 코드 블록을 순서대로 읽는다 — 펜스와 `<Code>`
/// 블록 둘 다. [path] 는 실패 메시지에 쓴다.
///
/// `<TabItem value="flutter">` 나 `<TabItem value="web">` 안의 블록은 그
/// 플랫폼의 것이고, 그 밖의 블록은 모든 플랫폼의 것이다. 닫히지 않는 블록은
/// 실패한다 — 페이지의 나머지가 통째로 코드로 읽힌다.
List<SetupSnippet> parseSetupSnippets(String markdown, {required String path}) {
  final platforms = {for (final skill in AgentSkill.values) skill.platform};
  final lines = markdown.replaceAll('\r\n', '\n').split('\n');
  final snippets = <SetupSnippet>[];
  String? tab;
  var index = 0;
  while (index < lines.length) {
    final line = lines[index];
    final tag = _codeOpen.firstMatch(line);
    final fence = tag == null ? _fenceOpen.firstMatch(line) : null;
    if (tag == null && fence == null) {
      for (final match in _tabTag.allMatches(line)) {
        final value = match[1] == null ? null : _attributesOf(match[1]!)['value'];
        tab = platforms.contains(value) ? value : null;
      }
      index++;
      continue;
    }

    final RegExp close;
    if (fence != null) {
      final marker = fence[1]!;
      close = RegExp('^[ \\t]*${RegExp.escape(marker[0])}{${marker.length},}[ \\t]*\$');
    } else {
      close = _codeClose;
    }
    var end = index + 1;
    while (end < lines.length && !close.hasMatch(lines[end])) {
      end++;
    }
    if (end == lines.length) {
      throw FormatException('$path:${index + 1}: 이 코드 블록이 닫히지 않는다.');
    }

    final attributes = tag == null ? const <String, String>{} : _attributesOf(tag[1]!);
    snippets.add(
      SetupSnippet(
        language: fence != null ? fence[2]!.trim().split(RegExp(r'\s+')).first : attributes['language'] ?? '',
        title: attributes['title'],
        platform: tab,
        code: lines.sublist(index + 1, end).join('\n'),
      ),
    );
    index = end + 1;
  }
  return snippets;
}

// ---------------------------------------------------------------------------
// 글
// ---------------------------------------------------------------------------

/// 스킬 색인에 싣는 문서 탭 — 설치와 테마처럼 컴포넌트 하나에 속하지 않는
/// 안내가 여기 있다.
const List<String> _guideTabIds = ['getting-started', 'foundations'];

String _renderIndex(AgentSkill skill, List<ComponentReference> references, List<SetupSnippet> setup) {
  final others = [
    for (final other in AgentSkill.values)
      if (other != skill) 'For ${other.target}, use the `${other.id}` skill.',
  ];
  final buffer = StringBuffer()
    ..writeln('---')
    ..writeln('name: ${skill.id}')
    ..writeln('description: ${skill.description}')
    ..writeln('---')
    ..writeln()
    ..writeln('# ${skill.title}')
    ..writeln()
    ..writeln('> $kCouiSummary')
    ..writeln()
    ..writeln('This skill covers `${skill.package}`. ${others.join(' ')}')
    ..writeln()
    ..writeln('- Import one barrel: `${skill.barrel}`.')
    ..writeln('- $kCouiStyleRule')
    ..writeln('- $kCouiPagesLanguageNote')
    ..writeln()
    ..writeln('## How to use this skill')
    ..writeln()
    ..writeln('1. Set the app up once, as shown under Setup.')
    ..writeln('2. Find the component under Components. Each line gives its name and what it is for.')
    ..writeln(
      '3. Open its reference under `references/`. It holds the examples that '
      'the documentation page runs, each with the imports of its file.',
    )
    ..writeln(
      '4. Write code with the names you find there. Do not guess a class '
      'name. If the reference does not show what you need, read the '
      'documentation page it links to.',
    )
    ..writeln()
    ..writeln('## Setup')
    ..writeln()
    ..writeln(kSetupNote);
  writeSetupSnippets(buffer, setup);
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
    final members = [
      for (final reference in references)
        if (identical(reference.group, group)) reference,
    ];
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
    for (final reference in members) {
      final entry = reference.entry;
      buffer.writeln('- [${entry.name}](references/${entry.slug}.md): ${entry.llmsSummary}');
    }
    buffer.writeln();
  }
  return '${buffer.toString().trimRight()}\n';
}

/// 설치 코드 앞에 놓는 한 줄 — 코드가 어디에서 왔는지.
final String kSetupNote =
    'The code of the [quick start]($kDocsSiteOrigin${kDocsQuickStartPage.path}), in the order of its steps.';

/// 빠른 시작의 코드 [snippets] 를 순서대로 [sink] 에 쓴다 — 조각마다 빈 줄,
/// 제목이 있으면 그 제목, 그리고 펜스.
///
/// 스킬의 색인과 MCP 서버의 안내서가 같은 함수로 쓴다 — 두 곳이 보여 주는
/// 설치 코드가 같은 글이다.
void writeSetupSnippets(StringSink sink, List<SetupSnippet> snippets) {
  for (final snippet in snippets) {
    final fence = fenceFor(snippet.code);
    sink.writeln();
    if (snippet.title case final title?) {
      sink
        ..writeln('`$title`')
        ..writeln();
    }
    sink
      ..writeln('$fence${snippet.language}')
      ..writeln(snippet.code)
      ..writeln(fence);
  }
}

/// 컴포넌트 하나에 속하지 않는 안내 페이지의 링크를 [sink] 에 쓴다 — 설치와
/// 테마 같은 것이다. 사이트의 탭 구조에서 읽는다.
void writeGuideLinks(StringSink sink) {
  for (final tab in kDocsNavTabs) {
    if (!_guideTabIds.contains(tab.id)) continue;
    for (final page in tab.pages) {
      final note = page.englishDescription;
      final link = '[${page.englishLabel}]($kDocsSiteOrigin${page.path})';
      sink.writeln(note == null ? '- $link' : '- $link: $note');
    }
  }
}

String _renderReference(AgentSkill skill, ComponentReference reference, Set<String> available) {
  final entry = reference.entry;
  final related = [
    for (final other in reference.related)
      if (available.contains(other.slug) && other.slug != entry.slug) '[${other.name}](${other.slug}.md)',
  ];
  final buffer = StringBuffer()
    ..writeln('# ${entry.name}')
    ..writeln()
    ..writeln(entry.llmsSummary)
    ..writeln()
    ..writeln('- Package: `${skill.package}`')
    ..writeln('- Group: ${reference.group.title}')
    ..writeln('- Documentation: ${reference.url}');
  if (related.isNotEmpty) buffer.writeln('- Related: ${related.join(', ')}');
  buffer
    ..writeln()
    ..writeln('## Examples')
    ..writeln()
    ..writeln(kReferenceExamplesNote);
  writeReferenceExamples(buffer, reference.examples[skill]!, level: 3);
  return buffer.toString();
}

/// 예제 목록 앞에 놓는 한 줄 — 예제가 어디에서 왔는지.
const String kReferenceExamplesNote =
    'Each example is the code of a preview on the documentation page, with the imports of its file.';

/// [examples] 를 제목과 `dart` 펜스로 [sink] 에 쓴다. [level] 은 제목의 `#`
/// 개수다.
///
/// 스킬의 레퍼런스와 MCP 데이터의 예제 파일이 같은 함수로 쓴다 — 두 곳이
/// 보여 주는 코드가 같은 글이다.
void writeReferenceExamples(StringSink sink, List<ReferenceExample> examples, {required int level}) {
  final marker = '#' * level;
  for (final example in examples) {
    final source = example.source;
    final fence = fenceFor(source);
    sink
      ..writeln()
      ..writeln('$marker ${example.heading}')
      ..writeln()
      ..writeln('${fence}dart')
      ..writeln(source)
      ..writeln(fence);
  }
}

final RegExp _backticks = RegExp('`+');

/// [code] 를 감쌀 펜스 — 코드 안의 가장 긴 백틱 줄보다 길게 잡는다. 코드가
/// 펜스를 닫아 버리면 그 뒤가 본문으로 읽힌다.
String fenceFor(String code) {
  var longest = 2;
  for (final match in _backticks.allMatches(code)) {
    final length = match.end - match.start;
    if (length > longest) longest = length;
  }
  return '`' * (longest + 1);
}
