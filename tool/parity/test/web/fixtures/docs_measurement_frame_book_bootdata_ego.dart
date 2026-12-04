import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_measurement_frame_book_bootdata_controls.dart';

@JS('__COUI_DOCS_MEASUREMENT_FRAME_BOOTDATA__')
external set _command(JSFunction value);

void main() {
  final controls = DocsMeasurementFrameBookBootdataControls();
  controls.binding = runApp(controls.app);
  _command = ((JSString command) => _execute(
    controls,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsMeasurementFrameBookBootdataControls controls,
  String command,
) async {
  try {
    final Map<String, Object?> value;
    if (command == 'ready') {
      value = await controls.ready();
    } else if (command == 'dual' || command == 'unknown') {
      value = await controls.rejectConfiguration(command);
    } else {
      value = await controls.rejectDOM(command);
    }
    return jsonEncode({'passed': true, ...value}).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
