# MockupBrowser examples for Flutter

Browser and app window frame

- Package: `coui_flutter`
- Class: `MockupBrowser`
- Documentation: https://coui.cocode.im/components/mockup-browser

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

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
