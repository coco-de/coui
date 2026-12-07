# CoUI MCP 사용 예시

<!-- 생성한 파일입니다. 고치지 말고 `cd packages/coui_mcp && dart run tool/gen_examples.dart` 로 다시 만듭니다. -->

서버가 등록한 툴과 리소스, 그리고 툴마다 요청 하나와 그 응답입니다. 응답은 서버를 실제로 띄워 받은 것이고, 생성 툴이 돌려준 코드만 줄 수로 바꿨습니다.

서버가 하는 일과 지금의 한계는 [MCP 가이드](../../docs_core/content/guides/mcp.md)에 있습니다.

## 툴

| 툴 | 필수 인자 | 설명 |
|---|---|---|
| `search_components` | `query` | Search CoUI components by name or description |
| `get_component_details` | `component_name` | Get detailed information about a specific component |
| `generate_component` | `component_name` | Generate code for a CoUI component. Supports both Flutter (coui_flutter) and Jaspr (coui_web) targets. |
| `generate_screen` | `screen_type` | Generate a complete screen scaffold. Supports both Flutter (coui_flutter) and Jaspr (coui_web) targets. |
| `generate_form` | `form_name`, `fields` | Generate a form with validation. Supports both Flutter (coui_flutter) and Jaspr (coui_web) targets. |
| `generate_pattern` | `pattern_name` | Generate a complete screen from a common pattern (login, profile, dashboard, etc.). Supports both Flutter and Jaspr targets (Jaspr currently supports login/form/dashboard; other patterns fall back to Flutter). |
| `list_patterns` | — | List all available screen patterns |
| `customize_style` | `component_name`, `style_options` | Generate custom style code for a component. Supports both Flutter (style class) and Jaspr (Tailwind classes) targets. |
| `validate_component` | `component_name` | Validate component usage and properties |
| `analyze_accessibility` | `component_name` | Analyze component accessibility and get recommendations |
| `suggest_improvements` | `code` | Analyze Flutter code and suggest improvements |

## 리소스

| URI | 설명 |
|---|---|
| `coui://component/{name}/overview` | Name, summary, category and the class on each platform |
| `coui://component/{name}/examples` | The examples of the documentation, for every platform the component supports |
| `coui://component/{name}/examples/{target}` | The same examples for flutter or jaspr only |
| `coui://component/{name}/api` | API reference with properties and variants |
| `coui://component/{name}/accessibility` | WCAG compliance and a11y guidelines |
| `coui://tokens/{type}` | Design system tokens (colors, spacing, typography, sizes) |
| `coui://category/{category}` | Components grouped by category |
| `coui://docs/llm-guide` | Setup for both platforms and a line for every component |
| `coui://docs/quick-reference` | Every component with its class on each platform |
| `coui://docs/common-patterns` | Default examples of the components common screens are built from |
| `coui://docs/component-metadata` | JSON metadata of every documented component |

## 툴 호출

`code`의 값은 줄 수만 적습니다. 생성 툴의 코드는 킷의 지금 API보다 오래된 템플릿에서 나와, 킷에 없는 이름을 씁니다. 응답의 `imports`와 속성 목록도 같은 템플릿에서 나옵니다. 받은 코드는 `dart analyze`로 확인하고, 실제 이름과 import는 컴포넌트의 예제 리소스에서 읽습니다.

### `search_components`

**이름이나 설명으로 찾기**

요청:

```json
{
  "name": "search_components",
  "arguments": {
    "query": "date picker"
  }
}
```

응답:

```json
{
  "query": "date picker",
  "results_count": 1,
  "results": [
    {
      "name": "date_picker",
      "displayName": "DatePicker",
      "description": "Date selector",
      "category": "form",
      "documentation": "https://coui.cocode.im/components/date-picker",
      "platforms": {
        "flutter": {
          "supported": true,
          "package": "package:coui_flutter/coui_flutter.dart",
          "className": "DatePicker",
          "exampleCount": 5
        },
        "jaspr": {
          "supported": true,
          "package": "package:coui_web/coui_web.dart",
          "className": "DatePicker",
          "exampleCount": 5
        }
      }
    }
  ]
}
```

### `get_component_details`

**컴포넌트 하나의 정보**

요청:

