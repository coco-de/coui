import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import 'docs_variant_row_body_controls.dart';

@JS('__COUI_DOCS_VARIANT_ROW_BODY__')
external set _command(JSFunction value);

void main() {
  final declaration = DocsVariantRowBodyFixtureInput.fromDocument();
  final fixture = DocsVariantRowBodyFixture(declaration);
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsVariantRowBodyFixture fixture,
  String command,
) async {
  try {
    if (command == 'cleanup') {
      final result = await fixture.cleanup();
      return jsonEncode({
        'passed': result['cleanupComplete'] == true,
        ...result,
      }).toJS;
    }
    final result = command == 'ready'
        ? await fixture.ready()
        : await fixture.mutateAndReject(command);
    return jsonEncode({'passed': true, ...result}).toJS;
  } on Object catch (error) {
    return jsonEncode({
      'passed': false,
      'error': '$error',
      'retainedBodyRow': fixture.retainedBodyRow,
      'retainedForeignBodyRow': fixture.retainedForeignBodyRow,
    }).toJS;
  }
}
