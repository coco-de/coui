import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_variant_row_body_controls.dart';
import 'docs_variant_row_surface_controls.dart';

@JS('__COUI_DOCS_VARIANT_ROW_SURFACE__')
external set _command(JSFunction value);

void main() {
  final fixture = DocsVariantRowSurfaceFixture(
    DocsVariantRowBodyFixtureInput.fromDocument(),
  );
  fixture.body.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsVariantRowSurfaceFixture fixture,
  String command,
) async {
  try {
    final result = command == 'ready'
        ? await fixture.ready()
        : command == 'cleanup'
        ? await fixture.cleanup()
        : await fixture.mutateAndReject(command);
    return jsonEncode({
      'passed': command != 'cleanup' || result['cleanupComplete'] == true,
      ...result,
    }).toJS;
  } on Object catch (error) {
    return jsonEncode({
      'passed': false,
      'error': '$error',
      'retainedSelectedRecord': fixture.retainedRecord,
      'retainedForeignSelectedRecord': fixture.retainedForeignRecord,
    }).toJS;
  }
}
