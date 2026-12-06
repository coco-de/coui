# 공개 API 스냅샷

[가이드 목차](README.md) · 관련: [호환성과 업그레이드](upgrading.md) · [검증과 문제 해결](verification.md)

**export에 이름 하나가 더해지면 그 이름은 소비자가 의존할 수 있는 공개 API가
됩니다.** `coui_core`, `coui_flutter`, `coui_web`은 pub.dev에 게시되므로, 세
패키지의 공개 라이브러리가 내보내는 이름을 저장소에 적어 두고 테스트로
대조합니다. 이름이 새로 공개되거나 사라지는 변경은 스냅샷 diff로 리뷰에
드러납니다.

## 무엇을 고정하나요

공개 라이브러리는 패키지의 `lib/` 아래, `lib/src/` 밖에 있는 `.dart`
파일입니다. 라이브러리마다 스냅샷 파일이 하나 있습니다.

| 공개 라이브러리 | 스냅샷 |
|---|---|
| `package:<패키지>/<경로>.dart` | `tool/test/public_api/<패키지>/<경로>.txt` |

예를 들어 `package:coui_core/coui_core.dart`의 스냅샷은
[`tool/test/public_api/coui_core/coui_core.txt`](../../tool/test/public_api/coui_core/coui_core.txt)입니다.

스냅샷의 한 줄은 다음 둘 중 하나입니다.

- **이름.** 그 라이브러리가 자기 패키지에서 내보내는 공개 최상위 선언입니다.
  class, mixin, enum, 이름 있는 extension, extension type, typedef, 함수,
  getter와 setter, 변수와 상수가 해당합니다. `export`가 몇 단계를 거치든,
  선언이 `part` 파일에 있든 포함하고 `show`와 `hide`를 적용합니다. `_`로
  시작하는 이름은 넣지 않습니다.
- **다른 패키지의 재수출.** `package:jaspr/jaspr.dart hide Text`처럼 지시문으로
  적습니다. 라이브러리 전체를 내보내면 URI만 적고, `show`나 `hide`가 있으면
  이름마다 한 줄을 씁니다. 의존 패키지가 선언하는 이름은 그 패키지의 API이므로
  펼쳐 적지 않습니다.

조건부 export(`export 'a_stub.dart' if (dart.library.io) 'a_io.dart';`)는 어느
파일이 선택되든 같은 이름을 내보내야 합니다. 한쪽에만 있는 이름은
`Name [only if dart.library.io]`나 `Name [not if dart.library.io]`로 적힙니다.
이런 줄이 생기면 플랫폼에 따라 API가 달라진다는 뜻이므로 의도한 것인지
확인합니다.

스냅샷은 **이름만** 고정합니다. 생성자, 멤버, 시그니처가 바뀌는 것은 이
테스트가 잡지 않습니다.

## 테스트가 실패하면

**루트**에서 실행합니다.

```bash
dart test tool/test/public_api_test.dart
```

예상 결과: 스냅샷과 트리가 같으면 `All tests passed!`. 다르면 다음과 같은
메시지와 함께 실패합니다.

```text
❌ The public API of package:coui_core/coui_core.dart changed.
   Now exported, not in the snapshot (1):
     + CoreNewName
   In the snapshot, no longer exported (1):
     - CoreOldName
```

