import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_button_frame_owner_controls.dart';

@JS('__COUI_DOCS_BUTTON_FRAME_OWNER__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsButtonFrameOwnerFixture();
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsButtonFrameOwnerFixture fixture,
  String command,
) async {
  try {
    final value = command == 'ready'
        ? await fixture.ready()
        : await fixture.mutateAndReject(command);
    return jsonEncode({'passed': true, ...value}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
