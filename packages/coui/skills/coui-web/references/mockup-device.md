# MockupDevice

Phone and tablet bezel frame

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/mockup-device
- Related: [Mockup](mockup.md), [MockupFoldable](mockup-foldable.md), [MockupBrowser](mockup-browser.md), [Card](card.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class MockupDeviceExample extends StatefulComponent {
  const MockupDeviceExample({super.key});

  @override
  State<MockupDeviceExample> createState() => _MockupDeviceExampleState();
}

class _MockupDeviceExampleState extends State<MockupDeviceExample> {
  @override
  Component build(BuildContext context) {
    return MockupDevice(
      showCamera: true,
      showStatusBar: true,
      showGestureBar: true,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}
```

### `flat`

```dart
import 'package:coui_web/coui_web.dart';

class MockupDeviceFlatExample extends StatefulComponent {
  const MockupDeviceFlatExample({super.key});

  @override
  State<MockupDeviceFlatExample> createState() => _MockupDeviceFlatExampleState();
}

class _MockupDeviceFlatExampleState extends State<MockupDeviceFlatExample> {
  @override
  Component build(BuildContext context) {
    return MockupDevice(
      finish: .flat,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}
```

### `screen-brightness`

```dart
import 'package:coui_web/coui_web.dart';

class MockupDeviceScreenBrightnessExample extends StatelessComponent {
  const MockupDeviceScreenBrightnessExample({super.key});

  @override
  Component build(BuildContext context) {
    // A dark editor panel — dark whatever the page is — previewing a light
    // app: only the screen takes the light colours.
    return BrightnessScope(
      brightness: CoreBrightness.dark,
      child: Card(
        body: MockupDevice(
          finish: .flat,
          screenBrightness: CoreBrightness.light,
          child: div(
            [
              Text('라이트 앱').titleMedium.onSurface,
              Button(onPressed: () {}, child: const Text('열기')),
            ],
            classes:
                'flex flex-col items-center justify-center h-full '
                'gap-${CoreSpace.scale.space12}',
          ),
        ),
      ),
    );
  }
}
```
