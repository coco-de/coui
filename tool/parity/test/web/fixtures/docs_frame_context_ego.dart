import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_frame_context_controls.dart';

@JS('__COUI_DOCS_FRAME_CONTEXT__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsFrameContextFixture();
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsFrameContextFixture fixture,
  String command,
) async {
  try {
    final value = command == 'ready'
        ? await fixture.ready()
        : await fixture.check(command);
    return jsonEncode({'passed': true, ...value}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
