// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

import '../../mockup_inspection.dart';

/// The code shown beside the Web previews of `mockup`, by variant.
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

/// The code shown beside the Web previews of `mockup-browser`, by variant.
String mockupBrowserCode(String? variant) => _mockupBrowserExample;

/// The code shown beside the Web previews of `mockup-code`, by variant.
String mockupCodePageCode(String? variant) {
  return switch (variant) {
    'tones' => _mockupCodeTonesExample,
    _ => _mockupCodeExample,
  };
}

/// The code shown beside the Web previews of `mockup-device`, by variant.
String mockupDeviceCode(String? variant) {
  return switch (variant) {
    'flat' => _mockupDeviceFlatExample,
    'screen-brightness' => _mockupDeviceScreenBrightnessExample,
    _ => _mockupDeviceExample,
  };
}

// mockup/mockup_chain_example.dart
const _mockupChainExample = '''
class MockupChainExample extends StatefulComponent {
  const MockupChainExample({super.key});

  @override
  State<MockupChainExample> createState() => _MockupChainExampleState();
}

class _MockupChainExampleState extends State<MockupChainExample> {
  @override
  Component build(BuildContext context) {
    return MockupBrowser(
      addressBar: 'https://coui.dev',
      child: Text('페이지 콘텐츠'),
    ).radius8.primary;
  }
}''';

// mockup/mockup_browser_example.dart
const _mockupBrowserExample = '''
class MockupBrowserExample extends StatefulComponent {
  const MockupBrowserExample({super.key});

  @override
  State<MockupBrowserExample> createState() => _MockupBrowserExampleState();
}

class _MockupBrowserExampleState extends State<MockupBrowserExample> {
  @override
  Component build(BuildContext context) {
    return div([
      MockupBrowser(
        addressBar: 'example.com',
        child: div([const Text('콘텐츠')], classes: 'flex items-center justify-center h-full'),
      ),
    ], styles: Styles(raw: {'width': '380px', 'height': '200px', 'max-width': '100%'}));
  }
}''';

// mockup/mockup_app_example.dart
const _mockupAppExample = '''
class MockupAppExample extends StatefulComponent {
  const MockupAppExample({super.key});

  @override
  State<MockupAppExample> createState() => _MockupAppExampleState();
}

class _MockupAppExampleState extends State<MockupAppExample> {
  @override
  Component build(BuildContext context) {
    return MockupBrowser(
      addressBar: null,
      child: Text('앱 콘텐츠').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_tablet_example.dart
const _mockupDeviceTabletExample = '''
class MockupDeviceTabletExample extends StatefulComponent {
  const MockupDeviceTabletExample({super.key});

  @override
  State<MockupDeviceTabletExample> createState() => _MockupDeviceTabletExampleState();
}

class _MockupDeviceTabletExampleState extends State<MockupDeviceTabletExample> {
  @override
  Component build(BuildContext context) {
    return MockupDevice(
      device: .tablet,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_landscape_example.dart
const _mockupDeviceLandscapeExample = '''
class MockupDeviceLandscapeExample extends StatefulComponent {
  const MockupDeviceLandscapeExample({super.key});

  @override
  State<MockupDeviceLandscapeExample> createState() => _MockupDeviceLandscapeExampleState();
}

class _MockupDeviceLandscapeExampleState extends State<MockupDeviceLandscapeExample> {
  @override
  Component build(BuildContext context) {
    return MockupDevice(
      orientation: .landscape,
      child: Text('앱 화면').bodyMedium.onSurface,
    );
  }
}''';

// mockup/mockup_device_example.dart
const _mockupDeviceExample = '''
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
}''';

// mockup/mockup_code_tones_example.dart
const _mockupCodeTonesExample = '''
class MockupCodeTonesExample extends StatelessComponent {
  const MockupCodeTonesExample({super.key});

  @override
  Component build(BuildContext context) {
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
class MockupCodeExample extends StatefulComponent {
  const MockupCodeExample({super.key});

  @override
  State<MockupCodeExample> createState() => _MockupCodeExampleState();
}

class _MockupCodeExampleState extends State<MockupCodeExample> {
  @override
  Component build(BuildContext context) {
    return MockupCode.fromString(
      "void main() {\n  print('Hello!');\n}",
      showLineNumbers: true,
    );
  }
}''';

// mockup/mockup_device_flat_example.dart
const _mockupDeviceFlatExample = '''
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
}''';

// mockup/mockup_device_screen_brightness_example.dart
const _mockupDeviceScreenBrightnessExample = r'''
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
}''';
