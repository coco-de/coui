# 문서의 코드 펜스

[가이드 목차](README.md) · 관련: [공개 API 스냅샷](public-api.md) · [코드 샘플](code-samples.md) · [에이전트 스킬](agent-skills.md) · [검증과 문제 해결](verification.md)

**문서 본문의 `dart` 펜스는 컴파일되지 않습니다.** 그래서 클래스 이름이 바뀌거나
사라져도 펜스는 옛 이름을 계속 보여 줄 수 있습니다. 테스트가 모든 펜스를 읽고,
펜스에 나오는 이름이 실제로 있는지 [공개 API 스냅샷](public-api.md)과
대조합니다. 문서 사이트의 `<Code language="dart">` 블록도 같은 코드 블록이라
함께 읽습니다. 이 문서에서 "펜스"는 둘 다를 가리킵니다.

프리뷰 옆의 코드는 예제에서 생성하므로 이 검사와 별개입니다. 그쪽은
[코드 샘플](code-samples.md)을 봅니다.

## 무엇을 확인하나요

다음 파일에서 언어가 `dart`인 펜스와 `<Code language="dart">` 블록을 모두
읽습니다.

- `docs_core/content/` 아래의 모든 `.md`
- 저장소 루트의 `README.md`와 `README.ko-kr.md` 같은 번역본
- `packages/` 아래 각 패키지의 `README.md`와 `EXAMPLES.md`, 그리고 패키지의
  `lib/` 아래 어느 깊이에든 있는 `README.md`. 게시하지 않는 패키지도 읽습니다
- `packages/coui/skills/` 아래의 모든 `.md`. [에이전트 스킬](agent-skills.md)입니다
- `packages/coui_mcp/data/components/examples/` 아래의 모든 `.md`. MCP 서버가
  싣고 다니는 예제이며 [MCP 데이터](mcp-data.md)에서 만듭니다
