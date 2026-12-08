# CoUI MCP 사용 예시

<!-- 생성한 파일입니다. 고치지 말고 `cd packages/coui_mcp && dart run tool/gen_examples.dart` 로 다시 만듭니다. -->

서버가 등록한 툴과 리소스, 그리고 툴마다 요청과 그 응답입니다. 응답은 서버를 실제로 띄워 받은 것입니다.

서버가 하는 일과 지금의 한계는 [MCP 가이드](../../docs_core/content/guides/mcp.md)에 있습니다.

## 툴

| 툴 | 필수 인자 | 설명 |
|---|---|---|
| `search_components` | `query` | Search CoUI components by name or description |
| `get_component_details` | `component_name` | Get detailed information about a specific component |
| `generate_component` | `component_name` | Code of a CoUI component, as the documentation shows it: its default example, or the example "variant" names, with the imports of its file. For Flutter (coui_flutter) or Jaspr (coui_web). |
| `generate_pattern` | `pattern_name` | The components a common screen is built from, each with its default example of the documentation. The examples are not composed into one screen. For Flutter (coui_flutter) or Jaspr (coui_web). |
| `list_patterns` | — | The screens generate_pattern knows, with the components of each |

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

응답의 `code`는 JSON 안에 한 줄로 두지 않고 응답 아래에 Dart 코드로 따로 적습니다. 코드는 문서의 예제 그대로이고 그 파일의 import가 붙어 있습니다. 툴이 인자에 맞춰 코드를 고쳐 쓰지는 않습니다.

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

**컴포넌트의 기본 예제**

요청:

```json
{
  "name": "generate_component",
  "arguments": {
    "component_name": "button"
  }
}
```

응답:

```json
{
  "target": "flutter",
  "component": "button",
  "class": "Button",
  "example": "Default (primary)",
  "code": "(아래 코드 1)",
  "imports": "import 'package:coui_flutter/coui_flutter.dart';",
  "variants": [
    "primary",
    "chain",
    "secondary",
    "tonal",
    "outline",
    "ghost",
    "destructive",
    "plain",
    "card",
    "cast-motion"
  ],
  "documentation": "https://coui.cocode.im/components/button",
  "resource": "coui://component/button/examples/flutter"
}
```

코드 1:

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ButtonPrimaryExample extends StatefulWidget {
  const ButtonPrimaryExample({super.key});

  @override
  State<ButtonPrimaryExample> createState() => _ButtonPrimaryExampleState();
}

class _ButtonPrimaryExampleState extends State<ButtonPrimaryExample> {
  @override
  Widget build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.primary,
      onPressed: () {},
      child: Text('기본').lineLimit(1).ellipsis,
    );
  }
}
```

**이름으로 고른 예제를 Web 코드로**

요청:

```json
{
  "name": "generate_component",
  "arguments": {
    "component_name": "button",
    "variant": "secondary",
    "target": "jaspr"
  }
}
```

응답:

```json
{
  "target": "jaspr",
  "component": "button",
  "class": "Button",
  "example": "secondary",
  "code": "(아래 코드 1)",
  "imports": "import 'package:coui_web/coui_web.dart';",
  "variants": [
    "primary",
    "chain",
    "secondary",
    "tonal",
    "outline",
    "ghost",
    "destructive",
    "plain",
    "card",
    "cast-motion"
  ],
  "documentation": "https://coui.cocode.im/components/button",
  "resource": "coui://component/button/examples/jaspr"
}
```

코드 1:

```dart
import 'package:coui_web/coui_web.dart';

class ButtonSecondaryExample extends StatefulComponent {
  const ButtonSecondaryExample({super.key});

  @override
  State<ButtonSecondaryExample> createState() => _ButtonSecondaryExampleState();
}

