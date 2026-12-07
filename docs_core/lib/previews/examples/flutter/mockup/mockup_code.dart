// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

import '../../mockup_inspection.dart';

/// The code shown beside the Flutter previews of `mockup`, by variant.
String mockupCode(String? variant) {
  return switch (variant) {
    'inspector' => MockupInspection().code,
    'chain' => _mockupChainExample,
    'browser' => _mockupBrowserExample,
    'app' => _mockupAppExample,
    'tablet' => _mockupDeviceTabletExample,
    'landscape' => _mockupDeviceLandscapeExample,
    _ => _mockupDeviceExample,
  };
}

/// The code shown beside the Flutter previews of `mockup-browser`, by variant.
String mockupBrowserCode(String? variant) => _mockupBrowserExample;

/// The code shown beside the Flutter previews of `mockup-code`, by variant.
String mockupCodePageCode(String? variant) {
  return switch (variant) {
    'tones' => _mockupCodeTonesExample,
    _ => _mockupCodeExample,
  };
}

/// The code shown beside the Flutter previews of `mockup-device`, by variant.
String mockupDeviceCode(String? variant) {
  return switch (variant) {
    'flat' => _mockupDeviceFlatExample,
    'screen-brightness' => _mockupDeviceScreenBrightnessExample,
    _ => _mockupDeviceExample,
  };
}

// mockup/mockup_chain_example.dart
const _mockupChainExample = '''
class MockupChainExample extends StatefulWidget {
  const MockupChainExample({super.key});

  @override
  State<MockupChainExample> createState() => _MockupChainExampleState();
}

class _MockupChainExampleState extends State<MockupChainExample> {
  @override
  Widget build(BuildContext context) {
    return MockupBrowser(
      addressBar: 'https://coui.dev',
      child: const Text('페이지 콘텐츠'),
    ).radius8.primary;
  }
}''';

// mockup/mockup_browser_example.dart
const _mockupBrowserExample = '''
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
}''';

// mockup/mockup_app_example.dart
const _mockupAppExample = '''
class MockupAppExample extends StatefulWidget {
  const MockupAppExample({super.key});

  @override
  State<MockupAppExample> createState() => _MockupAppExampleState();
}

class _MockupAppExampleState extends State<MockupAppExample> {
  @override
  Widget build(BuildContext context) {
    return MockupBrowser(
      addressBar: null,
      child: Text('앱 콘텐츠').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_tablet_example.dart
const _mockupDeviceTabletExample = '''
class MockupDeviceTabletExample extends StatefulWidget {
  const MockupDeviceTabletExample({super.key});

  @override
  State<MockupDeviceTabletExample> createState() => _MockupDeviceTabletExampleState();
}

class _MockupDeviceTabletExampleState extends State<MockupDeviceTabletExample> {
  @override
  Widget build(BuildContext context) {
    return MockupDevice(
      device: .tablet,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_landscape_example.dart
const _mockupDeviceLandscapeExample = '''
class MockupDeviceLandscapeExample extends StatefulWidget {
  const MockupDeviceLandscapeExample({super.key});

  @override
  State<MockupDeviceLandscapeExample> createState() => _MockupDeviceLandscapeExampleState();
}

class _MockupDeviceLandscapeExampleState extends State<MockupDeviceLandscapeExample> {
  @override
  Widget build(BuildContext context) {
    return MockupDevice(
      orientation: .landscape,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_example.dart
const _mockupDeviceExample = '''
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
}''';

// mockup/mockup_code_tones_example.dart
const _mockupCodeTonesExample = '''
class MockupCodeTonesExample extends StatelessWidget {
  const MockupCodeTonesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MockupCode.fromList(const [
      CoreCodeLine(text: '> flutter run', prefix: '1', tone: .muted),
      CoreCodeLine(text: 'Building web application...', prefix: '2'),
      CoreCodeLine(text: 'http://localhost:8080', prefix: '3', tone: .link),
      CoreCodeLine(text: 'Built in 12.4s', prefix: '4', tone: .success),
      CoreCodeLine(text: '2 unused imports', prefix: '5', tone: .warning),
      CoreCodeLine(text: 'lib/main.dart:12 failed', prefix: '6', tone: .error),
    ]);
  }
}''';

// mockup/mockup_code_example.dart
const _mockupCodeExample = r'''
class MockupCodeExample extends StatefulWidget {
  const MockupCodeExample({super.key});

  @override
  State<MockupCodeExample> createState() => _MockupCodeExampleState();
}

class _MockupCodeExampleState extends State<MockupCodeExample> {
  @override
  Widget build(BuildContext context) {
    return MockupCode.fromString(
      "void main() {\n  print('Hello!');\n}",
      showLineNumbers: true,
    );
  }
}''';

// mockup/mockup_device_flat_example.dart
const _mockupDeviceFlatExample = '''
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
}''';

// mockup/mockup_device_screen_brightness_example.dart
const _mockupDeviceScreenBrightnessExample = '''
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
}''';
