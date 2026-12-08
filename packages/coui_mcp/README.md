# CoUI MCP

코딩 에이전트에서 Flutter와 Jaspr용 CoUI 컴포넌트를 검색하고 문서의 예제를 코드로 받는 MCP 서버입니다. 도구는 패키지에 포함된 메타데이터와 예제를 읽습니다. 생성자와 속성은 공식 컴포넌트 문서에서 확인할 수 있습니다. [컴포넌트 카탈로그](https://coui.cocode.im/components-overview/)

## 서버 연결

CoUI 저장소 루트에서 의존성을 설치합니다.

```sh
dart pub get
```

MCP 클라이언트 설정 파일에 아래 서버를 등록합니다. 서버는 클라이언트가 실행하며 표준 입력과 출력으로 JSON-RPC 메시지를 주고받습니다. 다른 디렉터리에서 실행하는 클라이언트에는 Dart 파일의 절대 경로를 지정하세요.

```json
{
  "mcpServers": {
    "coui": {
      "command": "dart",
      "args": ["run", "packages/coui_mcp/bin/coui_mcp.dart"]
    }
  }
}
```

## 버튼 예제 찾기

1. `search_components`에 `{"query": "button"}`을 전달합니다.
2. `coui://component/button/overview`에서 설명을 읽고 `coui://component/button/examples/jaspr`에서 문서 카탈로그의 Web 예제를 확인합니다.
3. `generate_component`에 `{"component_name": "button", "target": "jaspr"}`를 전달해 버튼의 기본 Web 예제를 import와 함께 받습니다. Flutter 예제에는 `"target": "flutter"`를 사용합니다.
4. 응답의 `variants`에서 다른 예제의 이름을 골라 `"variant": "secondary"`처럼 다시 요청합니다. 툴은 문서의 예제를 그대로 돌려주므로, 속성은 받은 코드에서 고칩니다. [Button](https://coui.cocode.im/components/button/)

화면 패턴, 리소스 URI, 데이터 경로 설정은 공식 연결 가이드에 정리되어 있습니다. [AI · MCP 가이드](https://coui.cocode.im/guides/mcp/)

서버의 요청과 실제 응답, 번들 데이터 생성 방법은 저장소에 있습니다. [요청과 응답 예시](EXAMPLES.md) · [데이터 생성 가이드](../../docs/contributing/mcp-data.md)

## 저장소에서 검증

```sh
cd packages/coui_mcp
dart test
```
