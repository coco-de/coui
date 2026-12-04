import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_button_context_controls.dart';

@JS('__COUI_DOCS_BUTTON_CONTEXT__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsButtonContextFixture();
  fixture.owner.binding = runApp(fixture.owner.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsButtonContextFixture fixture,
  String command,
) async {
  try {
    final result = switch (command) {
      'ready' => await fixture.ready(),
      'after-frames' => await fixture.afterFrames(),
      'viewport-height-only' => fixture.rejectAfterHeightOnlyChange(),
      _ => fixture.mutateAndReject(command),
    };
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
