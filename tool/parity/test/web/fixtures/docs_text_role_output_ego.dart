import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_text_role_output_controls.dart';

@JS('__COUI_DOCS_TEXT_ROLE_OUTPUT__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsTextRoleOutputFixture();
  fixture.owner.binding = runApp(fixture.owner.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsTextRoleOutputFixture fixture,
  String command,
) async {
  try {
    final result = switch (command) {
      'ready' => await fixture.ready(),
      'css-readback' => fixture.checkCss(),
      _ => fixture.mutateAndReject(command),
    };
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    return jsonEncode({
      'passed': false,
      'command': command,
      'error': '$error',
    }).toJS;
  }
}
