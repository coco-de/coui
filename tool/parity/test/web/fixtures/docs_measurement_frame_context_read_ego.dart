import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_measurement_frame_context_read_controls.dart';

@JS('__COUI_DOCS_MEASUREMENT_FRAME_CONTEXT_READ__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsMeasurementFrameContextReadFixture();
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsMeasurementFrameContextReadFixture fixture,
  String command,
) async {
  try {
    final result = command == 'ready'
        ? await fixture.ready()
        : await fixture.check(command);
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    // Never turn setup/owner/source failures into successful negative controls.
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
