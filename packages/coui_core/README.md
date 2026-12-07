# CoUI Core

CoUI Core defines the design tokens, theme presets, and component contracts used by CoUI's Flutter and Jaspr packages. A value such as `CoreSpace.space16` has a shared meaning across apps and websites. Flutter resolves it to a layout value, and Jaspr can use it through a utility such as `p-space16`. [Foundations](https://coui.cocode.im/tokens/overview/)

## Built with CoUI

Miracle Alarm lets people wake up to a favorite YouTube video and follow a morning routine. The Cocode team used CoUI to design, build and launch the website and mobile app in one week. [Visit Miracle Alarm](https://www.miraclealarm.com/) · [View on the App Store](https://apps.apple.com/us/app/id6835267597)

## Use Core in shared Dart code

Flutter and Web bring in Core as a dependency. Add it directly when a Dart package needs to refer to the same tokens and types across platforms.

```sh
dart pub add coui_core
```

```dart
import 'package:coui_core/coui_core.dart';

const saveButtonVariant = CoreButtonVariant.primary;
const formSpacing = CoreSpace.space16;
```

The platform libraries re-export these types. Use `saveButtonVariant` as the `variant` of a Flutter or Jaspr `Button`, and `formSpacing` wherever a layout takes a logical pixel value. [Button examples](https://coui.cocode.im/components/button/) · [Theming](https://coui.cocode.im/guides/theming/)

## CoUI packages

| Package | Use it for |
| --- | --- |
| [coui_flutter](https://pub.dev/documentation/coui_flutter/latest/) | Building Flutter screens with CoUI widgets and themes |
| [coui_web](https://pub.dev/documentation/coui_web/latest/) | Rendering CoUI components as HTML with Jaspr |
| [coui_core](https://pub.dev/documentation/coui_core/latest/) | Sharing design tokens, theme presets and component contracts in Dart |

## License

CoUI Core is maintained by Cocode Inc. under the MIT License. [License](LICENSE) · [CoUI repository](https://github.com/coco-de/coui)