```json
{
  "name": "get_component_details",
  "arguments": {
    "component_name": "Avatar"
  }
}
```

응답:

```json
{
  "name": "avatar",
  "displayName": "Avatar",
  "description": "User avatar",
  "category": "display",
  "documentation": "https://coui.cocode.im/components/avatar",
  "platforms": {
    "flutter": {
      "supported": true,
      "package": "package:coui_flutter/coui_flutter.dart",
      "className": "Avatar",
      "exampleCount": 6
    },
    "jaspr": {
      "supported": true,
      "package": "package:coui_web/coui_web.dart",
      "className": "Avatar",
      "exampleCount": 6
    }
  }
}
```

### `generate_component`

**컴포넌트 하나의 코드**

요청:

```json
{
  "name": "generate_component",
  "arguments": {
    "component_name": "button",
    "variant": "primary",
    "properties": {
      "text": "Submit",
      "size": "lg"
    }
  }
}
```

응답:

```json
{
  "target": "flutter",
  "component": "button",
  "variant": "primary",
  "code": "(Dart 7줄)",
  "imports": "import 'package:flutter/material.dart';\nimport 'package:coui_flutter/coui_flutter.dart';"
}
```

**Web 코드로 받기**

요청:

```json
{
  "name": "generate_component",
  "arguments": {
    "component_name": "button",
    "variant": "primary",
    "properties": {
      "text": "Submit"
    },
    "target": "jaspr"
  }
}
```

응답:

```json
{
  "target": "jaspr",
  "component": "button",
  "variant": "primary",
  "code": "(Dart 6줄)",
  "imports": "import 'package:jaspr/jaspr.dart';\nimport 'package:coui_web/coui_web.dart';"
}
```

### `generate_screen`

**화면 골격**

요청:

```json
{
  "name": "generate_screen",
  "arguments": {
    "screen_type": "list",
    "title": "Users"
  }
}
```

응답:

```json
{
  "target": "flutter",
  "screen_type": "list",
  "title": "Users",
  "code": "(Dart 32줄)",
  "imports": "import 'package:flutter/material.dart';\nimport 'package:coui_flutter/coui_flutter.dart';"
}
```

### `generate_form`

**검증이 붙은 폼**

요청:

```json
{
  "name": "generate_form",
  "arguments": {
    "form_name": "sign_up",
    "fields": [
      {
        "name": "email",
        "type": "email",
        "required": true
      },
      {
        "name": "password",
        "type": "password",
        "required": true
      }
    ]
  }
}
```

응답:

```json
{
  "target": "flutter",
  "form_name": "sign_up",
  "fields": [
    {
      "name": "email",
      "type": "email",
      "required": true
    },
    {
      "name": "password",
      "type": "password",
      "required": true
    }
  ],
  "code": "(Dart 64줄)",
  "imports": "import 'package:flutter/material.dart';\nimport 'package:coui_flutter/coui_flutter.dart';"
}
```

### `list_patterns`

**패턴 목록**

요청:

```json
{
  "name": "list_patterns",
  "arguments": {}
}
```

응답:

```json
{
  "patterns": [
    {
      "name": "login",
      "displayName": "Login Screen",
      "description": "Authentication screen with email/password",
      "category": "auth"
    },
    {
      "name": "profile",
      "displayName": "Profile Screen",
      "description": "User profile with editable fields",
      "category": "user"
    },
    {
      "name": "dashboard",
      "displayName": "Dashboard",
      "description": "Dashboard with stats and charts",
      "category": "overview"
    },
    {
      "name": "list-detail",
      "displayName": "List-Detail",
      "description": "Master-detail split view",
      "category": "layout"
    },
    {
      "name": "settings",
      "displayName": "Settings",
      "description": "Settings screen with sections",
      "category": "configuration"
    },
    {
      "name": "form",
      "displayName": "Form",
      "description": "Generic form with validation",
      "category": "input"
    },
    {
      "name": "crud",
      "displayName": "CRUD Interface",
      "description": "Complete create/read/update/delete",
      "category": "data"
    },
    {
      "name": "master-detail",
      "displayName": "Master-Detail",
      "description": "Responsive master-detail layout",
      "category": "layout"
    }
  ],
  "count": 8
}
```

### `generate_pattern`