| 메시지 | 뜻 | 할 일 |
|---|---|---|
| `+ Name` | 새 이름이 공개됐습니다 | 공개하려던 이름이면 스냅샷을 갱신합니다. 아니면 이름을 `_`로 시작하게 하거나, export에 `show`·`hide`를 쓰거나, export하지 않는 파일로 옮깁니다 |
| `- Name` | 공개되던 이름이 사라졌습니다 | 그 이름을 쓰던 소비자 코드가 컴파일되지 않습니다. [deprecation 절차](upgrading.md#deprecation)를 거쳤는지 확인합니다. 이름을 바꿨다면 `+`와 `-`가 함께 나옵니다 |
| `+`·`-` 뒤에 `package:… show Name`이나 `hide Name` | 다른 패키지에서 다시 내보내는 범위가 바뀌었습니다 | 위 두 줄과 같은 기준으로 판단합니다 |
| `… has no snapshot` | 새 공개 라이브러리에 스냅샷이 없습니다 | 스냅샷을 갱신하면 파일이 생깁니다 |
| `… belongs to no public library` | 공개 라이브러리가 없어진 스냅샷 파일입니다 | 라이브러리를 지운 것이 의도인지 확인한 뒤 스냅샷을 갱신하면 파일이 지워집니다 |
| `… is not in the generated form` | 항목은 맞지만 정렬이나 머리말이 생성 결과와 다릅니다 | 스냅샷을 갱신합니다 |
| `<경로>:<줄>: Unrecognised top-level declaration`처럼 파일 경로로 시작하는 메시지 | 스캐너가 읽지 못하는 구문입니다 | 스냅샷을 고치지 않습니다. [`tool/public_api.dart`](../../tool/public_api.dart)가 그 구문을 읽게 고치고 [`tool/test/public_api_test.dart`](../../tool/test/public_api_test.dart)에 사례를 추가합니다 |

## 스냅샷 갱신

**루트**에서 실행합니다.

```bash
dart run tool/public_api.dart --update
git diff -- tool/test/public_api
```

예상 결과: 의도한 줄만 바뀝니다. 추가된 줄 하나하나가 소비자에게 하는
약속이므로 diff를 줄 단위로 읽습니다. 스냅샷 파일은 손으로 고치지 않습니다.
정렬이나 형식이 생성 결과와 다르면 테스트가 실패합니다.

컴포넌트의 클래스 이름을 바꾸거나 지웠다면 [MCP 데이터](mcp-data.md)도 다시
생성합니다. 그 데이터는 컴포넌트마다 클래스 이름을 싣고, 이름이 스냅샷에 있는지
생성할 때 확인합니다. 컴포넌트 페이지의 `title`이 옛 이름이면 생성기가 그
페이지를 가리키며 실패합니다.

파일을 바꾸지 않고 확인만 하려면 `dart run tool/public_api.dart --check`를
실행합니다. 차이가 있으면 같은 메시지를 내고 종료 코드 1로 끝납니다. 인자 없이
실행하면 라이브러리별 이름 수만 출력하고, 모르는 인자는 거부합니다.

## PR에 적을 것

- **추가된 이름:** 소비자가 그 이름으로 무엇을 하는지 적습니다. 패키지
  안에서만 쓰는 이름이면 공개하지 않습니다.
- **사라지거나 바뀐 이름:** 옛 코드와 새 코드를 함께 보이고 deprecation을
  거쳤는지 적습니다. 기준은 [호환성과 업그레이드](upgrading.md)에 있습니다.

## 동작 방식과 한계

- 텍스트 스캔입니다. 의존성을 해석하지 않고 파일을 읽어 주석과 문자열을
  건너뛴 뒤 최상위 선언만 읽습니다. 그래서 `dart test`가 도는 곳이면 어디서나
  실행됩니다.
- 읽지 못하는 구문은 건너뛰지 않고 실패합니다. 조용히 빠진 이름은 스냅샷에서
  드러나지 않기 때문입니다.
- 라이브러리들이 서로를 export하는 순환은 Dart에서 허용되지만 이 도구는 따라가지
  않고 `Export cycle: …`로 실패합니다.
- 게시하는 패키지 목록은 `tool/public_api.dart`의
  `kPublishedPackageDirectories`입니다. workspace 패키지 가운데
  `publish_to: none`이 없는 것과 이 목록이 다르면 테스트가 실패합니다.
- CI에서는 `Package checks` 워크플로의 `parity` 잡이 `tool/test`를 실행할 때
  함께 돕니다.
