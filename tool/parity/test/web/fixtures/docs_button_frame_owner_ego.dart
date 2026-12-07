import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import '../../../src/web/docs_capture_sample.dart'
    show WebDocsCaptureSampleChangedError;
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
    final Map<String, Object?> value;
    if (command == 'ready') {
      value = await fixture.ready();
    } else if (command == 'diagnostics') {
      value = fixture.diagnostics();
    } else {
      value = await fixture.mutateAndReject(command);
    }
    return jsonEncode({'passed': true, ...value}).toJS;
  } on Object catch (error) {
    return jsonEncode({
      'passed': false,
      'error': '$error',
      if (error is WebDocsCaptureSampleChangedError)
        'sampleChangeDiagnostics': error.diagnostics,
    }).toJS;
  }
}
