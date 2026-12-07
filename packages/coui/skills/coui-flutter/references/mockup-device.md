# MockupDevice

Phone and tablet bezel frame

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/mockup-device
- Related: [Mockup](mockup.md), [MockupFoldable](mockup-foldable.md), [MockupBrowser](mockup-browser.md), [Card](card.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MockupDeviceExample extends StatefulWidget {
  const MockupDeviceExample({super.key});

  @override
  State<MockupDeviceExample> createState() => _MockupDeviceExampleState();
}

class _MockupDeviceExampleState extends State<MockupDeviceExample> {
  @override
  Widget build(BuildContext context) {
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
import 'package:coui_flutter/coui_flutter.dart';

class MockupDeviceFlatExample extends StatefulWidget {
  const MockupDeviceFlatExample({super.key});

  @override
  State<MockupDeviceFlatExample> createState() => _MockupDeviceFlatExampleState();
}

class _MockupDeviceFlatExampleState extends State<MockupDeviceFlatExample> {
  @override
  Widget build(BuildContext context) {
    return MockupDevice(
      finish: .flat,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}
```

### `screen-brightness`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MockupDeviceScreenBrightnessExample extends StatelessWidget {
  const MockupDeviceScreenBrightnessExample({super.key});

  @override
  Widget build(BuildContext context) {
    // A dark editor panel — dark whatever the page is — previewing a light
    // app: only the screen takes the light colours.
    return BrightnessScope(
      brightness: CoreBrightness.dark,
      child: Card(
        body: MockupDevice(
          finish: .flat,
          screenBrightness: CoreBrightness.light,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: CoreSpace.space12,
              children: [
                Text('라이트 앱').titleMedium.onSurface,
                Button(onPressed: () {}, child: const Text('열기')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```
