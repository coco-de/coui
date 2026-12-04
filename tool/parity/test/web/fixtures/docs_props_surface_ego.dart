import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart' show runApp;

import '../../../src/model/property_field.dart';
import 'docs_props_surface_controls.dart';

@JS('__COUI_DOCS_PROPS_SURFACE__')
external set _command(JSFunction value);

void main() {
  final config = Uri.base.fragment.isEmpty
      ? <String, Object?>{'component': 'badge', 'props': <String, String>{}}
      : (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
            .cast<String, Object?>();
  if (config.length != 2 ||
      config['component'] is! String ||
      config['props'] is! Map) {
    throw const FormatException(
      'Unit fixture requires exact component/props metadata.',
    );
  }
  final fixture = DocsPropsSurfaceFixture(
    config['component']! as String,
    props: (config['props']! as Map).cast<String, String>(),
  );
  fixture.binding = runApp(fixture.app);
  _command = ((JSString command) => _execute(
    fixture,
    command.toDart,
  ).toJS).toJS;
}

Future<JSString> _execute(
  DocsPropsSurfaceFixture fixture,
  String command,
) async {
  try {
    if (command == 'ready') {
      if (!fixture.contract.supportsPlayground) {
        return jsonEncode({
          'passed': true,
          'supported': false,
          'reason': fixture.contract.unprovedReason,
          'fields': [
            for (final field in PropertyField.values)
              {
                'field': field.name,
                'status': 'unproved',
                'reason': fixture.contract.unprovedReason,
              },
          ],
          'sourceAuthenticatedEligible': false,
        }).toJS;
      }
      await fixture.ready();
      return jsonEncode({
        'passed': true,
        'supported': true,
        ...fixture.describe(),
      }).toJS;
    }
    return jsonEncode({
      'passed': true,
      ...fixture.mutateAndReject(command),
    }).toJS;
  } on Object catch (error) {
    return jsonEncode({'passed': false, 'error': '$error'}).toJS;
  }
}