- `packages/coui_mcp/data/docs/` 아래의 모든 `.md`. MCP 서버가 통째로 내주는
  [안내서](mcp-data.md#안내서)입니다

`<Code>` 블록은 문서 사이트가 읽는 모양 그대로 읽습니다. 여는 태그와 닫는
태그가 각각 한 줄을 혼자 차지해야 합니다.

```text
<Code language="dart" title="main.dart">
Button(onPressed: save, child: Text('저장'))
</Code>
```

여는 태그의 들여쓰기는 공백 세 칸까지입니다. 닫는 `</Code>` 줄이 없거나,
`<Code language="dart">` 태그가 다른 글과 같은 줄에 있으면 그 코드를 읽을 수
없으므로 검사가 멈춥니다. 사이트도 그런 블록을 코드 상자로 그리지 못합니다.

펜스 안에서 **대문자로 시작하는 이름**을 봅니다. 타입, 생성자 호출,
`Type.member`의 앞부분, 타입 인자가 해당합니다. 이름마다 다음 셋 중 한 곳에
있어야 합니다.

| 이름이 있어야 하는 곳 | 예 |
|---|---|
| 킷이 내보내는 이름. 스냅샷에 있습니다 | `Button`, `CoreSpace` |
| [허용 이름 목록](#허용-이름-목록) | `Widget`, `String`, `HomeScreen` |
| 같은 파일의 펜스가 선언한 이름 | 페이지의 다른 펜스에 있는 `class RequiredFrom …` |

한 플랫폼을 위해 쓴 펜스는 그 플랫폼이 내보내는 이름과 대조합니다.

| 펜스의 자리 | 대조하는 이름 |
|---|---|
| `<TabItem … value="flutter">` 안, `coui_flutter`의 README, `coui-flutter` 스킬, MCP 예제의 `flutter/`, MCP 안내서의 `Flutter` 절 | `coui_flutter`와, 그것이 통째로 다시 내보내는 `coui_core` |
| `<TabItem … value="web">` 안, `coui_web`의 README, `coui-web` 스킬, MCP 예제의 `jaspr/`, MCP 안내서의 `Jaspr` 절 | `coui_web`과 `coui_core` |
| 그 밖의 자리. 탭 밖, 루트의 README, 한 플랫폼의 패키지가 아닌 패키지의 README가 해당합니다 | 두 쪽 가운데 어느 한쪽에 있으면 통과합니다 |

그래서 Web 탭의 펜스에 Flutter에만 있는 이름을 쓰면 실패합니다. 스킬은
디렉터리 이름으로 플랫폼을 정합니다. 패키지 이름의 `_`를 `-`로 바꾼 이름입니다.
MCP 예제도 디렉터리로 정합니다. `flutter/`와 `jaspr/` 밖에 예제 파일이 있으면
플랫폼을 알 수 없으므로 검사가 종료 코드 2로 끝납니다.

MCP 안내서는 한 파일에 두 플랫폼의 코드를 싣습니다. 제목이 `Flutter`나
`Jaspr`인 절 아래의 펜스가 그 플랫폼의 것이고, 같은 수준이거나 더 높은 수준의
제목이 나오면 절이 끝납니다. 안내서의 `dart` 펜스가 그런 절 밖에 있어도 검사가
종료 코드 2로 끝납니다. 제목으로 읽는 것은 `#`으로 시작하는 줄뿐입니다. 밑줄로
쓴 제목이나 HTML의 `<h2>`는 절을 열지도 닫지도 않습니다. 안내서는 생성한
파일이라 `#` 제목만 씁니다.

**확인하는 것은 이름이 있는지뿐입니다.** 멤버, 파라미터 이름, 인자 타입은
보지 않습니다. 검사를 통과한 펜스가 컴파일된다는 뜻은 아닙니다.

## 테스트가 실패하면

**루트**에서 실행합니다.

```bash
dart run tool/doc_fences.dart
```

예상 결과: 문제가 없으면
`✅ doc fences: … dart fences and … <Code> blocks in … files, … names checked.`가
출력됩니다.
문제가 있으면 한 줄에 하나씩 출력하고 종료 코드 1로 끝납니다. 테스트로 돌리려면
`dart test tool/test/doc_fences_test.dart`를 실행합니다. 같은 검사입니다.

```text
docs_core/content/components/mockup.md:878: the kit exports no MockupPhone (dart fence at line 876). Nearest names: MockupCode, MockupProfile, Mockup.
```

앞의 `파일:줄`은 그 이름이 있는 줄이고, 괄호 안은 펜스가 시작하는 줄입니다.
`<Code>` 블록이면 괄호 안이 `<Code> block at line …`으로 나옵니다.
`Nearest names`는 스냅샷에서 철자가 가장 가까운 이름 셋입니다.

| 메시지 | 뜻 | 할 일 |
|---|---|---|
| `the kit exports no Name` | 킷에도 허용 이름 목록에도 없는 이름입니다 | [이름이 보고되면](#이름이-보고되면)을 따릅니다 |
| `… no Name on the Web side … The Flutter side has it.` | 탭의 플랫폼에는 없고 다른 플랫폼에만 있는 이름입니다 | 그 탭의 플랫폼이 내보내는 이름으로 고칩니다 |
| `… never closes, so the rest of the dart fence … was not read.` | 블록 주석, 여러 줄 문자열, `${` 가운데 하나가 닫히지 않았습니다. 그 뒤의 이름은 읽지 못했습니다. `<Code>` 블록이면 `dart fence` 자리에 `<Code> block`이 나옵니다 | 펜스의 코드를 고칩니다 |
| `allowed_names.txt:<줄>: the kit exports Name …` | 허용 이름 목록에 킷 이름이 있습니다 | 그 줄을 지웁니다 |
| `allowed_names.txt:<줄>: no fence needs Name …` | 그 이름이 필요한 펜스가 없습니다 | 그 줄을 지웁니다 |
| `❌ <경로>:<줄>: …`이 한 줄만 나오고 종료 코드가 2입니다 | 입력을 읽을 수 없습니다. 닫히지 않은 펜스나 `<Code>` 블록, 블록을 열지 못하는 `<Code language="dart">` 태그, 형식이 틀린 허용 이름 목록, 없는 스냅샷이 해당합니다 | 메시지가 가리키는 줄을 고칩니다 |

### 이름이 보고되면

보고된 파일이 `packages/coui/skills/` 아래에 있으면 그 파일은 고치지 않습니다.
생성한 파일이므로 [에이전트 스킬](agent-skills.md#펜스-검사가-스킬의-이름을-보고하면)을
따릅니다.

`packages/coui_mcp/data/components/examples/`와 `packages/coui_mcp/data/docs/`
아래의 파일도 생성한 파일입니다. 그 코드가 나온 예제나 빠른 시작 페이지를 고친
뒤 [MCP 데이터](mcp-data.md)의 명령으로 다시 만듭니다.
`packages/coui_mcp/EXAMPLES.md`도 생성한 파일이며, 만드는 방법은 같은 가이드의
[사용 예시 파일](mcp-data.md#사용-예시-파일)에 있습니다.

그 밖의 파일은 이름이 어디에서 오는지에 따라 할 일이 다릅니다.

1. **킷의 이름이 바뀌었거나 사라졌습니다.** 펜스를 지금의 API로 고칩니다. 허용
   이름 목록에는 넣지 않습니다.
2. **이전 코드를 일부러 보여 줍니다.** 마이그레이션 안내의 before가 그런
   경우입니다. 지금은 없는 이름이 나오는 코드는 주석으로 둡니다. 주석은 읽지
   않습니다.

   ```dart
   // before — 옛 이름은 이제 없어 주석으로 둔다
   // MockupPhone(child: screenshot)

   // after
   MockupDevice(child: screenshot)
   ```

3. **킷 밖의 이름입니다.** Flutter, Jaspr, Dart SDK의 타입이거나 독자의 앱
   코드를 대신하는 이름(`HomeScreen`)이면 허용 이름 목록의 맞는 그룹에 더합니다.
4. **그 페이지가 선언하는 이름입니다.** 펜스에서 `class`, `mixin`, `enum`,
   `typedef`, `extension`으로 선언한 이름은 같은 파일의 모든 펜스에서
   통과합니다. 따로 할 일이 없습니다.

## 읽지 않는 파일

다음 파일에도 `dart` 펜스가 있지만 일부러 읽지 않습니다. 쓴 때의 API를 적은
기록이어서, 지금의 이름으로 고치면 기록이 틀려집니다.

- `docs/` 아래의 계획, 스펙, 결정 기록, 마이그레이션 안내, 기여자 가이드
- `.github/ISSUE_TEMPLATE/`의 이슈 템플릿과 `tools/` 아래 도구의 README
- 패키지의 `CHANGELOG.md`
- 이전 구현 단계를 적은 노트 네 개. 파일마다 머리말이 그렇게 밝힙니다
  - `packages/coui_mcp/BLUEPRINT_IMPLEMENTATION.md`
  - `packages/coui_mcp/BLUEPRINT_IMPLEMENTATION_EN.md`
  - `packages/coui_web/FINAL_SUMMARY.md`
  - `packages/coui_web/IMPLEMENTATION_PROGRESS.md`

사용자나 에이전트가 지금 쓰는 법으로 읽을 글은 이 목록에 두지 않습니다.
[무엇을 확인하나요](#무엇을-확인하나요)의 자리에 두거나 생성합니다.

## 허용 이름 목록

[`tool/test/doc_fences/allowed_names.txt`](../../tool/test/doc_fences/allowed_names.txt)는
킷이 내보내지 않지만 펜스가 써도 되는 이름을 그룹으로 나눠 적은 파일입니다.

```text
== Flutter (flutter)
# Declared by the Flutter SDK. coui_flutter re-exports
# package:flutter/widgets.dart, so most of them need no import of their own.
Align
Alignment
```

- 그룹은 `== <제목> (<쪽>)`으로 시작합니다. `<쪽>`은 그 그룹을 적용하는
  펜스입니다.

  | `<쪽>` | 적용하는 펜스 |
  |---|---|
  | `flutter` | Flutter를 위해 쓴 펜스와 플랫폼을 정하지 않은 펜스 |
  | `web` | Web을 위해 쓴 펜스와 플랫폼을 정하지 않은 펜스 |
  | `either` | 모든 펜스 |

- 헤더 아래의 주석은 그 이름들을 허용하는 이유입니다. 이유가 없는 그룹은
  읽지 않고 실패합니다.
- 이름은 한 줄에 하나씩, 정렬해서 적습니다.
- `BuildContext`처럼 Flutter와 Jaspr에 모두 있는 이름은 두 그룹에 각각
  적습니다.
- 킷이 내보내는 이름은 적을 수 없습니다. 어느 펜스에도 필요 없는 이름은 남겨 둘
  수 없습니다. 두 경우 모두 테스트가 실패합니다.

`Text`는 Web에서는 킷의 이름이고 Flutter에서는 Flutter SDK의 이름입니다. 그래서
`Flutter` 그룹에만 있습니다.

## 동작 방식과 한계

- 텍스트 스캔입니다. 주석과 문자열의 글자는 건너뛰고 `${…}` 안의 코드는
  읽습니다. 의존성을 해석하지 않으므로 `dart test`가 도는 곳이면 어디서나
  실행됩니다.
- `.` 뒤의 이름은 보지 않습니다. 멤버이거나 `jaspr_dom.Gap`처럼 import 접두어
  뒤에 오는 이름입니다.
- 한 글자 이름(`T`, `W`)은 타입 파라미터로 봅니다.
- 소문자로 시작하는 이름은 보지 않습니다. 함수와 상수가 여기에 해당합니다.
- 플랫폼을 정하지 않은 펜스는 어느 플랫폼의 코드인지 알 수 없습니다. 한쪽에만
  있는 이름도 통과합니다.
- `coui_flutter`가 `package:flutter/widgets.dart`를 다시 내보내는 것처럼 다른
  패키지를 통째로 다시 내보내는 경우, 스냅샷에는 그 사실만 있고 이름은 없습니다.
  그런 이름은 허용 이름 목록에 적습니다.
- 페이지에 주입되는 체인 코드 블록도 `dart` 펜스이므로 함께 읽습니다.
- CI에서는 `Package checks` 워크플로의 `parity` 잡이 `tool/test`를 실행할 때
  함께 돕니다.
