# MockupBrowser

Browser and app window frame

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/mockup-browser
- Related: [Mockup](mockup.md), [MockupDevice](mockup-device.md), [MockupCode](mockup-code.md), [Card](card.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MockupBrowserExample extends StatefulWidget {
  const MockupBrowserExample({super.key});

  @override
  State<MockupBrowserExample> createState() => _MockupBrowserExampleState();
}

class _MockupBrowserExampleState extends State<MockupBrowserExample> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 380,
      height: 200,
      child: MockupBrowser(
        addressBar: 'example.com',
        child: Center(child: Text('콘텐츠')),
      ),
    );
  }
}
```
