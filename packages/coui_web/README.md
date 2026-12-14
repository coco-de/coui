# CoUI for Jaspr Web

Build web pages in Dart with CoUI's component library for Jaspr. The Web package uses the same design tokens and component vocabulary as CoUI Flutter. Tailwind utilities and `--coui-*` CSS variables bring those values into the browser. [Foundations](https://coui.cocode.im/tokens/overview/) · [Component catalog](https://coui.cocode.im/components-overview/)

## Built with CoUI

Miracle Alarm lets people wake up to a favorite YouTube video and follow a morning routine. The Cocode team used CoUI to design, build and launch the website and mobile app in one week. [Visit Miracle Alarm](https://www.miraclealarm.com/) · [View on the App Store](https://apps.apple.com/us/app/id6835267597)

## Get started

Use Dart 3.13 or later and Jaspr `^0.24.0-beta.3`. Jaspr 0.24 is still a prerelease: move the project to it first, along with the matching betas of `jaspr_cli` and other Jaspr packages. Projects that stay on Jaspr 0.23 get `coui_web` 0.202.

```sh
dart pub add jaspr:^0.24.0-beta.3
dart pub add coui_web
```

Wrap your Jaspr page in `CoUIWeb` to make its theme available to the components. In the document head, load Tailwind CSS 3.4.17 and the Tailwind configuration and CSS variables from `ThemeConfig.defaults()`. The quick start also covers dark-mode styles and fonts. [Getting Started](https://coui.cocode.im/getting-started/)

```dart
import 'package:coui_web/coui_web.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return CoUIWeb(
      theme: ThemeData.coui,
      child: Button(
        variant: CoreButtonVariant.primary,
        onPressed: () {},
        child: const Text('Save changes'),
      ),
    );
  }
}
```

For the default light theme, pass the following list to the Jaspr document’s `head`. The configuration maps CoUI utility names to the CSS variables emitted by the same theme.

```dart
import 'package:coui_web/coui_web.dart';

List<Component> themeHead() {
  final theme = ThemeConfig.defaults();
  return [
    Component.element(
      tag: 'script',
      attributes: {'src': 'https://cdn.tailwindcss.com/3.4.17'},
    ),
    Component.element(tag: 'script', children: [RawText(theme.tailwindConfig)]),
    Component.element(tag: 'style', children: [RawText(theme.cssVariables)]),
  ];
}
```

Preview the button and its Flutter counterpart in the catalog. For page layouts and theme options, see the block catalog and theming guide. [Button](https://coui.cocode.im/components/button/) · [Blocks](https://coui.cocode.im/blocks/) · [Theming](https://coui.cocode.im/guides/theming/)

CoUI is pre-1.0 and public APIs can change between releases. [Changelog](CHANGELOG.md) · [Deprecation policy](https://github.com/coco-de/coui/blob/main/docs/contributing/upgrading.md#deprecation)

## CoUI packages

| Package | Use it for |
| --- | --- |
| [coui_flutter](https://pub.dev/documentation/coui_flutter/latest/) | Building Flutter screens with CoUI widgets and themes |
| [coui_web](https://pub.dev/documentation/coui_web/latest/) | Rendering CoUI components as HTML with Jaspr |
| [coui_core](https://pub.dev/documentation/coui_core/latest/) | Sharing design tokens, theme presets and component contracts in Dart |

## Credits and license

CoUI Web's component structure, the `UiComponent` and `UiComponentAttributes` base classes, and portions of its documentation comments originate from Deepyr by Philipp H. Gerber, licensed under the MIT License. The implementations here have largely been rewritten. [Deepyr](https://pub.dev/packages/deepyr)

The package license includes the upstream terms. See the repository's NOTICE for full attribution. [License](LICENSE) · [NOTICE](https://github.com/coco-de/coui/blob/main/NOTICE)
