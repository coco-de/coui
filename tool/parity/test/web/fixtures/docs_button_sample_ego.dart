import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_button_sample_controls.dart';

@JS('__COUI_DOCS_BUTTON_SAMPLE__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsButtonSampleFixture();
  fixture.owner.binding = runApp(fixture.owner.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsButtonSampleFixture fixture,
  String command,
) async {
  try {
    final result = command == 'ready'
        ? await fixture.ready()
        : fixture.mutateAndReject(command);
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
