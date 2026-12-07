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

헤더의 테마 메뉴에서는 CoUI `ThemeController`로 오션·숲·선셋의 네 가지 색상을
미리 보고, CoUI 기본·브랜드 테마와 테마 편집기의 프리셋도 바로 고를 수 있습니다.
선택은 브라우저에 저장됩니다. 해·달 버튼은 빠른 팔레트의 밝기를 전환하며,
밝기가 정해진 daisyUI 프리셋에서는 해당 밝기의 CoUI 기본 테마로 전환합니다.

헤더와 검색 등 상호작용 문구는 `i18n/ui/*.i18n.json`을 수정하고
`dart run slang`으로 생성합니다. 문서 본문은 Markdown과 Jaspr 컴포넌트를 함께
렌더하므로, 원문을 바꾼 뒤 빌드하고 `dart run tool/extract_messages.dart`로
`i18n/docs_ko.i18n.json`을 갱신하세요. 같은 키의 영어 문구를
`i18n/docs_en.i18n.json`에 추가합니다. 키는 원문에서 파생되므로 수정한
문장이 오래된 번역과 연결되지 않습니다. 문장 안의 링크나 인라인 코드는
`⟦0:…⟧` 표지를 보존하면서 위치를 옮길 수 있습니다. 발행 도구는 Slang으로
영어 문구를 읽고 누락된 번역이나 잘못된 표지를 검사합니다.

## 테마 편집기

`/theme-generator/`에서 CoUI 색상과 치수 토큰을 조절할 수 있습니다. CoUI 프리셋은
`PrimitiveCssGenerator`와 사이트의 브랜드 팔레트로 생성합니다. 추가 프리셋은
daisyUI 5.8.3의 색상과 모서리·테두리·깊이를 CoUI 역할에 맞춰 변환한 값입니다.
원본 라이선스는 `web/theme-generator/daisyui-LICENSE.txt`에 포함합니다.

복사한 CSS는 CoUI 기본 테마 CSS 뒤에 추가하고, 테마를 적용할 컨테이너에
`coui-custom-theme` 클래스를 붙이세요. 공유 링크에는 프리셋 이름과 수정한 토큰만
담기며, 미리보기에 입력한 프로젝트 이름은 포함되지 않습니다.
