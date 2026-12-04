import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_measurement_frame_controls.dart';

@JS('__COUI_DOCS_MEASUREMENT_FRAME__')
external set _command(JSFunction value);

void main() {
  // The taller case is a different predeclared normal TextArea factory input,
  // in its own fresh document. No child or component styles are overwritten.
  final tall = Uri.base.queryParameters['case'] == 'tall-text-area';
  final fixture = DocsMeasurementFrameFixture(tall: tall);
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsMeasurementFrameFixture fixture,
  String command,
) async {
  try {
    final result = command == 'ready'
        ? await fixture.ready()
        : await fixture.mutateAndReject(command);
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
