# MCP 데이터

[가이드 목차](README.md) · 관련: [에이전트 스킬](agent-skills.md) · [코드 샘플](code-samples.md) · [공개 API](public-api.md) · [검증과 문제 해결](verification.md)

**`packages/coui_mcp/data/components/`와 `packages/coui_mcp/data/docs/`의 파일은
모두 생성한 파일입니다.** MCP 서버가 컴포넌트를 찾고 설명할 때 읽는 데이터,
통째로 내주는 [안내서](#안내서), 툴이 읽는 [패턴의 표](#화면-패턴의-표)이고,
[에이전트 스킬](agent-skills.md)과 같은 원본에서 만듭니다. 손으로 고치지 않습니다. 내용을 바꾸려면 원본을 고치고 다시
생성합니다. 패키지의 `EXAMPLES.md`도 생성한 파일이지만 원본이 다릅니다.
[사용 예시 파일](#사용-예시-파일)을 봅니다.

손으로 쓴 데이터는 킷이 바뀌어도 그대로 남습니다. 이전 데이터에는 컴포넌트가
83개만 있었고, 그중 18개는 문서 카탈로그에 없는 이름이었습니다. 이전 안내서 셋과
`EXAMPLES.md`의 코드에는 [펜스 검사](doc-fences.md)가 통과시키지 않는 이름이
35개, 151번 나왔습니다. 대부분 `PrimaryButton`처럼 킷이 내보내지 않는
클래스였습니다.

코드를 돌려주는 툴도 같은 데이터로 답합니다. [툴이 돌려주는 코드](#툴이-돌려주는-코드)를
봅니다.

## 무엇이 들어 있나요

| 파일 | 서버가 읽는 곳 | 내용 |
|---|---|---|
| `component_metadata.json` | `search_components`, `get_component_details`, `generate_component`, `generate_pattern`, `coui://component/{name}/overview`, `coui://category/{category}`, `coui://docs/component-metadata` | 컴포넌트마다 이름, 표시 이름, 영문 설명, 카테고리, 문서 주소, 플랫폼별 지원 여부 · 패키지 · 클래스 이름 · 예제 수 |
| `examples/flutter/<name>.md` | `coui://component/{name}/examples`, `coui://component/{name}/examples/flutter`, `generate_component`, `generate_pattern` | 그 컴포넌트의 Flutter 예제 전부 |
| `examples/jaspr/<name>.md` | `coui://component/{name}/examples`, `coui://component/{name}/examples/jaspr`, `generate_component`, `generate_pattern` | 그 컴포넌트의 Web 예제 전부 |

- 이름은 카탈로그 slug의 `-`를 `_`로 바꾼 것입니다(`date-picker` →
  `date_picker`). 서버는 이름을 견줄 때 대소문자와 `-`, `_`, 공백을 보지
  않으므로 `date-picker`와 `DatePicker`로도 찾습니다. 이름과 다른 클래스
  이름(`drag`의 `DragScope`)도 컴포넌트 하나의 것이면 찾습니다.
- Web 플랫폼의 키는 `jaspr`입니다. 서버의 `target` 인자가 쓰는 이름입니다.
- 지원하지 않는 플랫폼은 `supported`가 `false`, `className`이 `null`, `exampleCount`가
  0이고, 예제 파일이 없습니다.

## 무엇이 어디에서 오나요

| 데이터 | 원본 |
|---|---|
| 이름, 표시 이름, 설명 | [`component_catalog.dart`](../../docs_core/lib/shared/component_catalog.dart)의 slug, 이름, 영문 요약 |
| 카테고리 | 그 컴포넌트가 놓인 카탈로그 그룹의 `id`(`control`, `form`, `display` 등) |
| 지원 플랫폼 | 컴포넌트 페이지 frontmatter의 `platforms` |
| 예제 | 코드 레지스트리의 예제. 스킬의 레퍼런스가 싣는 것과 같은 글입니다 |
| 클래스 이름 | 컴포넌트 페이지 frontmatter의 `title`. 그 플랫폼의 [공개 API 스냅샷](public-api.md)에 있는 이름이어야 합니다 |

플랫폼과 예제를 읽는 규칙, 싣지 않는 것(계산되는 샘플, deprecated 컴포넌트,
카탈로그에 없는 블록)은 [에이전트 스킬](agent-skills.md#무엇이-어디에서-오나요)과
같습니다. 같은 모델에서 만들기 때문입니다.

### 제목이 클래스 이름이 아닌 페이지

페이지의 `title`은 거의 모두 그 컴포넌트의 클래스 이름입니다. 아닌 페이지는
[`mcp_component_data.dart`](../../docs_core/lib/shared/mcp_component_data.dart)의
`kMcpClassNames`에 slug와 클래스 이름을 적습니다. 지금은 다음과 같습니다.

| slug | 페이지 제목 | 클래스 이름 |
|---|---|---|
| `drag` | Drag | `DragScope` |
| `fab` | FAB | `Fab` |
| `formatter` | Formatter | `TextInputFormatters` |
| `media-query` | MediaQuery | `MediaQueryVisibility` |
| `text` | Text | `Text`. Flutter 쪽은 킷이 아니라 Flutter의 위젯입니다 |

Flutter의 `Text`처럼 배럴이 다른 라이브러리를 다시 내보내서 닿는 이름은
`reexportedFrom`에 그 라이브러리를 적습니다. 스냅샷은 그런 이름을 하나씩 적지
않기 때문입니다. 생성기는 스냅샷이 그 라이브러리를 다시 내보내고 그 이름을
숨기지 않는지만 확인합니다.

필요 없는 항목(제목이 이미 클래스 이름인 slug)과 카탈로그에 없는 slug는
생성기가 실패시킵니다. 표가 낡은 채로 남지 않습니다.

## 안내서

`packages/coui_mcp/data/docs/`의 Markdown 세 파일은 서버가 통째로 내주는
안내서입니다. 영문이고, 한 파일에 두 플랫폼을 함께 싣습니다. 같은 디렉터리의
`patterns.json`은 안내서가 아니라 툴이 읽는 [패턴의 표](#화면-패턴의-표)입니다.

| 파일 | 서버가 읽는 곳 | 내용 | 원본 |
|---|---|---|---|
| `llm_guide.md` | `coui://docs/llm-guide` | 플랫폼별 설치 코드, 안내 페이지 링크, 컴포넌트마다 한 줄(서버에서 불리는 이름, 플랫폼별 클래스 이름, 영문 요약) | 빠른 시작 페이지의 코드, 사이트의 탭, 카탈로그. 설치 코드와 링크는 스킬의 `SKILL.md`와 같은 글입니다 |
| `quick_reference.md` | `coui://docs/quick-reference` | 그룹마다 표 하나. 컴포넌트의 이름과 플랫폼별 클래스 이름입니다 | 메타데이터와 같은 값 |
| `common_patterns.md` | `coui://docs/common-patterns` | 화면 종류마다 그 화면을 이루는 컴포넌트의 기본 예제 | 아래의 `kMcpPatterns`와 코드 레지스트리의 예제 |

지원하지 않는 플랫폼의 클래스 이름 칸은 `—`이고, 그 플랫폼의 예제는 싣지
않습니다. deprecated 컴포넌트는 세 파일 어디에도 없습니다.

### 화면 패턴의 표

어떤 화면을 어떤 컴포넌트로 짓는지는 카탈로그에 없습니다. 그래서
[`mcp_guides.dart`](../../docs_core/lib/shared/mcp_guides.dart)의 `kMcpPatterns`에
화면의 종류, 한 문장 설명, 컴포넌트의 slug를 적습니다. 코드는 적지 않습니다.
컴포넌트마다 코드 레지스트리의 기본 예제가 실립니다. 변형 이름 없이 등록된
예제이고, 스킬과 예제 파일의 맨 앞에 오는 것과 같습니다. 지금은 다음과 같습니다.

| 패턴 | 컴포넌트 |
|---|---|
| Sign-in and sign-up | `form`, `text-field`, `checkbox`, `button` |
| Dashboard | `stat`, `card`, `progress`, `tabs` |
| Profile | `avatar`, `description-card`, `badge` |
| List | `table`, `pagination`, `empty-state` |
| Settings | `switch-field`, `select`, `radio-group` |
| Search | `command-search`, `autocomplete` |
| Confirmation and feedback | `dialog`, `toast`, `alert` |
| App shell | `scaffold`, `app-bar`, `navigation-bar` |

카탈로그에 없거나 deprecated인 slug, 두 번 적힌 slug, 컴포넌트가 없는 패턴은
생성기가 실패시킵니다.

같은 표에서 `patterns.json`도 만듭니다. `list_patterns`와 `generate_pattern`
툴이 읽는 파일이고, 패턴마다 이름, 제목, 한 문장 설명, 컴포넌트가 서버에서
불리는 이름을 적습니다. 코드는 없습니다.

- 패턴의 이름은 제목에서 만듭니다. 소문자로 바꾸고 영문자(`a`–`z`)와 숫자가 아닌
  것을 `-` 하나로 바꾼 뒤, 앞뒤의 `-`를 뗍니다(`Sign-in and sign-up` →
  `sign-in-and-sign-up`). 그렇게 해서 남는 것이 없는 제목은 생성기가 실패시킵니다.
- 서버는 패턴의 이름도 컴포넌트의 이름처럼 대소문자와 `-`, `_`, 공백을 보지 않고
  견줍니다. 그렇게 견주면 같아지는 두 제목은 생성기가 실패시킵니다.

안내서의 `dart` 펜스는 플랫폼 이름(`Flutter`, `Jaspr`)이 제목인 절 아래에만
둡니다. [펜스 검사](doc-fences.md)가 그 제목으로 펜스의 플랫폼을 정하고, 그런
제목 아래에 있지 않은 펜스가 있으면 멈춥니다.

## 원본을 고친 뒤

`docs_core`에서 실행합니다.

```bash
cd docs_core
dart run tool/gen_mcp_data.dart
git diff --stat -- ../packages/coui_mcp/data
```

예상 결과: `✅ MCP 데이터 파일 …개 중 …개를 다시 썼다.`와
`✅ MCP 안내서 파일 4개 중 …개를 다시 썼다.`가 출력되고, 고친 원본에서 나오는
파일만 바뀝니다. 원본과 생성된 파일을 같은 커밋에 넣습니다. 빠른 시작 페이지의
코드를 고쳤을 때도 이 명령을 실행합니다. 안내서가 그 코드를 싣습니다.

예제나 카탈로그, 컴포넌트 페이지의 frontmatter를 고쳤다면
[에이전트 스킬](agent-skills.md#원본을-고친-뒤)도 다시 생성합니다. 두 생성물은 같은
원본에서 나옵니다. 클래스 이름을 바꿨다면 먼저 저장소 루트에서
[공개 API 스냅샷](public-api.md)을 갱신합니다. 이 생성기는 스냅샷을 읽습니다.

파일을 바꾸지 않고 확인만 하려면 `dart run tool/gen_mcp_data.dart --check`를
실행합니다. 종료 코드와 파일을 지우지 않는 규칙은 스킬 생성기와 같습니다
([표](agent-skills.md#원본을-고친-뒤)). 컴포넌트를 카탈로그에서 뺐다면 그
컴포넌트의 예제 파일 두 개를 지웁니다.

메타데이터나 예제, 패턴의 표가 바뀌었다면 [사용 예시 파일](#사용-예시-파일)도
다시 생성합니다. 그 파일은 서버가 이 데이터로 답한 응답을 싣습니다.

## 툴이 돌려주는 코드

`generate_component`와 `generate_pattern`은 코드를 쓰지 않습니다. 생성한 예제
파일에서 예제를 골라 그대로 돌려줍니다. 코드는
[`example_tools.dart`](../../packages/coui_mcp/lib/src/tools/example_tools.dart)에
있습니다.

| 툴 | 돌려주는 것 |
|---|---|
| `generate_component` | 컴포넌트의 기본 예제. `variant`에 예제의 이름을 주면 그 예제입니다. 이름은 응답의 `variants`에 있습니다 |
| `list_patterns` | `patterns.json`의 패턴마다 이름, 제목, 설명, 컴포넌트 |
| `generate_pattern` | 패턴을 이루는 컴포넌트마다 기본 예제 하나. 한 화면으로 합치지 않습니다 |

- 응답의 `imports`는 그 코드의 `import` 줄입니다. 따로 적은 목록이 아닙니다.
- 툴은 인자를 코드에 적용하지 않습니다. 이전 버전이 받던 `properties`나
  `customization`을 넘기면 응답의 `ignored`에 그 이름이 나옵니다.
- 없는 컴포넌트, 없는 예제 이름, 없는 패턴, 모르는 `target`, 그 플랫폼을 지원하지
  않는 컴포넌트는 오류로 답합니다. 없는 예제 이름에는 `variants`, 없는 패턴에는
  `patterns`, 지원하지 않는 플랫폼에는 `targets`로 고를 수 있는 이름을 함께
  돌려줍니다. 모르는 `target`은 메시지에 두 플랫폼의 이름이 있고, 없는 컴포넌트는
  `search_components`로 찾으라는 `hint`가 붙습니다.
- `target`이 없거나 빈 문자열이면 Flutter입니다.
- 손으로 쓴 템플릿은 두지 않습니다. 킷의 API가 바뀌어도 그대로 남아 킷에 없는
  이름을 돌려주었기 때문입니다. 화면 골격, 폼, 스타일 코드를 만들던 툴과 속성 ·
  접근성 · 코드를 검사하던 툴은 문서에 원본이 없어 지웠습니다.
- 예제 파일의 꼴(`## ` 제목 하나에 `dart` 펜스 하나)이 바뀌면 툴이 그 파일을 읽지
  못하고 오류로 답합니다. 표(`component_metadata.json`, `patterns.json`)의 꼴이
  바뀌어도 같습니다. `packages/coui_mcp/test/src/tools/example_tools_test.dart`가
  지금의 파일을 모든 컴포넌트와 플랫폼에서 읽어 보고, 꼴이 다른 파일에는 오류로
  답하는지를 따로 만든 데이터로 확인합니다.

## 사용 예시 파일

`packages/coui_mcp/EXAMPLES.md`의 원본은 문서가 아니라 서버입니다. 생성기가
서버를 실제로 띄워(`dart bin/coui_mcp.dart`) 등록된 툴과 리소스의 목록을 받고,
툴마다 요청을 보내 받은 응답을 적습니다. `packages/coui_mcp`에서 실행합니다.

```bash
cd packages/coui_mcp
dart run tool/gen_examples.dart
```

예상 결과: `✅ Wrote EXAMPLES.md.`가 출력됩니다. 바뀐 것이 없으면
`✅ EXAMPLES.md is what the server answers.`가 출력됩니다. `--check`를 붙이면
쓰지 않고 견주기만 하고, 다르면 종료 코드 1로 끝납니다.

- 보내는 요청은 [`gen_examples.dart`](../../packages/coui_mcp/tool/gen_examples.dart)의
  `kExampleCalls`와 `kExampleReads`에 있습니다. 툴을 더하거나 이름을 바꾸면
  `kExampleCalls`를 고칩니다. 요청이 없는 툴, 서버에 없는 툴의 요청, 서버가
  오류로 답한 요청은 생성기가 실패시키고 종료 코드 2로 끝납니다.
- 응답의 `code` 값은 JSON 안에 두지 않고 응답 아래에 `dart` 펜스로 따로 적습니다.
  나머지 값은 서버가 답한 그대로입니다.
- 생성기는 이 패키지의 데이터로 서버를 띄웁니다. 셸에 `COUI_DATA_PATH` 같은
  `COUI_` 변수가 있어도 서버에 넘기지 않습니다.
- 응답에는 예제의 코드, 컴포넌트의 예제 수, 카테고리의 컴포넌트 수가 들어
  있습니다. 예제나 컴포넌트를 더하거나 고치면 [컴포넌트 데이터](#원본을-고친-뒤)를
  다시 만든 뒤 이 파일도 다시 만듭니다.
- [펜스 검사](doc-fences.md)가 이 파일의 `dart` 펜스도 읽습니다. 툴이 킷에 없는
  이름을 돌려주면 거기서도 실패합니다.

## 테스트가 실패하면

| 테스트 | 확인하는 것 |
|---|---|
| `docs_core/test/registry/mcp_data_sync_test.dart` | 커밋된 데이터가 생성 결과와 같은지, 클래스 이름이 스냅샷에 있는지 |
| `docs_core/test/registry/mcp_guides_sync_test.dart` | 커밋된 안내서가 생성 결과와 같은지, 안내서가 적는 리소스 주소를 서버가 등록했는지 |
| `packages/coui_mcp/test/examples_doc_test.dart` | 커밋된 `EXAMPLES.md`가 서버의 응답과 같은지 |
| `packages/coui_mcp/test/src/resources/component_data_test.dart` | 리소스와 이름 조회 · 검색이 그 데이터를 읽은 결과 |
| `packages/coui_mcp/test/src/tools/example_tools_test.dart` | 툴이 돌려주는 코드가 모든 컴포넌트, 플랫폼, 예제, 패턴에서 예제 파일의 펜스 그대로인지 |
| `packages/coui_mcp/test/server_stdio_test.dart` | 서버를 실제로 띄워 보낸 요청이 그 데이터로 답하는지, 등록한 툴이 데이터를 읽는 다섯 개뿐인지, 저장소 최상위의 `.mcp.json`에 적힌 명령이 저장소 최상위에서 이 서버를 띄우는지 |

`docs_core`에서 실행합니다.

```bash
cd docs_core
dart test test/registry/mcp_data_sync_test.dart test/registry/mcp_guides_sync_test.dart
```

예상 결과: 커밋된 파일이 생성 결과와 같으면 `All tests passed!`. 다르면 다음
가운데 하나로 실패합니다.

| 메시지 | 뜻 | 할 일 |
|---|---|---|
| `원본과 다른 MCP 데이터 파일이 있다` | 원본을 고치고 다시 생성하지 않았거나 데이터를 손으로 고쳤습니다 | 다시 생성해 원본과 함께 커밋합니다 |
| `아직 만들지 않은 MCP 데이터 파일이 있다` | 새 컴포넌트의 예제 파일이 없습니다 | 다시 생성합니다 |
| `… 의 파일은 모두 생성물이다` | 생성기가 만들지 않는 파일이 데이터 디렉터리에 있습니다 | 그 파일을 지운 뒤 다시 생성합니다 |
| `` `title` 의 … 은 … 가 내보내는 이름이 아니다 `` | 페이지 제목이 그 플랫폼의 스냅샷에 없습니다. 클래스 이름을 바꾸거나 지운 뒤에도 납니다 | 제목을 클래스 이름으로 고칩니다. 제목을 그대로 둘 페이지면 `kMcpClassNames`에 적습니다 |
| `` frontmatter 에 `title` 이 없다 `` | 컴포넌트 페이지에 `title`이 없습니다 | `title`을 적습니다 |
| `kMcpClassNames: … 는 카탈로그에 없는 컴포넌트다`, `… 의 항목은 필요 없다` | 표의 항목이 낡았습니다 | 그 항목을 지웁니다 |
| `kMcpClassNames: … 내보내는 이름이 아니다`, `… 직접 내보낸다`, `… 다시 내보내는 이름이 아니다` | 표의 이름이나 `reexportedFrom`이 스냅샷과 맞지 않습니다 | 표를 스냅샷에 맞게 고칩니다 |
| `공개 API 스냅샷이 없다` | 스냅샷 파일을 찾지 못했습니다 | 저장소 루트에서 `dart run tool/public_api.dart --update`를 실행합니다 |
| `서버는 구분자를 빼고 이름을 견준다` | 두 컴포넌트의 slug가 `-`가 있고 없고만 다릅니다(`scroll-view`와 `scrollview`). 서버가 둘을 가르지 못합니다 | 한쪽의 slug를 바꿉니다 |
| `원본과 다른 MCP 안내서가 있다`, `아직 만들지 않은 MCP 안내서가 있다` | 원본을 고치고 다시 생성하지 않았거나 안내서를 손으로 고쳤습니다 | 다시 생성해 원본과 함께 커밋합니다 |
| `kMcpPatterns: … 카탈로그에 없거나 deprecated 인 컴포넌트다`, `… 두 번 적혀 있다`, `… 컴포넌트가 없다` | 화면 패턴의 표가 카탈로그와 맞지 않습니다 | 표의 slug를 고치거나 지웁니다 |
| `kMcpPatterns: … 에서 이름을 만들 수 없다`, `… 의 이름이 같다` | 패턴의 제목에 영문자나 숫자가 없거나, 두 제목에서 만든 이름을 서버가 가르지 못합니다 | 제목을 고칩니다 |
| `` `<TabItem value="…">` 안에 코드가 없다 `` | 빠른 시작 페이지에 그 플랫폼의 코드가 없습니다. 안내서의 설치 안내가 비게 됩니다 | 빠른 시작 페이지의 그 탭에 코드를 둡니다 |

스킬과 같은 원본을 읽으므로 `platforms`, `related`, 기본 예제에 관한
[스킬 생성기의 메시지](agent-skills.md#스킬-테스트)도 그대로 나옵니다.

## 동작 방식과 한계

- 글을 만드는 쪽과 파일을 읽는 쪽이 나뉘어 있습니다.
  [`mcp_component_data.dart`](../../docs_core/lib/shared/mcp_component_data.dart)는
  넘겨받은 글에서 데이터를 만들고 파일을 읽지 않습니다.
  [`gen_mcp_data.dart`](../../docs_core/tool/gen_mcp_data.dart)가 페이지, 예제,
  스냅샷을 읽어 넘기고 결과를 씁니다. 다시 쓰고 견주는 부분은 스킬 생성기와 같은
  코드([`generated_tree.dart`](../../docs_core/tool/generated_tree.dart))입니다.
- `coui_mcp`는 `docs_core`에 의존하지 않습니다. 그래서 생성 결과와 견주는 테스트는
  `docs_core`에 있고, `coui_mcp`의 테스트는 커밋된 데이터만 읽습니다.
- 생성하는 것은 `data/components/`와 `data/docs/`입니다. `data/tokens/`와
  `data/icons/`는 손으로 쓴 그대로이고, 킷과 맞는지 확인하지 않습니다.
- `common_patterns.md`가 싣는 것은 컴포넌트 하나씩의 예제입니다. 완성된 화면의
  코드는 문서에 원본이 없어 싣지 않습니다.
- 안내서를 만드는 코드는
  [`mcp_guides.dart`](../../docs_core/lib/shared/mcp_guides.dart)에 있고, 같은
  명령이 컴포넌트 데이터와 함께 씁니다.
- `api`와 `accessibility` 리소스의 내용은 이 데이터에 없습니다. 카탈로그와
  페이지에 그 원본이 없기 때문입니다.
- 확인하는 것은 클래스 이름이 스냅샷에 있는지까지입니다. 그 클래스가 그
  컴포넌트의 대표 클래스인지는 페이지 제목과 표를 적는 사람이 봅니다.
- CI에서는 `Package checks` 워크플로의 `Tests (docs_core)` 잡이 대조 테스트를,
  `Tests (coui_mcp)` 잡이 리소스 테스트, 서버 테스트, `EXAMPLES.md` 대조 테스트를
  실행합니다.