**화면 패턴**

요청:

```json
{
  "name": "generate_pattern",
  "arguments": {
    "pattern_name": "login"
  }
}
```

응답:

```json
{
  "target": "flutter",
  "pattern": "login",
  "code": "(Dart 104줄)",
  "description": "A complete login screen with email/password fields and optional social login"
}
```

**Web 코드가 없는 패턴**

요청:

```json
{
  "name": "generate_pattern",
  "arguments": {
    "pattern_name": "profile",
    "target": "jaspr"
  }
}
```

응답:

```json
{
  "target": "jaspr",
  "pattern": "profile",
  "code": "(Dart 139줄)",
  "description": "User profile screen with editable fields and settings",
  "note": "Pattern \"profile\" is not yet ported to Jaspr; returning Flutter code. Supported Jaspr patterns: login, form, dashboard."
}
```

### `customize_style`

**스타일 오버라이드**

요청:

```json
{
  "name": "customize_style",
  "arguments": {
    "component_name": "button",
    "style_options": {
      "size": "lg"
    }
  }
}
```

응답:

```json
{
  "target": "flutter",
  "component": "button",
  "style_options": {
    "size": "lg"
  },
  "code": "(Dart 3줄)"
}
```

### `validate_component`

**속성 검증**

요청:

```json
{
  "name": "validate_component",
  "arguments": {
    "component_name": "button",
    "properties": {
      "size": "huge"
    }
  }
}
```

응답:

```json
{
  "valid": false,
  "errors": [
    "Button must have either \"child\" or \"text\" property",
    "Invalid button size: huge. Valid values: xs, sm, md, lg, xl"
  ],
  "warnings": [
    "Button without onPressed callback will be disabled"
  ],
  "suggestions": []
}
```

### `analyze_accessibility`

**접근성 분석**

요청:

```json
{
  "name": "analyze_accessibility",
  "arguments": {
    "component_name": "button",
    "properties": {
      "icon": "add"
    }
  }
}
```

응답:

```json
{
  "score": 80,
  "level": "Good",
  "issues": [
    "Icon-only button missing semanticLabel"
  ],
  "recommendations": [
    "Consider using explicit button style for better color contrast"
  ]
}
```

### `suggest_improvements`

**코드 개선 제안**

요청:

```json
{
  "name": "suggest_improvements",
  "arguments": {
    "code": "class Greeting extends StatelessWidget {\n  Widget build(BuildContext context) => const Gap(8);\n}"
  }
}
```

응답:

```json
{
  "improvements": [
    {
      "type": "suggestion",
      "message": "StatelessWidget without const constructor",
      "suggestion": "Add const constructor for better performance",
      "line": 1
    },
    {
      "type": "suggestion",
      "message": "Widget without key parameter",
      "suggestion": "Add {super.key} to constructor",
      "line": 1
    }
  ],
  "count": 2,
  "has_errors": false,
  "has_warnings": false
}
```

## 리소스 읽기

### 컴포넌트 하나의 개요

`coui://component/button/overview`

```json
{
  "name": "button",
  "displayName": "Button",
  "description": "Clickable button",
  "category": "control",
  "documentation": "https://coui.cocode.im/components/button",
  "platforms": {
    "flutter": {
      "supported": true,
      "package": "package:coui_flutter/coui_flutter.dart",
      "className": "Button",
      "exampleCount": 10
    },
    "jaspr": {
      "supported": true,
      "package": "package:coui_web/coui_web.dart",
      "className": "Button",
      "exampleCount": 10
    }
  }
}
```

### 카테고리 하나의 컴포넌트

`coui://category/icon`

```json
{
  "category": "icon",
  "count": 1,
  "components": [
    {
      "name": "icon",
      "displayName": "Icon",
      "description": "Icon display",
      "category": "icon",
      "documentation": "https://coui.cocode.im/components/icon",
      "platforms": {
        "flutter": {
          "supported": true,
          "package": "package:coui_flutter/coui_flutter.dart",
          "className": "Icon",
          "exampleCount": 4
        },
        "jaspr": {
          "supported": true,
          "package": "package:coui_web/coui_web.dart",
          "className": "Icon",
          "exampleCount": 4
        }
      }
    }
  ]
}
```
