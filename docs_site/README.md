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
두 언어가 모두 없으면 한국어를 사용합니다.

헤더와 검색 등 상호작용 문구는 `i18n/ui/*.i18n.json`을 수정하고
`dart run slang`으로 생성합니다. 문서 본문은 Markdown과 Jaspr 컴포넌트를 함께
렌더하므로, 원문을 바꾼 뒤 빌드하고 `dart run tool/extract_messages.dart`로
`i18n/docs_ko.i18n.json`을 갱신하세요. 같은 키의 영어 문구를
`i18n/docs_en.i18n.json`에 추가합니다. 키는 원문에서 파생되므로 수정한
문장이 오래된 번역과 연결되지 않습니다. 문장 안의 링크나 인라인 코드는
`⟦0:…⟧` 표지를 보존하면서 위치를 옮길 수 있습니다. 발행 도구는 Slang으로
영어 문구를 읽고 누락된 번역이나 잘못된 표지를 검사합니다.
