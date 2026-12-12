# docs_site

CoUI 컴포넌트 라이브러리 문서 사이트 (Jaspr)

## Running the project

Run your project using `jaspr serve`.

The development server will be available on `http://localhost:8080`.

## Building the project

Build your project using `jaspr build`.

The output will be located inside the `build/jaspr/` directory.

## 한국어와 영어 문서

`docs_site`에서 `jaspr build` 후 `dart run tool/localize_docs.dart`를 실행하면
`build/jaspr/ko/`와 `build/jaspr/en/`에 정적 HTML이 생깁니다. 언어 접두사가 없는
기존 링크는 저장한 선택, 브라우저 선호 언어 순으로 같은 문서를 엽니다.
두 언어가 모두 없으면 한국어를 사용합니다. 언어 메뉴는 현재 페이지의
`languages.<해시>.json`을 읽어 본문과 링크를 제자리에서 갱신합니다. 코드 블록,
입력 상태와 읽고 있던 문단이 유지됩니다. 각 언어의 직접 링크도 계속 사용할 수 있습니다.

헤더와 테마 편집기는 같은 CoUI `ThemeController`와 테마 설정을 공유합니다.
밝은 테마와 어두운 테마도 이 메뉴에서 고릅니다. 프리셋이나 토큰을 바꾸면 문서와
미리보기가 함께 갱신되며 선택과 편집값은 브라우저에 저장됩니다.

헤더와 검색 등 상호작용 문구는 `i18n/ui/*.i18n.json`을 수정하고
`dart run slang`으로 생성합니다. 문서 본문은 Markdown과 Jaspr 컴포넌트를 함께
렌더하므로, 원문을 바꾼 뒤 빌드하고 `dart run tool/extract_messages.dart`로
`i18n/docs_ko.i18n.json`을 갱신하세요. 같은 키의 영어 문구를
`i18n/docs_en.i18n.json`에 추가합니다. 키는 원문에서 파생되므로 수정한
문장이 오래된 번역과 연결되지 않습니다. 문장 안의 링크나 인라인 코드는
`⟦0:…⟧` 표지를 보존하면서 위치를 옮길 수 있습니다. 발행 도구는 Slang으로
영어 문구를 읽고 누락된 번역이나 잘못된 표지를 검사합니다.

추출 도구는 `docs_ko.i18n.json`을 통째로 다시 쓰므로, 고치지 않은 문장의 키가
함께 바뀔 수 있습니다. 두 가지이고, 어느 쪽도 발행을 막지 않습니다.

- 새로 생긴 키 가운데 발행 도구(`tool/localize_docs.dart`)의 `uiCopy`에 있는
  상호작용 문구(테마 프리셋, 미리보기 갤러리 등)는 영어를 `docs_en.i18n.json`에
  추가하지 않아도 됩니다. 발행 도구가 그 영어를 `i18n/ui/en.i18n.json`에서 먼저
  찾습니다.
- 사라진 키는 사이트가 더 이상 렌더하지 않는 문장입니다. `docs_en.i18n.json`에
  남은 같은 키는 쓰이지 않습니다.

그래서 추출 결과를 그대로 커밋해도 되고, 고친 문장의 키만 골라 커밋해도 됩니다.
영어가 꼭 있어야 하는 키는 발행 도구가 `Missing … English messages`로 알려 줍니다.

## 테마 편집기

`/theme-generator/`에서 48가지 프리셋의 색상, 모서리, 테두리, 크기, 여백, 그림자와
전환 시간을 조절할 수 있습니다. 브랜드 테마는 `PrimitiveCssGenerator`를 사용하며,
추가 팔레트는 CoUI의 색상 역할과 모션·치수 토큰에 맞춰 구성합니다.
색상 참고 자료의 라이선스는 `web/licenses/theme-palettes.txt`에 포함합니다.

복사한 CSS는 CoUI 기본 테마 CSS 뒤에 추가하고, 테마를 적용할 컨테이너에
`coui-custom-theme` 클래스를 붙이세요. 공유 링크에는 프리셋 이름과 수정한 토큰만
담기며, 미리보기에 입력한 프로젝트 이름은 포함되지 않습니다.