class _ButtonSecondaryExampleState extends State<ButtonSecondaryExample> {
  @override
  Component build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.secondary,
      onPressed: () {},
      child: Text('보조').lineLimit(1).ellipsis,
    );
  }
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
      "name": "sign-in-and-sign-up",
      "title": "Sign-in and sign-up",
      "description": "A few fields that are validated, and a button that submits them.",
      "components": [
        "form",
        "text_field",
        "checkbox",
        "button"
      ]
    },
    {
      "name": "dashboard",
      "title": "Dashboard",
      "description": "Figures to read at a glance, grouped into cards and sections.",
      "components": [
        "stat",
        "card",
        "progress",
        "tabs"
      ]
    },
    {
      "name": "profile",
      "title": "Profile",
      "description": "Who someone is, and the facts about them.",
      "components": [
        "avatar",
        "description_card",
        "badge"
      ]
    },
    {
      "name": "list",
      "title": "List",
      "description": "Rows of records, with paging and a state for when there are none.",
      "components": [
        "table",
        "pagination",
        "empty_state"
      ]
    },
    {
      "name": "settings",
      "title": "Settings",
      "description": "Preferences that are switched on and off, or picked from a few options.",
      "components": [
        "switch_field",
        "select",
        "radio_group"
      ]
    },
    {
      "name": "search",
      "title": "Search",
      "description": "Finding an item or a command by typing.",
      "components": [
        "command_search",
        "autocomplete"
      ]
    },
    {
      "name": "confirmation-and-feedback",
      "title": "Confirmation and feedback",
      "description": "Asking before an action, and saying what happened after it.",
      "components": [
        "dialog",
        "toast",
        "alert"
      ]
    },
    {
      "name": "app-shell",
      "title": "App shell",
      "description": "The frame every screen sits in: the bar at the top and the navigation.",
      "components": [
        "scaffold",
        "app_bar",
        "navigation_bar"
      ]
    }
  ],
  "count": 8
}
```

### `generate_pattern`

**화면을 이루는 컴포넌트의 예제**

요청:

```json
{
  "name": "generate_pattern",
  "arguments": {
    "pattern_name": "profile"
  }
}
```

응답:

```json
{
  "target": "flutter",
  "pattern": "profile",
  "title": "Profile",
  "description": "Who someone is, and the facts about them.",
  "components": [
    {
      "component": "avatar",
      "class": "Avatar",
      "example": "Default",
      "code": "(아래 코드 1)",
      "imports": "import 'package:coui_flutter/coui_flutter.dart';",
      "documentation": "https://coui.cocode.im/components/avatar"
    },
    {
      "component": "description_card",
      "class": "DescriptionCard",
      "example": "Default",
      "code": "(아래 코드 2)",
      "imports": "import 'package:coui_flutter/coui_flutter.dart';",
      "documentation": "https://coui.cocode.im/components/description-card"
    },
    {
      "component": "badge",
      "class": "Badge",
      "example": "Default",
      "code": "(아래 코드 3)",
      "imports": "import 'package:coui_flutter/coui_flutter.dart';",
      "documentation": "https://coui.cocode.im/components/badge"
    }
  ],
  "note": "Each code is the default example of one component, as the documentation shows it. They are not composed into one screen."
}
```

코드 1:

```dart
import 'package:coui_flutter/coui_flutter.dart';

class AvatarDefaultExample extends StatefulWidget {
  const AvatarDefaultExample({super.key});

  @override
  State<AvatarDefaultExample> createState() => _AvatarDefaultExampleState();
}

class _AvatarDefaultExampleState extends State<AvatarDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const Avatar(
      initials: 'A',
    );
  }
}
```

코드 2:

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DescriptionCardDefaultExample extends StatelessWidget {
  const DescriptionCardDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DescriptionCard(
      title: '주문 상세',
      rows: [
        DescriptionRow(label: '주문번호', value: 'ORD-2025-00391'),
        DescriptionRow(label: '상품', value: 'AirPods Pro 2'),
        DescriptionRow(label: '합계', value: '369,000원', isEmphasized: true),
      ],
    );
  }
}
```

코드 3:

```dart
import 'package:coui_flutter/coui_flutter.dart';

class BadgeDefaultExample extends StatelessWidget {
  const BadgeDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Every default — a neutral tone, tonal strength, a word, md.
    return const Badge(child: Text('신규'));
  }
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
