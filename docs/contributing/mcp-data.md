# MCP 데이터

[가이드 목차](README.md) · 관련: [에이전트 스킬](agent-skills.md) · [코드 샘플](code-samples.md) · [공개 API](public-api.md) · [검증과 문제 해결](verification.md)

**`packages/coui_mcp/data/components/`의 파일은 모두 생성한 파일입니다.** MCP
서버가 컴포넌트를 찾고 설명할 때 읽는 데이터이고, [에이전트 스킬](agent-skills.md)과
같은 원본에서 만듭니다. 손으로 고치지 않습니다. 내용을 바꾸려면 원본을 고치고
다시 생성합니다.

손으로 쓴 데이터는 킷이 바뀌어도 그대로 남습니다. 이전 데이터에는 컴포넌트가
83개만 있었고, 그중 18개는 문서 카탈로그에 없는 이름이었습니다.

## 무엇이 들어 있나요

| 파일 | 서버가 읽는 곳 | 내용 |
|---|---|---|
| `component_metadata.json` | `search_components`, `get_component_details`, `coui://component/{name}/overview`, `coui://category/{category}`, `coui://docs/component-metadata` | 컴포넌트마다 이름, 표시 이름, 영문 설명, 카테고리, 문서 주소, 플랫폼별 지원 여부 · 패키지 · 클래스 이름 · 예제 수 |
| `examples/flutter/<name>.md` | `coui://component/{name}/examples`, `coui://component/{name}/examples/flutter` | 그 컴포넌트의 Flutter 예제 전부 |
| `examples/jaspr/<name>.md` | `coui://component/{name}/examples`, `coui://component/{name}/examples/jaspr` | 그 컴포넌트의 Web 예제 전부 |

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

## 원본을 고친 뒤

`docs_core`에서 실행합니다.

```bash
cd docs_core
dart run tool/gen_mcp_data.dart
git diff --stat -- ../packages/coui_mcp/data/components
```

예상 결과: `✅ MCP 데이터 파일 …개 중 …개를 다시 썼다.`가 출력되고, 고친 원본에서
나오는 파일만 바뀝니다. 원본과 생성된 파일을 같은 커밋에 넣습니다.

예제나 카탈로그, 컴포넌트 페이지의 frontmatter를 고쳤다면
[에이전트 스킬](agent-skills.md#원본을-고친-뒤)도 다시 생성합니다. 두 생성물은 같은
원본에서 나옵니다. 클래스 이름을 바꿨다면 먼저 저장소 루트에서
[공개 API 스냅샷](public-api.md)을 갱신합니다. 이 생성기는 스냅샷을 읽습니다.

파일을 바꾸지 않고 확인만 하려면 `dart run tool/gen_mcp_data.dart --check`를
실행합니다. 종료 코드와 파일을 지우지 않는 규칙은 스킬 생성기와 같습니다
([표](agent-skills.md#원본을-고친-뒤)). 컴포넌트를 카탈로그에서 뺐다면 그
컴포넌트의 예제 파일 두 개를 지웁니다.

## 테스트가 실패하면

| 테스트 | 확인하는 것 |
|---|---|
| `docs_core/test/registry/mcp_data_sync_test.dart` | 커밋된 데이터가 생성 결과와 같은지, 클래스 이름이 스냅샷에 있는지 |
| `packages/coui_mcp/test/src/resources/component_data_test.dart` | 리소스와 이름 조회 · 검색이 그 데이터를 읽은 결과 |
| `packages/coui_mcp/test/server_stdio_test.dart` | 서버를 실제로 띄워 보낸 요청이 그 데이터로 답하는지 |

`docs_core`에서 실행합니다.

```bash
cd docs_core
dart test test/registry/mcp_data_sync_test.dart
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
- 생성하는 것은 `data/components/`뿐입니다. `data/docs/`의 통문서, `data/tokens/`,
  `data/icons/`는 손으로 쓴 그대로이고, 킷과 맞는지 확인하지 않습니다.
- `api`와 `accessibility` 리소스의 내용은 이 데이터에 없습니다. 카탈로그와
  페이지에 그 원본이 없기 때문입니다.
- 확인하는 것은 클래스 이름이 스냅샷에 있는지까지입니다. 그 클래스가 그
  컴포넌트의 대표 클래스인지는 페이지 제목과 표를 적는 사람이 봅니다.
- CI에서는 `Package checks` 워크플로의 `Tests (docs_core)` 잡이 대조 테스트를,
  `Tests (coui_mcp)` 잡이 리소스 테스트와 서버 테스트를 실행합니다.
