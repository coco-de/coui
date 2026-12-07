# coui_i10n

CoUI의 Widgetbook과 문서 앱에서 사용하는 번역 문자열을 제공합니다. Flutter 위젯은 `TranslationProvider` 아래에서 `context.translations`로 현재 언어의 문구를 읽을 수 있습니다. [CoUI 컴포넌트 문서](https://coui.cocode.im/components-overview/)

## 번역 사용

다음 위젯은 다이얼로그 예제의 취소 문구를 표시합니다. 상위에 `TranslationProvider(child: …)`를 두면 언어가 바뀔 때 문구도 갱신됩니다.

```dart
import 'package:coui_i10n/coui_i10n.dart';
import 'package:flutter/widgets.dart';

class CancelLabel extends StatelessWidget {
  const CancelLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(context.translations.widgetbook.dialog.cancel);
  }
}
```

## 번역 키 추가

`lib/src/json/`의 언어별 JSON 파일에 키를 추가한 뒤 저장소 루트에서 번역 접근자를 생성하고 누락된 키를 검사합니다.

```sh
melos run generate:locale
melos run translate:validate
```

생성된 Dart 파일은 `lib/src/translations/`에 있습니다. [번역 자동화 안내](README_AUTO_TRANSLATE.md)
