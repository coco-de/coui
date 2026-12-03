// Test-only externally stepped entry. Root performs actual viewport resizing.
import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_playground_lifecycle_controls.dart';

@JS('__COUI_PLAYGROUND_LIFECYCLE__')
external set _command(JSFunction value);

@JS('__COUI_PLAYGROUND_LIFECYCLE_PROTOCOL__')
external set _protocol(JSString value);

void main() {
  final config = Uri.base.fragment.isEmpty
      ? docsPlaygroundLifecycleConfig()
      : (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
            .cast<String, Object?>();
  final fixture = DocsPlaygroundLifecycleFixture(config);
  final binding = runApp(fixture.app);
  fixture.attach(binding);
  _command = ((JSString command) {
    return _execute(fixture, command.toDart).toJS;
  }).toJS;
  _protocol = 'original-ColorPicker-public-Fold-lifecycle-v1'.toJS;
}

Future<JSString> _execute(
  DocsPlaygroundLifecycleFixture fixture,
  String command,
) async {
  try {
    final result = switch (command) {
      'ready' => await fixture.ready(),
      'layout' => await fixture.layout(),
      'exchange-baseline' => await fixture.exchange(expectSuccess: true),
      'exchange-after-resize-red' => await fixture.exchange(
        expectSuccess: false,
        requireResize: true,
      ),
      'exchange-after-resize-green' => await fixture.exchange(
        expectSuccess: true,
        requireResize: true,
      ),
      'validate-after-resize' => await fixture.validateAfterResize(),
      'theme-equal' => await fixture.replaceTheme(equalValued: true),
      'theme-foreign' => await fixture.replaceTheme(equalValued: false),
      'exchange-reject' => await fixture.exchange(expectSuccess: false),
      'poison-inner' => await fixture.poisonOwnedAttribute(),
      'exchange-source-reject' => await fixture.exchange(
        expectSuccess: false,
        expectedError: 'CLIENT_PLAYGROUND_SOURCE_CHANGED',
      ),
      _ => throw ArgumentError.value(command, 'command'),
    };
    return jsonEncode({'command': command, 'passed': true, ...result}).toJS;
  } on Object catch (error, stack) {
    return jsonEncode({
      'command': command,
      'passed': false,
      'error': error.toString(),
      'stack': stack.toString(),
    }).toJS;
  }
}
